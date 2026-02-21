class_name InstrumentData
extends Resource

@export var instrument_id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var strain_affinity: int = 0  # Constants.STRAIN enum value
@export var note_range: PackedStringArray = PackedStringArray()
@export var waveform: int = 0  # NoteGenerator.Waveform enum value
@export var unlock_condition: String = ""
@export var sample_path: String = ""  # Path to instrument sample directory
