// Slí an Draoí — main story
// Full narrative: Act I, Act II, Act III + Epilogue
//
// CONVENTIONS:
//   # image: {image_id}            — loads public/scenes/{image_id}.webp
//   # music: {cue_name}            — triggers ambient audio cue
//   # strain: geantrai|goltrai|suantrai|blight|none  — tints UI + affects music
//
// VARIABLES (all declared here):

VAR strain = "none"
VAR blight_level = 20
VAR has_flute = true
VAR has_solas_cap = false
VAR knows_geantrai = true
VAR knows_suantrai = false
VAR knows_goltrai = false
VAR knows_canntaireachd = false
VAR met_forest_spirit = false
VAR grove_healed = false
VAR read_luthier_journal = false
VAR crossed_river = false
VAR node_1_healed = false
VAR node_2_healed = false
VAR node_3_healed = false

-> start


// ═══════════════════════════════════════════════════════════
// ACT I — THE LEAVING
// ═══════════════════════════════════════════════════════════

=== start ===
# image: clearing_morning
# music: ambient_forest_sparse
# strain: blight
~ strain = "blight"

The forest clearing opens before Brigid like a held breath.

She has been walking since before dawn, the settlement still warm behind her — Grandmother's fire, Grandmother's hands pressing the flute into her palms. *Don't look back*, she told herself at the tree line. She did not look back.

The clearing she remembers from childhood journeys with Aisling is changed. The oak leaves at the canopy's edge curl gray. The undergrowth has gone pale and papery. At the clearing's heart, the old stone well stands dry, its rope frayed where the bucket used to hang.

<em>The well is dry. Grandmother's well went dry last autumn. That was when I knew.</em>
To the east, a standing stone rises from the grass — granite, shoulder-high, carved with spirals gone dull and cold. The path beyond it threads deeper into the forest.

+ [Examine the dry well] -> clearing_well
+ [Approach the standing stone] -> clearing_stone
+ [Listen to the silence] -> clearing_listen


=== clearing_listen ===
# image: clearing_morning
# music: ambient_forest_sparse
# strain: blight
~ strain = "blight"

Brigid closes her eyes.

Wind through gray leaves. The creak of dry wood. Then — beneath it all — nothing. The wren should be singing. The water should be moving. The blackbird should call at least once, the way it always does at first light.

There is only the sound of things that have stopped.

<em>Seven years of silence. Aisling said it started at Cnoc na Sí. But it has come this far now. It has come almost to our door.</em>
She opens her eyes. The well. The stone. The path east.

+ [Examine the dry well] -> clearing_well
+ [Approach the standing stone] -> clearing_stone


=== clearing_well ===
# image: forest_clearing_well
# music: ambient_forest_sparse
# strain: blight
~ strain = "blight"

The well is deep and cold and silent. Brigid leans over the lip. Far below, where water should glint, there is only darkness and the smell of dry stone.

She grips the fraying rope. It would not hold a bucket now even if there were something to draw.

<em>Grandmother's well went dry on the first morning of autumn. I found her collapsed beside it, her hands gray as ash, the water gone. She could not stand. She could not play.</em>
<em>She said: someone has to go. Someone has to find what silenced the Bile.</em>
<em>She said: you have the old listening, Brigid. You always could hear what the land was trying to say.</em>
Brigid straightens. The flute at her belt is warm in the morning chill — the only warm thing here.

+ [Play a phrase of Geantrai at the well] -> clearing_play
+ [Examine the standing stone first] -> clearing_stone


=== clearing_stone ===
# image: standing_stone_close
# music: ambient_drone_faint
# strain: suantrai
~ strain = "suantrai"

The standing stone hums.

It is barely perceptible — more vibration than sound, more memory than music. But it is there. Brigid presses her palm flat against the granite and feels it travel up her arm.

The spiral carved into the stone is a Geantrai glyph, she realises. But the tone beneath it feels older — something Suantrai, something that has been sleeping in the rock for a very long time, waiting.

<em>Grandmother carved one like this in the garden wall. She said the stones hold music the way water holds cold — long after the source is gone.</em>
The hum is faint and fraying at its edges. This stone has not heard music in a long while.

+ [Play a phrase of Geantrai here] -> clearing_stone_play
+ [Go back to the well] -> clearing_well


=== clearing_stone_play ===
# image: standing_stone_close
# music: geantrai_phrase_soft
# strain: geantrai
~ strain = "geantrai"

Brigid raises the flute to her lips.

The Geantrai phrase Aisling taught her — three rising notes, a turn, a resolve — falls into the clearing like sunlight through cloud. The stone's hum swells for a moment, deeper and clearer, then settles back into silence.

<em>The stone remembers. Even here, even this far gone.</em>
The glyph at the stone's centre catches the morning light differently now, as though a film of gray has lifted from it.

+ [Go to the well] -> clearing_well


=== clearing_play ===
# image: forest_clearing_well
# music: geantrai_phrase
# strain: geantrai
~ strain = "geantrai"

Brigid raises the flute.

<em>Grandmother's words in the Sound Journal: "Play this where the water has forgotten how to flow. The land wants to remember. It just needs someone to remind it."</em>
The Geantrai phrase rises — three notes climbing, a turn at the top, a gentle resolve. It sounds thin in the empty clearing, smaller than she hoped. She plays it again. And again.

On the third repetition, something shifts.

A sound from far below the well — a trickle, faint and tentative. Then a trickle becoming a flow. Water rises up through darkness, slow and deliberate, finding its way back.

When it reaches the surface it catches the morning light and the clearing changes — color returning to the moss at the well's rim, to the oak bark nearby, to the grass underfoot.

<em>It worked. Grandmother was right. The land wants to remember.</em>
At the clearing's eastern edge, the undergrowth stirs. A path that was overgrown is passable now — branches drawing back as though making room.

+ [Follow the path east into the forest] -> forest_path


=== forest_path ===
# image: forest_path_mist
# music: ambient_forest
# strain: none
~ strain = "none"

The path threads east between roots and moss-covered stones. The forest deepens around Brigid — less blight here, or perhaps she is simply moving faster than it can follow.

