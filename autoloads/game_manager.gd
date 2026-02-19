## GameManager — Top-level game state machine.
## Autoloaded singleton. Should be the LAST autoload registered so that
## every other manager is available when it prints its ready message.
extends Node

## Current high-level game state (see Constants.GAME_STATE).
var current_state: int = Constants.GAME_STATE.BOOT

## Master debug flag — other systems can check GameManager.debug_mode.
var debug_mode: bool = true


func _ready() -> void:
	EventBus.game_state_changed.connect(_on_game_state_changed)
	print("[GameManager] Initialized \u2014 all systems ready")


## Transition to a new game state, emitting the change through EventBus.
func change_state(new_state: int) -> void:
	if new_state == current_state:
		return

	var old_state: int = current_state
	current_state = new_state
	EventBus.game_state_changed.emit(old_state, new_state)

	if debug_mode:
		print("[GameManager] State: %d -> %d" % [old_state, new_state])


# ── EventBus Handler ──────────────────────────────────────────────────────────

func _on_game_state_changed(old_state: int, new_state: int) -> void:
	if debug_mode:
		print("[GameManager] Observed state change: %d -> %d" % [old_state, new_state])
