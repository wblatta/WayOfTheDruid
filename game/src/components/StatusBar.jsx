/**
 * StatusBar — displays strain indicator and blight meter, read from Ink variables.
 */
import { getVariable } from '../engine/story.js'

const STRAIN_LABELS = {
  geantrai: { label: 'Geantráí', color: '#c8a03c' },
  goltrai:  { label: 'Goltráí',  color: '#7ba0c4' },
  suantrai: { label: 'Suantráí', color: '#9d7fc4' },
  blight:   { label: 'Blight',   color: '#888' },
}

export default function StatusBar() {
  // Read live Ink variables on each render
  const strain = getVariable('strain') ?? 'none'
  const blight = Math.min(100, Math.max(0, Number(getVariable('blight_level') ?? 0)))

  const strainInfo = STRAIN_LABELS[strain]

  return (
    <div style={styles.bar}>
      {strainInfo && (
        <span style={{ ...styles.strain, color: strainInfo.color }}>
          ♪ {strainInfo.label}
        </span>
      )}
      {blight > 0 && (
        <div style={styles.blightContainer} title={`Blight: ${blight}%`}>
          <span style={styles.blightLabel}>Blight</span>
          <div style={styles.blightTrack}>
            <div
              style={{
                ...styles.blightFill,
                width: `${blight}%`,
                opacity: 0.4 + (blight / 100) * 0.6,
              }}
            />
          </div>
        </div>
      )}
    </div>
  )
}

const styles = {
  bar: {
    display: 'flex',
    alignItems: 'center',
    gap: '1.5rem',
    padding: '0.5rem clamp(1rem, 5vw, 4rem)',
    maxWidth: '860px',
    margin: '0 auto',
    width: '100%',
  },
  strain: {
    fontSize: '0.8rem',
    letterSpacing: '0.08em',
    fontStyle: 'italic',
    textTransform: 'uppercase',
  },
  blightContainer: {
    display: 'flex',
    alignItems: 'center',
    gap: '0.5rem',
  },
  blightLabel: {
    fontSize: '0.7rem',
    color: '#666',
    letterSpacing: '0.06em',
    textTransform: 'uppercase',
  },
  blightTrack: {
    width: '80px',
    height: '4px',
    background: 'rgba(255,255,255,0.1)',
    borderRadius: '2px',
    overflow: 'hidden',
  },
  blightFill: {
    height: '100%',
    background: '#4a3a3a',
    borderRadius: '2px',
    transition: 'width 0.4s ease',
  },
}