Shafts of thin light break the canopy. A wood pigeon calls somewhere above. These small sounds feel enormous after the silence of the clearing.

After a time the path widens around a second standing stone, this one at a crossroads where two deer paths meet. And beside the stone —

Something translucent flickers between the trees.

+ [Approach carefully] -> spirit_encounter
+ [Stop and watch from a distance] -> spirit_encounter_watch


=== spirit_encounter_watch ===
# image: forest_spirit
# music: ambient_otherworld_faint
# strain: suantrai
~ strain = "suantrai"

Brigid holds still.

The figure resolves slowly — or tries to. It flickers like a candle in wind, now present, now barely there. Translucent as frosted glass. It stands at the base of the standing stone with its hands pressed to the granite, and it is — she realises — trying to hold on.

<em>One of the Si. A spirit of the Otherworld, caught on this side of the threshold.</em>
It has not noticed her yet. It is too focused on the stone, on trying to stay present in the world.

<em>It looks terrified.</em>
+ [Step forward quietly] -> spirit_encounter


=== spirit_encounter ===
# image: forest_spirit
# music: ambient_otherworld
# strain: suantrai
~ strain = "suantrai"
~ met_forest_spirit = true

The spirit turns.

Its eyes are the colour of spring water — green-gray and deep. Its form shifts and breaks at the edges, like smoke disturbed by a breath. When it speaks, its voice comes from everywhere and nowhere at once, old Irish words braided with something older still.

"Beo... fós... still living..."

It blinks at Brigid as though she is surprising to it.

"Human... child... and yet—" It tilts its head. "Music in your hands. The old kind."

+ ["I am looking for Cnoc na Sí."] -> spirit_dialogue_journey
+ ["Are you trapped here?"] -> spirit_dialogue_trapped
+ ["My grandmother sent me. Seanmhathair Aisling."] -> spirit_dialogue_aisling


=== spirit_dialogue_aisling ===
# image: forest_spirit
# music: ambient_otherworld
# strain: suantrai

The spirit's form steadies for a moment — more solid, more present.

"Aisling." The name sounds different in its mouth, older, as though it is pronouncing something that contains many years. "She still sings?"

+ ["She cannot sing anymore. The Blight took her strength."] -> spirit_dialogue_grief
+ ["She taught me what she could before she fell."] -> spirit_dialogue_grief


=== spirit_dialogue_grief ===
# image: forest_spirit
# music: ambient_otherworld_low
# strain: goltrai
~ strain = "goltrai"

The spirit is still for a long moment.

"Then it has gone further than I knew." It presses its hands to the stone again — bracing itself. "Seven years since the night the moon went dark. Seven years I have been caught here, neither in nor out. The threshold closed and I could not pass through."

"The Bile at Cnoc na Sí is silent. Its song is gone. The bond between the worlds..." It gestures with a flickering hand, a gesture that encompasses everything and ends in nothing. "Fraying."

+ ["Tell me more. What happened to the Bile?"] -> spirit_dialogue_deep
+ ["What can I do?"] -> spirit_dialogue_task


=== spirit_dialogue_journey ===
# image: forest_spirit
# music: ambient_otherworld
# strain: suantrai

The spirit regards her steadily.

"East," it says. "Always east. But the way is sealed. Has been sealed since the silence came." Its form shimmers. "The cairn at the forest's edge — the old door between worlds. Blighted shut."

"You cannot pass without the lullaby strain. The Suantrai. Sleep and threshold. It opens what the Blight has closed."

+ ["Can you teach me the Suantrai?"] -> spirit_teaches_suantrai
+ ["Tell me about the Blight first."] -> spirit_dialogue_deep


=== spirit_dialogue_trapped ===
# image: forest_spirit
# music: ambient_otherworld_low
# strain: goltrai
~ strain = "goltrai"

"Trapped." The word sits heavily in the air between them. "Yes. That is the word you would use."

"Seven years. This side of the threshold." It looks at its own translucent hands as though trying to remember what solid felt like. "I have lost two fingers of my left hand. They simply... ceased to be, one winter. The Blight takes slowly."

"Others are the same. Scattered across the land, each holding a fragment of memory, each growing fainter."

+ ["Tell me what you know about the Blight's source."] -> spirit_dialogue_deep
+ ["I am going to Cnoc na Sí to restore the Bile."] -> spirit_dialogue_task


=== spirit_dialogue_deep ===
# image: forest_spirit
# music: ambient_otherworld_low
# strain: goltrai
~ strain = "goltrai"

The spirit gathers itself — effort visible in the way its form sharpens briefly.

"The Bile. The great tree at the hill's summit. Its roots run deep into the Otherworld — or they did. Through those roots the Three Strains flowed like sap. A Keeper played there each day. For generations."

It pauses. Remembering.

"And then the Keeper died. And the music stopped. And the tree began to die. And the bond between the worlds—" Another fragmenting gesture. "Silence spread outward from that silence. Like cracks in ice. Reaching everywhere."

"The Ciun they call it now. The Quiet. It is not a creature. It is the shape of an absence."

Brigid is very still.

"Seven years," the spirit says. "We have been waiting seven years for someone to come with the old listening."

+ ["I have come. I will go to the Bile."] -> spirit_dialogue_task
+ ["What do I need to get through the cairn?"] -> spirit_dialogue_journey


=== spirit_dialogue_task ===
# image: forest_spirit
# music: ambient_otherworld
# strain: suantrai
~ strain = "suantrai"

The spirit's form brightens slightly — it is, she thinks, something like hope.

"Then you will need the Suantrai. The lullaby that thins the veil. It opens the cairn." It moves to stand directly before her, and she can see through it to the trees beyond. "Let me give you what I still have to give."

+ [Listen] -> spirit_teaches_suantrai


=== spirit_teaches_suantrai ===
# image: forest_spirit
# music: suantrai_phrase
# strain: suantrai
~ strain = "suantrai"
~ knows_suantrai = true

The spirit opens its mouth and sings.

