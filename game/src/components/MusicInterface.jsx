/**
 * MusicInterface — Phase 4 placeholder.
 * Reads the # music: tag from the current Ink passage.
 * Will become the interactive music puzzle component.
 */

export default function MusicInterface({ musicTag }) {
  // Phase 4: render interactive instrument/note UI here.
  // For now, just log the music cue — audio will be driven by NoteGenerator.
  if (!musicTag) return null

  return (
    <div style={styles.container} aria-hidden="true">
      {/* Subtle ambient music label — no interactive elements yet */}
      <span style={styles.label}>♩ {musicTag}</span>
    </div>
  )
}

const styles = {
  container: {
    position: 'absolute',
    top: '1rem',
    left: '50%',
    transform: 'translateX(-50%)',
    padding: '0.25rem 0.75rem',
    background: 'rgba(0,0,0,0.35)',
    borderRadius: '2px',
    pointerEvents: 'none',
  },
  label: {
    fontSize: '0.65rem',
    color: 'rgba(200,160,60,0.4)',
    letterSpacing: '0.1em',
    textTransform: 'uppercase',
    fontStyle: 'italic',
  },
}
