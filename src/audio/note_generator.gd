## note_generator.gd — Procedural audio note generator for Sli an Drui.
## Generates AudioStreamWAV resources from basic waveforms with ADSR envelope.
## This is one of the few fully implemented systems in Phase 1.
class_name NoteGenerator
extends RefCounted

enum Waveform { SINE, TRIANGLE, SQUARE, SAWTOOTH }

const SAMPLE_RATE: int = 44100
const DEFAULT_DURATION: float = 0.5
const DEFAULT_VOLUME: float = 0.8

static var NOTE_FREQUENCIES: Dictionary = {
	"C3": 130.81, "D3": 146.83, "E3": 164.81, "F3": 174.61, "G3": 196.00, "A3": 220.00, "B3": 246.94,
	"C4": 261.63, "D4": 293.66, "E4": 329.63, "F4": 349.23, "G4": 392.00, "A4": 440.00, "B4": 493.88,
	"C5": 523.25, "D5": 587.33, "E5": 659.25, "F5": 698.46, "G5": 783.99, "A5": 880.00, "B5": 987.77,
}


## Generate a single note as an AudioStreamWAV resource.
## [param note]: Note name (e.g. "C4", "A3") — must exist in NOTE_FREQUENCIES.
## [param duration]: Length of the note in seconds.
## [param waveform]: Waveform type from the Waveform enum.
## [param volume]: Amplitude scale from 0.0 to 1.0.
## Returns null if the note name is not found in the frequency table.
static func generate_note(
	note: String,
	duration: float = DEFAULT_DURATION,
	waveform: int = Waveform.SINE,
	volume: float = DEFAULT_VOLUME
) -> AudioStreamWAV:
	if not NOTE_FREQUENCIES.has(note):
		push_warning("NoteGenerator: Unknown note '%s'" % note)
		return null

	var frequency: float = NOTE_FREQUENCIES[note]
	var num_samples: int = int(SAMPLE_RATE * duration)
	var data: PackedByteArray = PackedByteArray()
	data.resize(num_samples * 2)  # 2 bytes per sample for 16-bit PCM

	for i in range(num_samples):
		var t: float = float(i) / float(SAMPLE_RATE)
		var phase: float = fmod(t * frequency, 1.0)

		# Generate raw waveform sample in range [-1.0, 1.0]
		var sample: float = _get_wave_sample(phase, waveform)

		# Apply ADSR-like envelope
		var envelope: float = _apply_envelope(t, duration)

		# Scale by volume and envelope, then convert to 16-bit signed integer
		var value: float = sample * envelope * volume
		var sample_int: int = clampi(int(value * 32767.0), -32768, 32767)

		# Pack as little-endian signed 16-bit
		var byte_offset: int = i * 2
		data[byte_offset] = sample_int & 0xFF
		data[byte_offset + 1] = (sample_int >> 8) & 0xFF

	# Build the AudioStreamWAV resource
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data

	return stream


## Sine wave: smooth periodic oscillation.
static func _sine_wave(phase: float) -> float:
	return sin(phase * TAU)


## Triangle wave: linear ramps forming a triangle shape.
static func _triangle_wave(phase: float) -> float:
	if phase < 0.25:
		return phase * 4.0
	elif phase < 0.75:
		return 2.0 - phase * 4.0
	else:
		return phase * 4.0 - 4.0


## Square wave: alternates between +1 and -1.
static func _square_wave(phase: float) -> float:
	return 1.0 if phase < 0.5 else -1.0


## Sawtooth wave: linear ramp from -1 to +1.
static func _sawtooth_wave(phase: float) -> float:
	return 2.0 * phase - 1.0


## Dispatch to the appropriate wave function based on waveform type.
static func _get_wave_sample(phase: float, waveform: int) -> float:
	match waveform:
		Waveform.SINE:
			return _sine_wave(phase)
		Waveform.TRIANGLE:
			return _triangle_wave(phase)
		Waveform.SQUARE:
			return _square_wave(phase)
		Waveform.SAWTOOTH:
			return _sawtooth_wave(phase)
		_:
			push_warning("NoteGenerator: Unknown waveform %d, falling back to SINE" % waveform)
			return _sine_wave(phase)


## Apply an ADSR-like amplitude envelope.
## Attack: first 5% of duration — linear ramp from 0 to 1.
## Sustain: middle portion — held at 1.0.
## Release: last 20% of duration — linear ramp from 1 to 0.
static func _apply_envelope(t: float, duration: float) -> float:
	var attack_end: float = duration * 0.05
	var release_start: float = duration * 0.80

	if t < attack_end:
		# Attack phase: ramp up from 0 to 1
		return t / attack_end if attack_end > 0.0 else 1.0
	elif t > release_start:
		# Release phase: ramp down from 1 to 0
		var release_duration: float = duration - release_start
		if release_duration > 0.0:
			return 1.0 - (t - release_start) / release_duration
		else:
			return 1.0
	else:
		# Sustain phase
		return 1.0


## Generate a pentatonic scale set (C4, D4, E4, G4, A4) as a Dictionary
## mapping note name strings to AudioStreamWAV resources.
static func generate_pentatonic_set(waveform: int = Waveform.SINE) -> Dictionary:
	var pentatonic_notes: Array[String] = ["C4", "D4", "E4", "G4", "A4"]
	var result: Dictionary = {}

	for note in pentatonic_notes:
		result[note] = generate_note(note, DEFAULT_DURATION, waveform, DEFAULT_VOLUME)

	return result