Not with a human voice — with something that comes from deeper, from further away. Syllables that fall like stones into still water, each one sending ripples outward into the air. The melody is a spiral descending — three turns, a held note, a breath of release.

Brigid listens with her whole body.

<em>There. I have it. Like a thread I can follow in the dark.</em>
When the spirit finishes it is visibly dimmer. That cost it something.

"The Suantrai," it says quietly. "Sleep and threshold. Play it at the cairn door. The stone will remember."

"Go east. Heal the roots. And if you see the others—" It flickers. "Tell them we are still here. Tell them we are waiting."

+ [Look for the Solas Cap in the undergrowth] -> solas_cap_find
+ [Thank the spirit and head east] -> solas_cap_find


=== solas_cap_find ===
# image: solas_cap
# music: ambient_forest
# strain: geantrai
~ strain = "geantrai"
~ has_solas_cap = true

Among the roots of a birch tree, half hidden under a fall of dead leaves — light.

Soft, green-gold, pulsing slowly like a sleeping heartbeat. Brigid crouches and parts the leaves and there it is: a Solas Cap, the glowing mushroom. Its cap is wide as her palm, faintly luminous, and it is alive.

<em>Grandmother grew these in her garden. She said they feed on resonance — the vibrations left in the soil by the Three Strains. She said most of them died when the Blight came.</em>
<em>But this one is here. Alive. Still feeding on echoes of old music in the forest floor.</em>
She takes it gently, wraps it in a fold of her cloak. Even through the cloth she can feel its warmth, its slow pulse. It brightens when she turns east.

<em>That is useful to know.</em>
+ [Follow the path east toward the cairn] -> cairn_arrival


=== cairn_arrival ===
# image: cairn_door
# music: ambient_blight_hum
# strain: blight
~ strain = "blight"

The forest thins at its eastern edge and gives way to a clearing dominated by a cairn: an ancient passage tomb of stacked gray stone, low and humped, its entrance sealed.

The door — a great flat slab — is covered in symbols. Brigid recognises the shapes: Geantrai, Goltrai, Suantrai glyphs, the three strains carved in sequence. But they are dark. Cold. The Blight has settled across them like a layer of ash.

Around the cairn the grass is completely gray. The stones are gray. The sky above is a shade paler than it should be.

The Solas Cap in her cloak pulses urgently.

<em>It can feel the old music under the Blight. It is still here. Trapped, like the spirit.</em>
+ [Examine the sealed symbols] -> cairn_examine
+ [Play Suantrai at the door] -> cairn_puzzle


=== cairn_examine ===
# image: cairn_door
# music: ambient_blight_hum
# strain: blight

Brigid traces the dark symbols with one finger. Cold stone. No vibration, no hum.

But there — beneath the cold, deeper than the Blight — a faint impression. Like a word spoken in an empty room, still echoing if you press your ear to the wall.

The Suantrai glyph is at the centre. Threshold. Sleep. Opening.

<em>The spirit knew. This is the key.</em>
+ [Play Suantrai at the door] -> cairn_puzzle


=== cairn_puzzle ===
# image: cairn_door
# music: suantrai_at_cairn
# strain: suantrai
~ strain = "suantrai"

Brigid raises the flute and plays.

The Suantrai phrase spirals down — three turns, a held note, a release. It sounds too small for the silence surrounding her. She plays it again, steadier. Once more.

On the third playing, the symbols pulse.

Violet light traces along the carved glyphs from one to the next, the Suantrai glyph blazing brightest, then traveling to the Goltrai, then the Geantrai — the whole sequence lighting in turn as though remembering it is allowed to be alive.

The slab grinds. Stone against stone, dust falling from the lintel. And then — darkness.

The Solas Cap flares brilliant in her cloak, casting pale green light into the passage beyond.

And from somewhere deep beneath — the faintest sound. Like a harp string plucked and left to ring, underground, forever.

+ [Step into the cairn] -> cairn_enter


=== cairn_enter ===
# image: cairn_passage
# music: cairn_harp_echo
# strain: suantrai
~ strain = "suantrai"

The passage is low and narrow. Brigid has to duck, one hand trailing the rough stone wall, the Solas Cap's green light spreading just far enough to see the next step.

The harp sound is clearer here. A single sustained note. Not a melody — just a tone, held impossibly long, as though someone struck a string seven years ago and the sound simply never stopped.

<em>This is the door between worlds. We used to sing songs about this passage at Grandmother's hearth. I thought they were stories.</em>
The passage curves. The light beyond the curve is different — not morning light, not any light she has a name for.

She steps through.

-> otherworld_entry


// ═══════════════════════════════════════════════════════════
// ACT II — THE DESCENT
// ═══════════════════════════════════════════════════════════

=== otherworld_entry ===
# image: ridge_view
# music: ambient_otherworld_border
# strain: none
~ strain = "none"

The Otherworld borderlands.

The light here is — wrong is not the right word. More. Colors are more vivid where the Blight has not reached: the green of the grass is a green that belongs to a word she does not know, and the sky cycles through blues that have no equivalent in the world she left.

But where the Blight has reached, the color is not merely absent — it has been replaced by the memory of color, a gray that somehow implies what was there before.

Sound behaves strangely. Her footstep arrives in her ears a half-beat before she expects it. When she hums a note it lingers in the air like smoke, curling slowly, before it finally disperses.

The Solas Cap pulses steadily. East.

<em>I am inside the stories. I am inside the songs Grandmother used to sing.</em>
<em>I am very afraid. And I am going to keep walking.</em>
+ [Continue east toward the blighted grove] -> blighted_grove


=== blighted_grove ===
# image: blighted_grove
# music: ambient_grove_blighted
# strain: blight
~ strain = "blight"

The grove of silver birch opens around her like a ruin.

Half the trees are standing stone — gray, inert, their bark texture preserved exactly but everything living gone. The other half are still silver-white, alive, but they lean away from the petrified ones as though in slow panic.

Among them: a white stag with one stone antler, the living one shaking as he walks. A fox moving in tight circles, staring at the ground where its shadow should be. Moths drifting between the trees — large, pale, their wings moving but making no sound at all.

