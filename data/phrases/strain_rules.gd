class_name StrainRules
extends Resource

@export var strain_type: int = 0  # Constants.STRAIN enum value
@export var strain_name: String = ""
@export var required_intervals: PackedInt32Array = PackedInt32Array()
@export var preferred_notes: PackedStringArray = PackedStringArray()
@export var tempo_range: Vector2 = Vector2(80, 120)  # BPM min, max
@export var min_phrase_length: int = 3
@export var max_phrase_length: int = 8
@export var description: String = ""
