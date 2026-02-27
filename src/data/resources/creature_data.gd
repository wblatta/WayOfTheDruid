class_name CreatureData
extends Resource
## Defines a creature type for encounters.

enum EncounterType {
	BLIGHTED,      # Corrupted, aggressive, needs healing
	LOST,          # Confused, disoriented, needs guidance
	GUARDIAN,      # Tests knowledge, challenges player
	COMPANION      # Can be befriended
}

enum Size {
	SMALL,    # Bee, hare, crow - easy encounters
	MEDIUM,   # Fox, wolf, eagle - moderate difficulty
	LARGE     # Bear, bull, dragon - hard encounters
}

enum Outcome {
	COMPANION,        # Follows Brigid as companion
	DISAPPEARS,       # Returns to wild/otherworld
	LEAVES_ITEM,      # Drops useful item
	TEACHES_PHRASE,   # Shows new musical technique
	RETURNS_NORMAL    # Just calmed, goes about business
}

## Unique identifier for this creature type
@export var creature_id: String = ""

## Display name
@export var creature_name: String = ""

## Description for UI/journal
@export_multiline var description: String = ""

## Encounter category
@export var encounter_type: EncounterType = EncounterType.LOST

## Size category (affects difficulty)
@export var size: Size = Size.MEDIUM

## Possible outcomes when successfully calmed/healed
## If multiple, one is randomly selected
@export var possible_outcomes: Array[Outcome] = []

## If LEAVES_ITEM outcome, what item_id to drop
@export var item_drop: String = ""

## If TEACHES_PHRASE outcome, what phrase_id to teach
@export var phrase_to_teach: String = ""

## If COMPANION outcome, what companion abilities
@export var companion_abilities: Array[String] = []

## Sprite/texture path (for loading from AssetManager)
@export var sprite_asset_id: String = ""

## How many correct strain plays needed to resolve encounter
## Small=1, Medium=2-3, Large=3-5
@export var difficulty_plays_required: int = 1

## Visual appearance during encounter
@export var blight_level: float = 0.0  # 0.0=healthy, 1.0=fully corrupted

## Flavor text shown on encounter start
@export_multiline var encounter_text: String = ""

## Flavor text shown on success
@export_multiline var success_text: String = ""

## Flavor text shown on failure
@export_multiline var failure_text: String = ""