The Solas Cap blazes in her cloak. She can feel it pulling in three directions.

<em>Three nodes. Three wounds. The mushroom knows where they are.</em>
+ [Follow the Solas Cap toward the first node] -> grove_explore
+ [Approach the stag] -> grove_stag
+ [Watch the silent moths] -> grove_moths


=== grove_stag ===
# image: blighted_grove
# music: ambient_grove_blighted
# strain: blight

The white stag stops when he sees her.

His living antler is magnificent — wide as her arm span, velvet-soft. His stone antler is exactly the same shape, down to the branching of the final tine, but gray and cold and heavy. The weight of it tilts his head to one side.

He watches her with one eye the color of autumn amber.

<em>He is still himself. Still a stag. But carrying half the Blight's work already done upon him.</em>
He cannot be helped with words. He needs music. But the right music at the right place.

+ [Follow the Solas Cap to the first node] -> grove_explore


=== grove_moths ===
# image: blighted_grove
# music: ambient_grove_blighted
# strain: blight

The moths move as moths move — the rise and sink, the angle changes, the wing-flutter. But in silence.

It is deeply wrong, that silence where wing-sound should be. It is the wrongness of the Blight made precise: not destruction, but subtraction. The moths have not forgotten how to be moths. The Blight has simply removed one thing they were.

<em>This is what the Ciun does. It does not kill. It takes away.</em>
The Solas Cap pulses, pulling her east.

+ [Follow the Solas Cap to the first node] -> grove_explore


=== grove_explore ===
# image: blighted_grove
# music: ambient_grove_blighted_pulse
# strain: blight
~ strain = "blight"

The Solas Cap leads her by warmth and glow — brighter when she turns toward a node, dimmer when she turns away.

Three points in the grove. The first to the north, where a cluster of petrified birches stands around a patch of gray, crumbled earth. The second to the south, where a hollow in the ground holds pooled silence the way a bowl holds water. The third to the east, where the stag and the fox and the moths have gathered without knowing why, turning in circles.

Three wounds. Three strains.

<em>All right, Grandmother. I have come this far.</em>
+ [Go to the northern node — the crumbled earth] -> blight_node_1
+ [Go to the southern node — the hollow of silence] -> blight_node_2
+ [Go to the eastern node — where the creatures circle] -> blight_node_3


=== blight_node_1 ===
# image: blighted_grove
# music: blight_node_pulse
# strain: blight

The crumbled earth is at the base of three petrified birches. The stone bark of the nearest still shows the pattern of growth rings — it did not die, it simply stopped, mid-breath.

Beneath the surface, if she presses her hand to the ground: a tremor. Like something trying to push upward and finding stone where soil should be.

The Solas Cap blazes gold.

<em>Geantrai. Joy. This wound needs to remember what growing feels like.</em>
+ [Play Geantrai at the node] -> blight_node_1_play


=== blight_node_1_play ===
# image: blighted_grove
# music: geantrai_phrase_full
# strain: geantrai
~ strain = "geantrai"
~ node_1_healed = true

Brigid plays.

The Geantrai phrase rises bright and insistent — the same three notes she played at the well, but fuller here, more confident. She plays it through once, twice, three times.

The crumbled earth shivers.

A crack appears in the nearest stone trunk. Then another. Not breaking — opening. Gray giving way to reveal white beneath, then silver, then the living cream of birch bark as it was meant to be. Sap beads at the cracks and runs gold-bright in the strange Otherworld light.

The ground opens. New growth pushes through — not the slow growth of years, but the growth of memory restoring itself, returning to where it was before the silence came.

The stag raises his head from across the grove and takes two steps toward her.

{ node_2_healed && node_3_healed:
    -> grove_healed_scene
}

+ [Return to the grove] -> grove_explore


=== blight_node_2 ===
# image: blighted_grove
# music: blight_node_pulse_low
# strain: blight

The hollow is deep enough that Brigid has to step down into it. The silence here is different — thicker, layered. She can almost feel it pressing against her ears.

This is old grief. Not the stag's grief or the fox's. The grove's own grief, the accumulated loss of seven years without music, without the bond between the worlds. It has pooled here because it had nowhere else to go.

The Solas Cap glows silver-blue.

{ knows_goltrai:
    -> blight_node_2_known
- else:
    -> blight_node_2_unknown
}

=== blight_node_2_known ===
# image: blighted_grove
# music: blight_node_pulse_low
# strain: blight

<em>She knows the Goltrai. The keening phrase. This is what it was made for.</em>
+ [Play Goltrai at the hollow] -> blight_node_2_play

=== blight_node_2_unknown ===
# image: blighted_grove
# music: blight_node_pulse_low
# strain: blight

<em>She does not know the Goltrai phrase. But she knows what grief sounds like. She has heard it in Aisling's voice these past seven years.</em>
+ [Hum a keening phrase — improvise from what you know of grief] -> blight_node_2_improvise


=== blight_node_2_improvise ===
# image: blighted_grove
# music: goltrai_improvised
# strain: goltrai
~ strain = "goltrai"
~ knows_goltrai = true
~ node_2_healed = true

Brigid does not know the Goltrai phrase. But she knows grief.

She has heard it in the way Aisling's voice broke when she could no longer play the low notes. She has felt it in the silence where the wren used to sing. She starts to hum — not a melody she was taught, but a sound that acknowledges loss. A sound that says: *I know you are here. I know you were here before. I will not pretend you were not.*

The hollow listens.

And then something shifts in the air — the pooled silence does not vanish, but it loosens. The grief acknowledged, released, no longer stuck. The hollow brightens slightly, the Otherworld colors bleeding back in at the edges.

<em>So that is Goltrai. Not the phrase — the intention. The willingness to grieve.</em>
She does not have the formal phrase. But she has touched what it means.

{ node_1_healed && node_3_healed:
    -> grove_healed_scene
}

+ [Return to the grove] -> grove_explore


=== blight_node_2_play ===
# image: blighted_grove
# music: goltrai_phrase
# strain: goltrai
~ strain = "goltrai"
~ node_2_healed = true

