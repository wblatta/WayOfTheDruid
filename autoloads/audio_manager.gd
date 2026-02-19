## AudioManager — Global audio bus control and SFX player pooling.
## Autoloaded singleton. Manages volume across named buses and provides
## a pool of AudioStreamPlayers for one-shot sound effects.
extends Node

## Initial number of AudioStreamPlayers in the SFX pool.
const POOL_SIZE: int = 8

## Pool of reusable AudioStreamPlayers for one-shot SFX.
var _player_pool: Array[AudioStreamPlayer] = []


func _ready() -> void:
	# Create the initial player pool.
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = Constants.BUS_SFX
		add_child(player)
		_player_pool.append(player)

	# Connect to EventBus audio signals.
	EventBus.audio_sfx_play.connect(_on_sfx_play)
	EventBus.audio_ambient_change.connect(_on_ambient_change)

	print("[AudioManager] Initialized")


# ── Bus Volume Control ────────────────────────────────────────────────────────

## Set the volume (in dB) for the named audio bus.
func set_bus_volume(bus_name: StringName, volume_db: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		push_warning("[AudioManager] Unknown audio bus: %s" % bus_name)
		return
	AudioServer.set_bus_volume_db(idx, volume_db)


## Return the current volume (in dB) for the named audio bus.
func get_bus_volume(bus_name: StringName) -> float:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		push_warning("[AudioManager] Unknown audio bus: %s" % bus_name)
		return 0.0
	return AudioServer.get_bus_volume_db(idx)


# ── SFX Player Pool ──────────────────────────────────────────────────────────

## Play a one-shot sound effect using a pooled AudioStreamPlayer.
## Returns the player that was used (or a freshly created one if the pool
## was exhausted).
func play_sfx(stream: AudioStream, bus: StringName = &"SFX") -> AudioStreamPlayer:
	var player := _get_available_player()
	player.stream = stream
	player.bus = bus
	player.play()
	return player


## Find an idle player in the pool, or create a new one if all are busy.
func _get_available_player() -> AudioStreamPlayer:
	for player in _player_pool:
		if not player.playing:
			return player

	# Pool exhausted — grow it by one.
	var player := AudioStreamPlayer.new()
	player.bus = Constants.BUS_SFX
	add_child(player)
	_player_pool.append(player)
	push_warning("[AudioManager] Pool exhausted, grew to %d players." % _player_pool.size())
	return player


# ── EventBus Handlers ────────────────────────────────────────────────────────

func _on_sfx_play(sfx_id: String) -> void:
	# Placeholder — resolve sfx_id through AssetManager once assets are registered.
	var resource: Resource = AssetManager.get_asset(sfx_id)
	if resource is AudioStream:
		play_sfx(resource)
	else:
		push_warning("[AudioManager] SFX asset not found or wrong type: %s" % sfx_id)


func _on_ambient_change(_ambient_id: String, _fade_time: float) -> void:
	# Placeholder — ambient crossfade logic will be implemented with the
	# full audio layer system.
	pass
