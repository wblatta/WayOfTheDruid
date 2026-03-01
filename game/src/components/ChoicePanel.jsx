/**
 * ChoicePanel — renders the current Ink choices as interactive buttons.
 * Shows "…" spinner when the story has run out of choices (end of story).
 */

export default function ChoicePanel({ choices, onChoose }) {
  if (!choices?.length) {
    return (
      <p style={styles.end}>
        ∞ — End of passage
      </p>
    )
  }

  return (
    <nav style={styles.container} aria-label="Story choices">
      {choices.map((choice) => (
        <button
          key={choice.index}
          style={styles.button}
          onClick={() => onChoose(choice.index)}
          // Subtle hover via CSS-in-JS workaround using onMouse events
          onMouseEnter={(e) => {
            e.currentTarget.style.background = 'rgba(200,160,60,0.18)'
            e.currentTarget.style.borderColor = 'rgba(200,160,60,0.7)'
            e.currentTarget.style.color = '#f5e4a0'
          }}
          onMouseLeave={(e) => {
            e.currentTarget.style.background = 'rgba(200,160,60,0.07)'
            e.currentTarget.style.borderColor = 'rgba(200,160,60,0.3)'
            e.currentTarget.style.color = '#c8a03c'
          }}
        >
          <span style={styles.marker}>❧</span> {choice.text}
        </button>
      ))}
    </nav>
  )
}

const styles = {
  container: {
    display: 'flex',
    flexDirection: 'column',
    gap: '0.5rem',
    marginBottom: '2rem',
  },
  button: {
    display: 'flex',
    alignItems: 'center',
    gap: '0.5rem',
    padding: '0.65rem 1.1rem',
    background: 'rgba(200,160,60,0.07)',
    border: '1px solid rgba(200,160,60,0.3)',
    borderRadius: '3px',
    color: '#c8a03c',
    fontSize: 'clamp(0.85rem, 1.8vw, 1rem)',
    fontFamily: 'Georgia, "Times New Roman", serif',
    letterSpacing: '0.03em',
    cursor: 'pointer',
    textAlign: 'left',
    transition: 'all 0.15s ease',
  },
  marker: {
    fontSize: '0.9em',
    flexShrink: 0,
  },
  end: {
    color: 'rgba(200,160,60,0.4)',
    fontStyle: 'italic',
    fontSize: '0.85rem',
    marginBottom: '2rem',
    textAlign: 'center',
  },
}