Brigid plays the Goltrai phrase.

It keens. There is no other word for it. The notes fall in a spiral, low and aching, acknowledging loss with every interval. She plays it once. Twice. On the third repetition her own throat tightens.

<em>This is for you*, she thinks. *For everything this place has lost.</em>
The silence in the hollow does not vanish — it loosens. Layers of compressed grief releasing, the pooled stillness thinning, letting light through. The hollow fills with the colors of the Otherworld, blues and greens bleeding back in from the edges.

{ node_1_healed && node_3_healed:
    -> grove_healed_scene
}

+ [Return to the grove] -> grove_explore


=== blight_node_3 ===
# image: blighted_grove
# music: blight_node_pulse_high
# strain: blight

The creatures have gathered here without knowing why. The stag turns circles. The fox snaps at empty air. The moths cluster and scatter and cluster again, their silent wings beating faster and faster.

They are panicking. The Blight has them. Not petrified, not stolen from — just frightened. They have been frightened for seven years in a place where there is no comfort and nowhere to go.

And in their panic they trample the new growth, undo the healing that wants to happen.

The Solas Cap glows violet.

<em>Suantrai. The lullaby. Not for sleep — for peace. For the permission to rest.</em>
+ [Play Suantrai among the creatures] -> blight_node_3_play


=== blight_node_3_play ===
# image: blighted_grove
# music: suantrai_phrase_full
# strain: suantrai
~ strain = "suantrai"
~ node_3_healed = true

Brigid steps into the centre of the circling creatures and plays.

The Suantrai phrase descends — three turns, a held note, a breath of release. The stag's circling slows. The fox stops snapping. The moths settle on the silver birch branches, wings folded, and are still.

She plays it through again, softer. And again, softer still. Until it is barely a breath of melody, a suggestion of rest, a door held open.

The stag lowers his great head. The living antler almost touches the ground.

One by one, they settle.

{ node_1_healed && node_2_healed:
    -> grove_healed_scene
}

+ [Return to the grove] -> grove_explore


=== grove_healed_scene ===
# image: blighted_grove
# music: ambient_grove_healing
# strain: geantrai
~ strain = "geantrai"
~ grove_healed = true
~ blight_level = 10

The grove heals.

It happens slowly at first, then all at once — color flooding back into the birch leaves, silver-white bark regaining its living sheen, the petrified trunks cracking and breathing again one by one. The gray earth darkens, softens, becomes soil again. Small plants push through immediately, as though they have been waiting just below the surface.

The stag's stone antler cracks down the middle. Brigid watches as it crumbles — not tragically, but cleanly, the gray falling away to reveal new velvet already forming beneath. He shakes his head. He seems lighter.

The fox finds its shadow. It stares at it for a long moment, then trots away into the trees.

The moths rise together in a spiral, and this time — she hears them. A soft, dry, papery sound. The sound of moth-wings, which she has apparently never listened to carefully before and is now aware is one of the loveliest sounds she has ever heard.

A path opens to the east, past the healed trees.

+ [Follow the path east] -> luthier_workshop


=== luthier_workshop ===
# image: luthier_workshop
# music: ambient_ruin_still
# strain: none
~ strain = "none"

The workshop has been a ruin for some time.

Stone walls half-collapsed, the thatch rotted to almost nothing, weather coming in through a dozen gaps. But instruments are everywhere — scattered, damaged, but present. A harp with three strings intact. A frame drum, cracked. A set of bone pipes. And against the furthest wall, a great oak workbench covered in shavings and the tools of a craftsman who will not be returning.

The smell of old wood and dried glue. The smell of patient work, stopped.

Brigid picks her way through carefully.

The Solas Cap pulses, pulling her toward something at the workshop's centre: a low flat stone, set into the floor, covered in carved syllables.

