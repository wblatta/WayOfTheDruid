/**
 * NarrativeText — renders the current Ink passage as styled paragraphs.
 * Supports basic Ink emphasis (*italic*, **bold** via simple regex).
 */

function parseInkMarkup(text) {
  // inkjs strips most markup, but handle <em> and <strong> if present
  return text
    .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
    .replace(/\*(.+?)\*/g, '<em>$1</em>')
}

export default function NarrativeText({ paragraphs }) {
  if (!paragraphs?.length) return null

  return (
    <div style={styles.container}>
      {paragraphs.map((p, i) => (
        <p
          key={i}
          style={styles.paragraph}
          dangerouslySetInnerHTML={{ __html: parseInkMarkup(p) }}
        />
      ))}
    </div>
  )
}

const styles = {
  container: {
    marginBottom: '1.25rem',
  },
  paragraph: {
    fontSize: 'clamp(0.95rem, 2vw, 1.15rem)',
    lineHeight: 1.75,
    color: '#e8dcc8',
    marginBottom: '0.75em',
    textShadow: '0 1px 3px rgba(0,0,0,0.8)',
    letterSpacing: '0.02em',
  },
}
