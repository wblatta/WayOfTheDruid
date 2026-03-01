// Slí an Draoí — main story
// Author: [your name]
//
// CONVENTIONS:
//   # image: clearing_morning        — loads public/scenes/{image_id}.webp
//   # music: {cue_name}             — triggers ambient audio cue
//   # strain: geantrai|goltrai|suantrai|blight  — tints UI + affects music
//
// VARIABLES:
//   strain         — current tonal family (string)
//   blight_level   — corruption 0–100 (int)
//   has_instrument — player carries the branch harp (bool)
//   met_aonbheannach — player has encountered the unicorn creature (bool)

VAR strain = "none"
VAR blight_level = 0
VAR has_instrument = false
VAR met_aonbheannach = false

-> start

=== start ===
# image: clearing_morning
# music: ambient_forest
# strain: none

The mist clings low to the sacred clearing. Around you, ancient oaks stand sentinel, their bark carved with whorls and knotwork older than memory. At the clearing's heart a standing stone rises — grey granite, shoulder-high, etched with a spiral that catches the pale morning light.

Somewhere, deep in the wood, a blackbird calls once and falls silent.

+ [Examine the standing stone] -> stone_inspection
+ [Listen to the forest] -> forest_listening
+ [Follow the narrow path north] -> forest_path

=== stone_inspection ===
# image: standing_stone_close
# music: ambient_forest
# strain: suantrai
~ strain = "suantrai"

You run your fingers along the carved spiral. The granite is cool and faintly damp. As you trace the groove, a low resonance hums up through your palm — not quite sound, not quite warmth.

The spiral is a *suantrai* glyph, you realise. A song of threshold and sleep. Whoever carved this understood the three strains.

+ [Step back and consider your path] -> crossroads
+ [Press your palm flat to the stone] -> stone_vision

=== forest_listening ===
# image: clearing_morning
# music: ambient_forest_close
# strain: geantrai
~ strain = "geantrai"

You close your eyes.

First, only wind through leaves. Then — layered beneath it — a thread of something else. A *geantráí* phrase, carried on the air, joyful and insistent, as if the land itself remembers a song it once knew.

It fades before you can trace its source.

+ [Head toward the sound] -> forest_path
+ [Return to the standing stone] -> stone_inspection

=== stone_vision ===
# image: vision_spiral
# music: ambient_drone
# strain: suantrai

The world tilts. For a heartbeat you see the clearing as it once was — firelight, robed figures, voices braided in three-part harmony. The blight was not yet here. The land was whole.

Then your hand is cold stone again, and the morning birds have resumed their ordinary songs.

~ blight_level = 10

+ [Continue north] -> forest_path

=== crossroads ===
# image: forest_crossroads
# music: ambient_forest
# strain: none

Three paths diverge before you. To the north, the old road through the oaks. To the east, a slope down toward the river. To the west, smoke rises — a settlement, perhaps, or a healer's fire.

+ [Take the north road] -> forest_path
+ [Descend toward the river] -> river_approach
+ [Head toward the smoke] -> settlement_approach

=== forest_path ===
# image: forest_path_mist
# music: ambient_forest
# strain: none

The path winds between roots and moss-covered stones. Shafts of thin light break the canopy. You walk for a time in silence.

Then you hear it — a branch snapping. Something large, moving parallel to you in the undergrowth.

+ [Stop and wait] -> creature_encounter
+ [Call out calmly] -> creature_encounter
+ [Walk faster, keep your eyes forward] -> forest_path_deep

=== forest_path_deep ===
# image: forest_path_deep
# music: ambient_forest_tense

Whatever was moving has gone quiet. You reach a fork in the path and pause.

The north fork continues uphill toward the ridge. A weathered post marks the south fork with a single carved mark: a harp.

~ has_instrument = false

+ [Take the north fork toward the ridge] -> ridge_arrival
+ [Follow the harp mark south] -> harp_discovery

=== creature_encounter ===
# image: creature_aonbheannach
# music: ambient_still
# strain: geantrai
~ met_aonbheannach = true
~ strain = "geantrai"

Between two oaks, a creature stands watching you.

It is horse-shaped but not a horse. Its coat shimmers between white and silver, and from its brow a single horn spirals like a carved glyph. Its eyes are the colour of old amber — patient, curious, ancient.

An *aonbheannach*. A unicorn of the old tales, guardian of the *geantráí* strain.

It does not flee.

+ {has_instrument} [Play a geantrai phrase on your harp] -> creature_music_success
+ [Hold very still and meet its gaze] -> creature_stare
+ [Bow your head slowly] -> creature_respect

=== creature_music_success ===
# image: creature_aonbheannach_close
# music: geantrai_phrase
# strain: geantrai

You unsling the branch harp and play the three rising notes of the geantráí opening phrase.

The aonbheannach's ears swivel forward. It takes one step toward you, then another. When the phrase resolves, it exhales — a long, warm breath — and dips its horn toward the earth.

*The land remembers.*

~ blight_level = blight_level - 20
{ blight_level < 0:
    ~ blight_level = 0
}

+ [Continue north] -> ridge_arrival