+ [Examine the teaching stone] -> teaching_stone
+ [Read the luthier's journal on the workbench] -> luthier_journal
+ [Look at the scattered instruments] -> luthier_instruments


=== luthier_instruments ===
# image: harp_in_roots
# music: ambient_ruin_still
# strain: none

Brigid moves among the instruments with careful hands.

The harp: three strings, tuned to intervals she recognises. The frame drum: the crack goes through the rim but the skin is still taut. The bone pipes: intact, cleaned, waiting. Each instrument was made with love and skill, and each has endured.

She lifts the pipes. Runs her fingers over the stops. They are not her flute, but she understands them.

<em>Whoever worked here knew the strains. Every instrument is built for the Three Strains — the intervals are deliberate. This was not just a craftsman. This was someone who served the music.</em>
+ [Examine the teaching stone] -> teaching_stone
+ [Read the luthier's journal] -> luthier_journal


=== teaching_stone ===
# image: teaching_stone
# music: canntaireachd_teaching
# strain: suantrai
~ strain = "suantrai"
~ knows_canntaireachd = true

The syllables carved into the stone are not words. They are sounds — the sounds of a harp, rendered in mouth-music.

*Him him ho horo, da da din do...* She has heard Aisling do this, late at night when she thought Brigid was asleep. Singing the shapes of the strings without strings. Canntaireachd, the old art.

The stone responds to her touch. Warmth, and then — she does not quite understand how it happens — understanding. Not learned, but remembered. As though the knowledge was always in her voice, waiting for permission.

She opens her mouth and the syllables come out. Shaped right. Warm and resonant, better suited to enclosed spaces than the flute, better for close encounters and low stone ceilings.

<em>I have two instruments now.</em>
The teaching stone dims as she rises. Whatever it held, it has given.

+ [Read the luthier's journal] -> luthier_journal


=== luthier_journal ===
# image: healer_scroll
# music: ambient_ruin_still
# strain: goltrai
~ strain = "goltrai"
~ read_luthier_journal = true

The journal is small, bound in worn leather, its pages dense with small writing. Brigid reads by the Solas Cap's green light.

---

<em>Third month of summer. The harp strings are going out of tune again. I have re-strung the oak harp twice this season and still they slip. Something in the resonance of the place has shifted.</em>
<em>Sixth month. The standing stones are cold. All of them — I checked each one on the path north. Nothing. It was the stones' warmth that told me Cian was still playing. If they are cold...</em>
<em>Seventh month. The instruments know before we do. They always know. The wood feels it — the vibration that underlies vibration. The bond between the worlds, the flow through the Bile's roots. I think Cian has stopped.</em>
<em>I think he has died.</em>
<em>The source of the Blight is at Cnoc na Sí, at the roots of the Bile. Something is there now that I have no name for — a shape of silence, an absence that expands. They will call it the Ciun. The Quiet. It is not a creature. It is a wound. It is the negative space where Cian's music used to be.</em>
<em>The cure is not destroying it. You cannot destroy an absence. The cure is filling it.</em>
<em>Someone must play the Three Strains at the Bile's three roots, in sequence, and the last strain must be their own. Not Cian's music. Something new. Something that comes after.</em>
<em>I am too old. And my hands are wrong. But someone will come.</em>
---

She closes the journal.

+ [Follow the path east toward the River of Memory] -> river_arrival


=== river_arrival ===
# image: river_bank
# music: ambient_river_memory
# strain: goltrai
~ strain = "goltrai"

The underground river is not dark.

It glows. The water — if it is water — carries light from within, silver-blue, shifting. And as Brigid stands at its bank she begins to hear things in the sound of it. Not the sound of water moving over stones. Something else.

Voices.

Fragments of melody. A phrase of Geantrai, bright and complete, played with the confidence of someone who has played it ten thousand times. A keening Goltrai line, heart-breaking and precise. A Suantrai descent so calm it makes her shoulders drop.

These are the echoes of druids long dead, preserved in whatever flows through this river. The music they played, still sounding.

<em>This is where all the music goes. Everything ever played. It comes here.</em>
The bank on the far side is not far — twenty feet, perhaps. But the current between looks strong, and the voices are already making it hard to think clearly.

+ [Listen more deeply to the echoes] -> river_listen
+ [Attempt to cross immediately] -> river_cross_attempt


=== river_cross_attempt ===
# image: river_bank
# music: ambient_river_memory
# strain: goltrai

Brigid steps to the river's edge and reaches with one foot.

The water — if it is water — pulls. Not in a physical direction. It pulls inward, toward the voices, toward the past. She can feel herself beginning to sink into the memories, to become part of the current.

She pulls back.

<em>Not like that. Something else. The journal said: compose something of your own. A phrase the river has never heard before.</em>
+ [Compose an original phrase] -> river_compose


=== river_listen ===
# image: river_bank
# music: ambient_river_memory_deep
# strain: goltrai

She sits at the bank and listens.

The echoes come in fragments — centuries of music preserved in this underground current. She hears all three strains woven through one another, sometimes harmonising, sometimes at odds. Joy and grief and sleep. The full range of what music can do.

She hears, faintly, what she thinks might be Cian's voice — not his face, not his name, but a particular quality of the Geantrai phrase, a way of holding the middle note slightly longer than the others. Warm. Deliberate. The music of someone who loved what he was doing.

<em>He played here. For years he played here, and the echoes of it are still in this river.</em>
<em>I am sorry, Cian. You deserved to be heard for longer.</em>
She feels something shift in her chest — not grief exactly, but recognition. The understanding of what she is about to do.

+ [Compose an original phrase and cross] -> river_compose


=== river_compose ===
# image: river_bank
# music: river_compose_sequence
# strain: geantrai
~ strain = "geantrai"
~ crossed_river = true

Brigid takes out her flute.

She does not play any phrase she has been taught. She starts with a single note and listens to it over the river. Then another note beside it. Not a phrase she knows — something she does not know yet, that she is learning as she plays it.

It is not Aisling's Geantrai. It is not Cian's phrase. It is hers. A melody that begins with what she has heard in this place — the Otherworld light, the healed grove, the spirit's fading voice — and goes somewhere none of those things went before.

She plays it through once.

The river stills.

The voices fall quiet. The current slows. The glowing water withdraws from the centre, leaving a path of wet stone, and then dry stone, and then — a crossing.

The river listened. And it recognised something it had not heard before.

<em>The land wants to remember. But it also wants to hear something new.</em>
She crosses.

+ [Continue east toward Cnoc na Sí] -> cnoc_na_si_approach


// ═══════════════════════════════════════════════════════════
// ACT III — THE HEART
// ═══════════════════════════════════════════════════════════

=== cnoc_na_si_approach ===
# image: cnoc_na_si
# music: ambient_hill_approach
# strain: blight
~ strain = "blight"

The hill rises from the surrounding landscape like a held breath.

Cnoc na Sí — the Hill of the Faeries. At its summit, the Bile: the great sacred tree, impossibly tall, its trunk wider than a house. She can see it from here, against a sky that is neither day nor night.

It is gray.

She thought she was prepared for that. She was not.

The Bile stands gray and still, its branches bare, its bark cracked in long, deep lines that look like wounds. No birds. No moss. No movement. The silence around it is not the forest's ordinary silence — it is the silence of something enormous that has stopped.

She begins to climb.

+ [Continue up the hill] -> si_gathered


=== si_gathered ===
# image: cnoc_na_si
# music: ambient_si_gathered
# strain: suantrai
~ strain = "suantrai"

The spirits are gathered at the Bile's base.

Dozens of them. All translucent, all flickering at different frequencies, some barely visible at all. They stand in a loose circle around the base of the great tree, facing outward, as though guarding something — or waiting for something.

When Brigid crests the hill they turn.

They look at her for a long moment, all those spring-water eyes.

Then, slowly, the circle opens.

<em>Seven years*, she thinks. *They have been waiting here for seven years.</em>
One spirit — older-seeming than the others, its form more stable — moves forward.

"Human child. You have come a long way." Its voice has the same everywhere-and-nowhere quality as the Forest Spirit's, but calmer. Steadier. "We felt the grove healing. We felt the river part. We have been hoping."

+ ["Tell me about Cian."] -> truth_cian
+ ["Tell me about the Ciun."] -> truth_ciun
+ ["I know what I need to do. Show me the roots."] -> bile_approach


=== truth_cian ===
# image: cnoc_na_si
# music: ambient_si_gathered
# strain: goltrai
~ strain = "goltrai"

The old spirit is still for a moment.

"Cian." The name settles into the air like a stone into water. "Keeper of the Bile. He played here each day — each dawn and each dusk — for longer than you have years to count. The Three Strains through the roots. Joy and grief and sleep, braided into the tree itself."

"He was kind. Very old. He knew the end was coming and he tried to prepare, but there was no one to take his place. The other druids were scattered, or diminished, or—" The spirit pauses. "Or they simply did not hear the call."

"He played his last phrase on a moonless night in autumn, seven years ago. By morning the stones were cold."

The spirits around the circle have bowed their heads.

"The music he played every day — it had become part of the Bile's life. When it stopped, the tree did not know how to be without it. And neither did we."

+ ["What is the Ciun?"] -> truth_ciun
+ ["I will play for the tree now."] -> truth_learned


=== truth_ciun ===
# image: bile_tree_close
# music: ambient_ciun
# strain: blight
~ strain = "blight"

The old spirit gestures toward the Bile, and Brigid looks — really looks — at the space around its roots.

There. A distortion. Like heat shimmer, but cold. Like looking through imperfect glass at the base of the trunk. Where it touches the bark, the gray deepens, and the cracks in the bark look rawer.

"The Ciun," the spirit says. "The Quiet. It is not a creature. It does not intend harm. It is the shape of Cian's absence — the negative space where his music used to be."

"It grows because nothing has filled it. A wound grows, when nothing tends it."

Brigid watches the distortion move — slow, unconscious, like breathing.

"It is not your enemy," the spirit says quietly. "It is grief, unwitnessed. It is silence, unfilled. It needs music, not defeat."

+ ["I understand. Show me the roots."] -> truth_learned


=== truth_learned ===
# image: bile_tree_close
# music: ambient_bile_dying
# strain: blight
~ strain = "blight"

Brigid stands at the base of the Bile and places her palm against the cracked bark.

The tree is not dead. She can feel it — faint, deep, stubborn. The tree is waiting. It has been waiting for seven years for someone to come and play.

The three great roots curve out from the base, running under the soil like half-buried shoulders. Each one is a different shade of gray. The first: gray-silver, cold. The second: gray-blue, heavy. The third: gray-white, almost translucent.

The Ciun drifts near the first root and she feels the cold of it from three feet away.

<em>Three strains. Three roots. This is what the luthier's journal meant.</em>
She knows what she has to do. She knows what order.

+ [Approach the first root] -> bile_approach


=== bile_approach ===
# image: bile_tree_close
# music: ambient_bile_dying
# strain: blight
~ strain = "blight"

The three roots of the Bile reach outward from the trunk like the arms of someone asking for help.

The Solas Cap blazes in Brigid's cloak, so bright it hurts to look at. The spirits at the hilltop's edge are watching, still as stone.

The Ciun circles the roots slowly, trailing cold.

<em>Goltrai first. The lament. Cian died and no one sang for him. The tree mourned and no one sat with it. Seven years of grief, unacknowledged.</em>
<em>Goltrai first.</em>
+ [Go to the first root — Goltrai] -> bile_root_1


=== bile_root_1 ===
# image: bile_root_goltrai
# music: goltrai_full_phrase
# strain: goltrai
~ strain = "goltrai"

The first root is cold under Brigid's hands.

She does not play immediately. She kneels beside it and holds it. Just holds it. Lets the cold of it come into her palms.

<em>For Cian. For the years of his playing, which sustained the world. For the years of his silence, which was not his choice. For the tree that waited.</em>
She plays.

The Goltrai rises — the keening phrase, every interval aching, every note acknowledging loss. She plays it with everything she has heard in this place: the hollowed grove, the pooled silence, the river's voices, Aisling's fading hands.

The root shudders.

Color returns to the bark — gray giving way to dark brown, the living brown of old oak. The crack running along the root's length seals itself slowly, the way ice closes over water.

Behind her, she hears the spirits. They are weeping. Not human weeping — something else. A sound like wind through multiple stones, pitched and sorrowful.

<em>Good*, she thinks. *That is exactly right. That is what this needed.</em>
+ [Move to the second root — Suantrai] -> bile_root_2


=== bile_root_2 ===
# image: bile_root_suantrai
# music: suantrai_full_phrase
# strain: suantrai
~ strain = "suantrai"

The Ciun is closer now. She can feel it at the edge of her vision.

But it is not advancing. It is — watching. If an absence can watch. If a wound can be curious.

<em>You have been spreading for seven years because no one told you it was all right to stop. No one sang you to sleep.</em>
Brigid crouches at the second root and plays the Suantrai.

The descending spiral. Three turns. A held note. A breath of release.

She plays it for the Ciun. Not at it — for it. For the silence, not against it. Telling it: *rest. You do not need to keep expanding. You are allowed to be small. You are allowed to be the pause between notes.*

The air warms.

The distortion softens. It does not vanish but it contracts — slightly, slowly, the way a fist unclenches.

The second root loses its blue-gray and returns to living wood, and along the bark she can see something — she is almost certain — that looks like movement. Sap, moving again, after seven years.

+ [Move to the third root — Geantrai] -> bile_root_3


=== bile_root_3 ===
# image: bile_root_geantrai
# music: geantrai_final
# strain: geantrai
~ strain = "geantrai"

The third root.

She knows what is needed and it is the hardest thing she has been asked to do. Not the Geantrai phrase Aisling taught her. Not Cian's music. Her own.

The melody she composed at the river — the one the water recognised, the one that belonged to her and this journey and this moment.

<em>I do not know if I am good enough for this. I know I am the one who is here.</em>
She raises the flute.

She plays the melody she found at the river, and she adds to it — the notes she has gathered on this whole long journey. The Geantrai brightness of the healed well. The violet pulse of the cairn door opening. The grove's relief. The river's recognition. All of it braided into a phrase that does not exist anywhere except in this moment, played by this person, for this tree.

The third root splits.

Not breaks — opens, the way a seed opens, the way a door opens. Green light pours out from within, warm and bright and gold-green, and where it touches the gray bark above it the gray retreats, and the bare branches high above begin to move.

-> restoration


=== restoration ===
# image: restoration
# music: restoration_full
# strain: geantrai
~ strain = "geantrai"
~ blight_level = 0

The Three Strains merge.

She did not plan it. It simply happens — the Goltrai still resonating in the first root, the Suantrai in the second, and now her Geantrai completing the braid. All three sounding at once in the great tree, traveling upward through the trunk, branching into every branch, reaching the furthest twig.

The Bile groans.

A deep sound, not musical, not language — the sound of something enormous remembering that it is alive.

Then it shakes.

And then it blooms.

Leaves burst from bare branches. Not slowly — all at once, an explosion of gold and green and silver, every branch suddenly full, full beyond what she has seen on any tree, the leaves catching the Otherworld light and pouring it outward like a second sun.

Birds appear from nowhere — wrens and blackbirds and starlings and one white-tailed eagle, circling high, calling.

The spirits at the hill's edge solidify. She can see them clearly now — not translucent, not flickering. Present. Here. Laughing. Some of them are actually laughing, the sound like water over stone.

The river of memory far below surges, and color washes outward from Cnoc na Sí in every direction, dawn-light and green, a tide of returned music spreading across the land.

The Ciun does not vanish.

It shrinks. Softens. Becomes something small and quiet at the base of the restored trunk — a pause between notes, a breath between phrases. A space in the music that is not absence but rest.

<em>Silence is part of music. It just cannot be allowed to become the only sound.</em>
Brigid stands at the root of the Bile with green light on her face and birds crying overhead, and she weeps. She is not sad. She does not have a word for what she is.

+ [Begin the journey home] -> return_journey


=== return_journey ===
# image: cairn_passage
# music: ambient_return_journey
# strain: geantrai
~ strain = "geantrai"

The spirits accompany her to the cairn's mouth.

They do not speak much. They do not need to. The Forest Spirit is among them — she sees it near the back of the group, and its form is more solid now, its edges cleaner. It lifts one hand when she looks at it. She lifts hers in return.

The cairn passage is different on the way back. The harp sound from below is gone — no longer a single sustained note but something fuller, more complex, as though many strings are sounding together somewhere very deep.

The Solas Cap in her cloak pulses warmly, steadily. Not searching now. Simply present.

She steps through.

-> forest_clearing_return


// ═══════════════════════════════════════════════════════════
// EPILOGUE
// ═══════════════════════════════════════════════════════════

=== forest_clearing_return ===
# image: forest_restored
# music: ambient_forest_restored
# strain: geantrai
~ strain = "geantrai"

The forest is transformed.

She steps from the cairn's dark passage into a world that has remembered itself. The oak leaves are green — not the gray-edged green she left, but full green, deep and alive. The well at the clearing's centre overflows. Water runs over the lip and down the mossy stone and into the grass, and the grass is very, very green.

The standing stone hums. She can hear it from across the clearing. Not the faint tremor she found at the beginning of this journey — a clear, warm tone, the Geantrai glyph alive with light.

And from somewhere in the canopy above: a wren.

Singing.

The sound is so ordinary and so entirely right that Brigid has to stop walking and simply listen to it. The wren, singing at dawn, as wrens do. As the wren in the hawthorn outside Aisling's door used to do, before the silence came.

<em>I did it. It worked.</em>
<em>I am different now from the person who walked into this clearing at first light.</em>
She is still standing at the well, listening to the wren, when she sees her grandmother.

+ [Go to Aisling] -> aisling_reunion


=== aisling_reunion ===
# image: settlement_gate
# music: ambient_settlement_restored
# strain: geantrai
~ strain = "geantrai"

Aisling is waiting at the clearing's eastern edge, where the forest opens toward the settlement path.

She is upright. Color in her face that was not there before Brigid left. Her hair is still ash-gray — that will not change — but her hands, as Brigid comes closer, are different. The gray has retreated from her fingers. The skin is warmer. She reaches out and takes Brigid's hands and holds them.

For a moment neither speaks.

Then Aisling says: "What did you play, at the Bile?"

Brigid considers.

"Old music," she says. "And new music. At the same time. I'm not sure I can explain it better than that."

Aisling is quiet for a moment. Her eyes are very bright.

"That is the way of the druid," she says.

+ [Ask about what comes next] -> ending_prelude
+ [Just stand here for a moment longer] -> ending_prelude


=== ending_prelude ===
# image: settlement_gate
# music: ambient_settlement_restored
# strain: geantrai

"Will you come home?" Aisling asks.

"Yes," Brigid says. "For a while."

The old woman studies her face. "But not forever."

"No." Brigid looks east, past the trees, toward the horizon. "The luthier's journal said there are other sacred sites. Other Blight wounds. The bond between the worlds frays everywhere Cian could not reach."

She pauses.

"Someone has to tend it."

Aisling nods, slowly. "When did you stop being my apprentice?"

"Somewhere in the Otherworld," Brigid says. "I'm not sure exactly where."

The old woman laughs. It is the first time Brigid has heard her laugh in two years.

+ [A few days later—] -> ending


=== ending ===
# image: forest_restored
# music: ending_theme
# strain: geantrai
~ strain = "geantrai"

Three days later.

The settlement is alive with sound — doors opening, children, animals, music from two houses at once. Color has returned to everything. The hawthorn outside Aisling's door is white with late-season blossom that arrived overnight, as though the plant had been holding it, waiting.

Brigid stands at the well in the morning, satchel on her back, flute at her belt. The Solas Cap, wrapped in its fold of cloak, pulses warmly against her side.

She has said her goodbyes.

She takes up the flute and plays a single Geantrai phrase — three notes climbing, a turn, a gentle resolve. The well reflects the sound back to her, the water amplifying it, sending it out through the trees.

Somewhere east of here: another hill. Another old tree. Another silence that has been spreading for too long, waiting for someone with the old listening.

She is the Keeper of the Bile.

She walks east.

-> END
