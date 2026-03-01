/**
 * SceneViewer — full-screen scene image with vignette overlay.
 * Images live in public/scenes/{imageName}.webp
 * Falls back to a solid colour if the image is missing.
 */

// Strain → ambient background colour (used as fallback when no image exists)
const STRAIN_COLORS = {
  geantrai: '#2a1a00',   // warm gold-brown
  goltrai:  '#0a0f1a',   // cold blue-slate
  suantrai: '#140a1f',   // deep violet
  blight:   '#0c0c0c',   // monochromatic dark
  default:  '#0a0a0f',
}

export default function SceneViewer({ imageName, strain }) {
  const bgColor = STRAIN_COLORS[strain] ?? STRAIN_COLORS.default
  const imageUrl = imageName ? `/scenes/${imageName}.webp` : null

  return (
    <div style={{ ...styles.container, background: bgColor }}>
      {imageUrl && (
        <img
          src={imageUrl}
          alt=""
          role="presentation"
          style={styles.image}
          // Graceful degradation — hide broken img tags, background colour shows
          onError={(e) => { e.currentTarget.style.display = 'none' }}
        />
      )}
      {/* Vignette — darkens edges, helps text readability */}
      <div style={styles.vignette} />
    </div>
  )
}

const styles = {
  container: {
    position: 'absolute',
    inset: 0,
    transition: 'background 1s ease',
  },
  image: {
    width: '100%',
    height: '100%',
    objectFit: 'cover',
    objectPosition: 'center',
    transition: 'opacity 0.8s ease',
  },
  vignette: {
    position: 'absolute',
    inset: 0,
    background:
      'radial-gradient(ellipse at center, transparent 40%, rgba(0,0,0,0.55) 100%)',
    pointerEvents: 'none',
  },
}