=== creature_stare ===
# image: creature_aonbheannach
# music: ambient_still

You hold the creature's amber gaze for a long moment. It holds yours.

Then, without haste, it steps back into the undergrowth and is gone.

+ [Continue on the path] -> forest_path_deep

=== creature_respect ===
# image: creature_aonbheannach_close
# music: ambient_drone
# strain: geantrai

You lower your head slowly. When you raise it, the aonbheannach has moved closer — near enough that you can see the faint knotwork patterns in its coat, like ink on vellum.

It exhales against your palm. Warm. Smelling of cedar and wild thyme.

Then it is gone.

+ [Continue on the path] -> forest_path_deep

=== harp_discovery ===
# image: harp_in_roots
# music: ambient_still
~ has_instrument = true

Tucked between the roots of a great yew, wrapped in oilcloth and cobweb, you find it: a small harp carved from a single piece of oak, its strings still taut, tuned to a scale you half-remember from a dream.

You take it up. The weight is right in your hands.

+ [Continue north toward the ridge] -> ridge_arrival

=== ridge_arrival ===
# image: ridge_view
# music: ambient_wind
# strain: none

The ridge offers a view across the whole valley. To the east, the river glints silver. To the south, the settlement's smoke rises in a thin column. And everywhere — threading through field and wood and marsh — you can see the grey, withered patches where the blight has spread.

It is worse than the old ones said.

+ [Descend toward the river] -> river_approach
+ [Head to the settlement] -> settlement_approach

=== river_approach ===
# image: river_bank
# music: ambient_water
# strain: goltrai
~ strain = "goltrai"

The river runs dark and slow. On its bank, a heron stands motionless — then, as you approach, unfolds its great wings and lifts away.

The water is cold and clear where you cup your hands to drink. But along the far bank, the reeds are grey and brittle. The blight has reached the water.

+ [Follow the river north] -> ridge_arrival
+ [Return to the forest crossroads] -> crossroads

=== settlement_approach ===
# image: settlement_gate
# music: ambient_settlement
# strain: none

A low wall of stacked stone, a gate of twisted hazel wands. Beyond it, three round houses with smoke threading from their crowns. A dog barks once, then quiets.

An old woman stands in the gateway, watching you approach. Her eyes miss nothing.

"Traveller," she says. "The land is sick, and you have the look of one who knows the old songs. Come in, if you mean no harm."

+ ["I know the geantrai strain."] -> healer_geantrai
+ ["I am still learning."] -> healer_learning
+ [Say nothing, only nod] -> healer_silent

=== healer_geantrai ===
# image: healer_interior
# music: ambient_hearth
# strain: geantrai
~ strain = "geantrai"

Her eyebrows rise. "Then you are more than a wanderer." She steps aside to let you pass. "Come. I have been waiting three months for someone who remembers the opening phrase."

Inside, the fire is sweet-smelling — dried herbs laid on the peat. She settles across from you and folds her hands.

"The blight started at the ford," she says. "Two seasons ago. It takes the colour first, then the sound, then the life. We have tried everything we know. But the old cure requires all three strains played in sequence, and I can only manage the goltrai."

+ ["I will find the other players."] -> quest_accepted
+ ["Tell me more about the blight."] -> blight_lore

=== healer_learning ===
# image: healer_interior
# music: ambient_hearth

"Honest, at least." She nods. "Come in and rest. I will tell you what I know of the old songs."

+ [Listen] -> blight_lore

=== healer_silent ===
# image: healer_interior
# music: ambient_hearth

She studies your silence, then nods — apparently satisfied.

"A quiet one. Good. Come in."

+ [Enter] -> blight_lore

=== blight_lore ===
# image: healer_scroll
# music: ambient_hearth
# strain: goltrai
~ strain = "goltrai"

The healer unrolls a piece of vellum across her knees. It is covered in tiny script and musical notation.

"Three strains, as you may know: *geantráí*, *goltráí*, *suantráí*. Joy, grief, sleep. The blight is the silence that comes when all three are forgotten. It spreads from places where the old music has not been sung in too long."

She taps the notation. "The cure is this: all three strains played at the source of the blight, at the ford, at first light. One voice for each strain. But we have only the goltráí singer — myself. We need a geantráí player and a suantráí player yet."

"Will you help?"

+ ["I will."] -> quest_accepted
+ ["I need time to think."] -> start

=== quest_accepted ===
# image: healer_interior
# music: ambient_hearth_resolve
# strain: geantrai
~ strain = "geantrai"

"Good." The healer rolls the vellum carefully and holds it out to you. "Take this. It has the notation for all three strains. Learn what you can."

She stands and presses something else into your palm: a carved bone pick, smooth with use.

"Find the geantráí player in the eastern woods — if the aonbheannach has not already found you. The suantráí singer is at the standing stone at midnight. You have until next first light."

~ blight_level = blight_level + 5
{ blight_level > 100:
    ~ blight_level = 100
}

+ [Begin the search] -> crossroads

// ── END OF PROTOTYPE ──────────────────────────────────────────────────────────
// Continue the story here. Each knot (===) is a scene.
// See docs/ink_conventions.md for variable names, tag formats, and patterns.
