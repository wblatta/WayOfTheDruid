class_name SideView
extends Node2D
## Adventure room — point-and-click exploration view.
## Builds a 960x180 test room (3 screens wide) with walkable area,
## hotspots, an NPC, and a collectible item.
## Art composed from layered ColorRect nodes in a LucasArts-inspired style.

const LEVEL_WIDTH: float = 960.0
const LEVEL_HEIGHT: float = 180.0
const SPAWN_POS := Vector2(80.0, 150.0)
const GROUND_Y: float = 153.0

var _brigid: Brigid
var _brigid_scene: PackedScene = preload("res://src/entities/brigid/brigid.tscn")
var _background_sprite: Sprite2D

@onready var _nav_region: NavigationRegion2D = $NavigationRegion2D


func _ready() -> void:
	_build_background_sprite()
	_build_room()
	_setup_walkable_area()
	_place_hotspots()
	_spawn_brigid()
	_setup_camera_limits()


func activate() -> void:
	visible = true


func deactivate() -> void:
	visible = false


func get_brigid() -> Brigid:
	return _brigid


# ── Room Construction ──────────────────────────────────────────────────────

func _build_background_sprite() -> void:
	# Load AI-generated background from AssetManager
	var bg_texture := AssetManager.get_asset("bg_forest_clearing")
	if bg_texture:
		_background_sprite = Sprite2D.new()
		_background_sprite.texture = bg_texture
		_background_sprite.centered = false
		_background_sprite.position = Vector2.ZERO
		_background_sprite.z_index = -100  # Behind all procedural content
		add_child(_background_sprite)
		print("[SideView] Loaded AI-generated background: bg_forest_clearing")
	else:
		push_warning("[SideView] Failed to load background, falling back to procedural")


func _build_room() -> void:
	_build_sky()
	_build_distant_hills()
	_build_tree_line()
	_build_ground()
	_build_screen1_clearing()
	_build_screen2_path()
	_build_screen3_cairn()


# ── Sky Layer ──────────────────────────────────────────────────────────────

func _build_sky() -> void:
	# Upper sky
	_add_rect(0, 0, LEVEL_WIDTH, 100, Palette.SKY_MORNING)
	# Lower sky (warmer tone)
	_add_rect(0, 80, LEVEL_WIDTH, 40, Palette.SKY_NOON)

	# Wispy clouds (semi-transparent white)
	var cloud_color := Color(1, 1, 1, 0.15)
	_add_rect(50, 18, 40, 3, cloud_color)
	_add_rect(60, 16, 25, 2, cloud_color)
	_add_rect(200, 25, 55, 3, cloud_color)
	_add_rect(210, 23, 35, 2, cloud_color)
	_add_rect(420, 12, 45, 3, cloud_color)
	_add_rect(430, 10, 28, 2, cloud_color)
	_add_rect(650, 30, 50, 3, cloud_color)
	_add_rect(660, 28, 30, 2, cloud_color)
	_add_rect(850, 20, 38, 3, cloud_color)


# ── Distant Hills ─────────────────────────────────────────────────────────

func _build_distant_hills() -> void:
	# Overlapping hill shapes in muted blue-gray, back to front
	_add_rect(0, 85, 200, 35, Palette.GOLTRAI_ICE.darkened(0.3))
	_add_rect(120, 80, 250, 40, Palette.GOLTRAI_MIST.darkened(0.1))
	_add_rect(300, 88, 220, 32, Palette.GOLTRAI_ICE.darkened(0.2))
	_add_rect(500, 82, 260, 38, Palette.GOLTRAI_MIST.darkened(0.15))
	_add_rect(720, 86, 240, 34, Palette.GOLTRAI_ICE.darkened(0.25))
	# Gentle gradient transition
	_add_rect(0, 108, LEVEL_WIDTH, 8, Palette.GOLTRAI_MIST.darkened(0.1))


# ── Tree Line (Silhouette Backdrop) ───────────────────────────────────────

func _build_tree_line() -> void:
	# Solid dark fill behind canopy bumps
	_add_rect(0, 110, LEVEL_WIDTH, 43, Palette.FOREST_DEEP)

	# Canopy bumps above the fill line — varying sizes for natural look
	var bumps := [
		[10, 98, 20, 14], [35, 95, 25, 17], [65, 100, 18, 12],
		[100, 93, 22, 19], [140, 97, 20, 15], [180, 94, 26, 18],
		[225, 99, 18, 13], [260, 96, 24, 16], [300, 92, 20, 20],
		[340, 98, 22, 14], [380, 95, 26, 17], [420, 100, 18, 12],
		[455, 93, 24, 19], [495, 97, 20, 15], [535, 94, 22, 18],
		[575, 99, 18, 13], [610, 96, 26, 16], [655, 100, 20, 12],
		[700, 95, 24, 17],
	]
	for b in bumps:
		_add_rect(b[0], b[1], b[2], b[3], Palette.FOREST_DEEP)

	# Fog strip for atmosphere
	_add_rect(0, 108, LEVEL_WIDTH, 10, Color(Palette.FOG.r, Palette.FOG.g, Palette.FOG.b, 0.25))


# ── Ground Layers ─────────────────────────────────────────────────────────

func _build_ground() -> void:
	# Deep earth (lowest)
	_add_rect(0, 158, LEVEL_WIDTH, 22, Palette.EARTH_DARK)
	# Surface soil
	_add_rect(0, GROUND_Y, LEVEL_WIDTH, 6, Palette.EARTH_SOIL)
	# Grass strip on top
	_add_rect(0, 151, LEVEL_WIDTH, 3, Palette.FOREST_CANOPY)

	# Deterministic grass tufts
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(60):
		var gx := rng.randf_range(0, LEVEL_WIDTH - 4)
		var gw := rng.randf_range(2, 5)
		var gc: Color = Palette.FOREST_MOSS if rng.randf() > 0.5 else Palette.FOREST_FERN
		_add_rect(gx, 150 + rng.randf_range(-1, 1), gw, 2, gc)

	# Path sections (EARTH_CLAY)
	_add_rect(60, GROUND_Y, 50, 4, Palette.EARTH_CLAY)
	_add_rect(130, GROUND_Y, 40, 4, Palette.EARTH_CLAY)
	_add_rect(350, GROUND_Y, 60, 4, Palette.EARTH_CLAY)
	_add_rect(500, GROUND_Y, 45, 4, Palette.EARTH_CLAY)
	_add_rect(700, GROUND_Y, 55, 4, Palette.EARTH_CLAY)
	_add_rect(800, GROUND_Y, 70, 4, Palette.EARTH_CLAY)

	# Pebbles
	var pebble_color := Palette.STONE_GREY
	for i in range(20):
		var px := rng.randf_range(0, LEVEL_WIDTH - 2)
		_add_rect(px, GROUND_Y + rng.randf_range(1, 4), 2, 1, pebble_color)


# ── Screen 1 (0-320): Forest Clearing ─────────────────────────────────────

func _build_screen1_clearing() -> void:
	_build_large_oak(50, GROUND_Y)
	_build_medium_tree(275, GROUND_Y)
	_build_well(105, GROUND_Y)


func _build_large_oak(x: float, ground_y: float) -> void:
	# Visible roots
	_add_rect(x - 12, ground_y - 3, 8, 5, Palette.BARK)
	_add_rect(x + 10, ground_y - 2, 7, 4, Palette.BARK)
	_add_rect(x - 8, ground_y - 1, 5, 3, Palette.EARTH_CLAY)

	# Thick trunk
	_add_rect(x - 5, ground_y - 40, 14, 42, Palette.BARK)
	# Trunk bark highlight
	_add_rect(x - 2, ground_y - 38, 4, 36, Palette.EARTH_CLAY)
	# Trunk shadow side
	_add_rect(x + 6, ground_y - 38, 3, 36, Palette.EARTH_DARK)

	# Branching limbs
	_add_rect(x - 14, ground_y - 36, 10, 3, Palette.BARK)
	_add_rect(x + 8, ground_y - 34, 12, 3, Palette.BARK)
	_add_rect(x - 10, ground_y - 42, 8, 3, Palette.BARK)
	_add_rect(x + 6, ground_y - 44, 10, 3, Palette.BARK)

	# Canopy — deep (largest, darkest)
	_add_rect(x - 28, ground_y - 65, 60, 30, Palette.FOREST_DEEP)
	_add_rect(x - 24, ground_y - 70, 52, 10, Palette.FOREST_DEEP)

	# Canopy — mid
	_add_rect(x - 22, ground_y - 62, 48, 24, Palette.FOREST_CANOPY)
	_add_rect(x - 18, ground_y - 68, 40, 10, Palette.FOREST_CANOPY)

	# Canopy — highlight bumps
	_add_rect(x - 16, ground_y - 60, 8, 6, Palette.FOREST_MOSS)
	_add_rect(x - 4, ground_y - 64, 10, 5, Palette.FOREST_MOSS)
	_add_rect(x + 10, ground_y - 58, 7, 5, Palette.FOREST_MOSS)
	_add_rect(x - 10, ground_y - 66, 6, 4, Palette.FOREST_FERN)
	_add_rect(x + 4, ground_y - 68, 8, 4, Palette.FOREST_FERN)

	# Canopy top edge bumps for organic shape
	_add_rect(x - 20, ground_y - 68, 10, 4, Palette.FOREST_DEEP)
	_add_rect(x - 6, ground_y - 72, 14, 5, Palette.FOREST_DEEP)
	_add_rect(x + 12, ground_y - 66, 10, 4, Palette.FOREST_DEEP)


func _build_medium_tree(x: float, ground_y: float) -> void:
	# Roots
	_add_rect(x - 6, ground_y - 2, 5, 4, Palette.BARK)
	_add_rect(x + 4, ground_y - 1, 4, 3, Palette.BARK)

	# Trunk
	_add_rect(x - 3, ground_y - 28, 8, 30, Palette.BARK)
	# Bark highlight
	_add_rect(x - 1, ground_y - 26, 3, 24, Palette.EARTH_CLAY)
	# Shadow
	_add_rect(x + 3, ground_y - 26, 2, 24, Palette.EARTH_DARK)

	# Branch
	_add_rect(x - 8, ground_y - 24, 6, 2, Palette.BARK)
	_add_rect(x + 5, ground_y - 26, 8, 2, Palette.BARK)

	# Canopy — deep
	_add_rect(x - 16, ground_y - 48, 36, 22, Palette.FOREST_DEEP)
	_add_rect(x - 12, ground_y - 52, 28, 6, Palette.FOREST_DEEP)

	# Canopy — mid
	_add_rect(x - 12, ground_y - 46, 28, 18, Palette.FOREST_CANOPY)

	# Canopy — highlights
	_add_rect(x - 8, ground_y - 44, 6, 4, Palette.FOREST_MOSS)
	_add_rect(x + 2, ground_y - 46, 8, 4, Palette.FOREST_FERN)
	_add_rect(x - 4, ground_y - 50, 5, 3, Palette.FOREST_MOSS)


func _build_well(x: float, ground_y: float) -> void:
	# Stone base with individual block details
	_add_rect(x - 10, ground_y - 18, 22, 20, Palette.STONE_GREY)
	# Block detail lines (horizontal mortar)
	_add_rect(x - 10, ground_y - 14, 22, 1, Palette.STONE_DARK)
	_add_rect(x - 10, ground_y - 10, 22, 1, Palette.STONE_DARK)
	_add_rect(x - 10, ground_y - 6, 22, 1, Palette.STONE_DARK)
	# Vertical mortar lines
	_add_rect(x - 4, ground_y - 18, 1, 20, Palette.STONE_DARK)
	_add_rect(x + 3, ground_y - 18, 1, 20, Palette.STONE_DARK)

	# Dark interior (top of well)
	_add_rect(x - 7, ground_y - 18, 16, 4, Palette.SHADOW)
	# Stone rim
	_add_rect(x - 11, ground_y - 20, 24, 3, Palette.STONE_LIGHT)

	# Support posts
	_add_rect(x - 10, ground_y - 32, 2, 14, Palette.BARK)
	_add_rect(x + 10, ground_y - 32, 2, 14, Palette.BARK)
	# Little roof
	_add_rect(x - 12, ground_y - 34, 26, 3, Palette.EARTH_DARK)
	_add_rect(x - 10, ground_y - 36, 22, 3, Palette.BARK)

	# Rope
	_add_rect(x + 1, ground_y - 32, 1, 14, Palette.EARTH_CLAY)

	# Moss patches on well base
	_add_rect(x - 9, ground_y - 4, 3, 2, Palette.FOREST_MOSS)
	_add_rect(x + 6, ground_y - 8, 2, 3, Palette.FOREST_MOSS)


# ── Screen 2 (320-640): Forest Path ───────────────────────────────────────

func _build_screen2_path() -> void:
	_build_medium_tree(355, GROUND_Y)
	_build_standing_stone(488, GROUND_Y)
	_build_medium_tree(580, GROUND_Y)
	_build_undergrowth()


func _build_standing_stone(x: float, ground_y: float) -> void:
	# Tapered monolith (wider at base, narrower at top)
	_add_rect(x - 8, ground_y - 38, 18, 40, Palette.STONE_LIGHT)
	# Taper: narrower top section
	_add_rect(x - 6, ground_y - 44, 14, 8, Palette.STONE_LIGHT)
	_add_rect(x - 4, ground_y - 48, 10, 6, Palette.STONE_LIGHT)

	# Shadow side (right)
	_add_rect(x + 6, ground_y - 38, 4, 38, Palette.STONE_GREY)
	_add_rect(x + 4, ground_y - 44, 4, 8, Palette.STONE_GREY)

	# Ogham inscription lines (vertical line + ticks)
	_add_rect(x - 2, ground_y - 34, 1, 24, Palette.STONE_CHALK)
	# Ticks across the line
	_add_rect(x - 4, ground_y - 32, 5, 1, Palette.STONE_CHALK)
	_add_rect(x - 3, ground_y - 28, 4, 1, Palette.STONE_CHALK)
	_add_rect(x - 4, ground_y - 24, 5, 1, Palette.STONE_CHALK)
	_add_rect(x - 3, ground_y - 20, 3, 1, Palette.STONE_CHALK)
	_add_rect(x - 4, ground_y - 16, 5, 1, Palette.STONE_CHALK)

	# Lichen patches
	_add_rect(x - 6, ground_y - 10, 3, 2, Palette.FOREST_LICHEN)
	_add_rect(x + 2, ground_y - 36, 2, 3, Palette.FOREST_LICHEN)
	_add_rect(x - 4, ground_y - 42, 2, 2, Palette.FOREST_LICHEN)


func _build_undergrowth() -> void:
	# Ferns
	_add_rect(370, GROUND_Y - 6, 6, 6, Palette.FOREST_FERN)
	_add_rect(373, GROUND_Y - 8, 3, 3, Palette.FOREST_FERN)
	_add_rect(450, GROUND_Y - 5, 5, 5, Palette.FOREST_FERN)
	_add_rect(520, GROUND_Y - 7, 7, 7, Palette.FOREST_FERN)
	_add_rect(523, GROUND_Y - 9, 4, 3, Palette.FOREST_FERN)

	# Heather flowers (purple clumps)
	_add_rect(395, GROUND_Y - 5, 4, 5, Palette.HEATHER)
	_add_rect(396, GROUND_Y - 7, 2, 2, Palette.HEATHER)
	_add_rect(550, GROUND_Y - 4, 5, 4, Palette.HEATHER)
	_add_rect(551, GROUND_Y - 6, 3, 2, Palette.THISTLE)

	# Thistle
	_add_rect(430, GROUND_Y - 8, 2, 8, Palette.FOREST_CANOPY)
	_add_rect(428, GROUND_Y - 10, 6, 3, Palette.THISTLE)

	# Clover patches
	_add_rect(470, GROUND_Y - 3, 6, 3, Palette.CLOVER)
	_add_rect(610, GROUND_Y - 3, 5, 3, Palette.CLOVER)


# ── Screen 3 (640-960): Ruined Cairn ──────────────────────────────────────

func _build_screen3_cairn() -> void:
	_build_cairn_mound(740, GROUND_Y)
	_build_cairn_door(835, GROUND_Y)
	_build_cairn_rubble(GROUND_Y)


func _build_cairn_mound(x: float, ground_y: float) -> void:
	# Mound of visible stone blocks — varied dark tones
	# Bottom row (widest)
	_add_rect(x - 30, ground_y - 12, 65, 14, Palette.STONE_DARK)

	# Individual blocks visible
	_add_rect(x - 28, ground_y - 10, 12, 10, Palette.STONE_GREY)
	_add_rect(x - 14, ground_y - 10, 10, 10, Palette.STONE_DOLMEN)
	_add_rect(x - 2, ground_y - 10, 14, 10, Palette.STONE_GREY)
	_add_rect(x + 14, ground_y - 10, 10, 10, Palette.STONE_DARK)
	_add_rect(x + 26, ground_y - 10, 8, 10, Palette.STONE_DOLMEN)

	# Second row
	_add_rect(x - 24, ground_y - 22, 52, 12, Palette.STONE_DARK)
	_add_rect(x - 22, ground_y - 20, 10, 8, Palette.STONE_DOLMEN)
	_add_rect(x - 10, ground_y - 20, 12, 8, Palette.STONE_GREY)
	_add_rect(x + 4, ground_y - 20, 10, 8, Palette.STONE_DOLMEN)
	_add_rect(x + 16, ground_y - 20, 8, 8, Palette.STONE_GREY)

	# Top row (narrowest)
	_add_rect(x - 18, ground_y - 30, 40, 10, Palette.STONE_DARK)
	_add_rect(x - 16, ground_y - 28, 12, 6, Palette.STONE_DOLMEN)
	_add_rect(x - 2, ground_y - 28, 10, 6, Palette.STONE_GREY)
	_add_rect(x + 10, ground_y - 28, 8, 6, Palette.STONE_DOLMEN)

	# Moss on stones
	_add_rect(x - 26, ground_y - 6, 4, 2, Palette.FOREST_MOSS)
	_add_rect(x + 10, ground_y - 16, 3, 2, Palette.FOREST_MOSS)
	_add_rect(x - 12, ground_y - 24, 3, 2, Palette.FOREST_MOSS)


func _build_cairn_door(x: float, ground_y: float) -> void:
	# Left jamb
	_add_rect(x - 16, ground_y - 38, 8, 40, Palette.STONE_DOLMEN)
	# Left jamb inner shadow
	_add_rect(x - 10, ground_y - 36, 3, 36, Palette.STONE_DARK)

	# Right jamb
	_add_rect(x + 8, ground_y - 38, 8, 40, Palette.STONE_DOLMEN)
	# Right jamb inner shadow
	_add_rect(x + 8, ground_y - 36, 3, 36, Palette.STONE_DARK)

	# Dark interior
	_add_rect(x - 8, ground_y - 36, 16, 38, Palette.SHADOW)

	# Mystical purple glow inside (faint)
	var glow_color := Color(Palette.SUANTRAI_TWILIGHT.r, Palette.SUANTRAI_TWILIGHT.g, Palette.SUANTRAI_TWILIGHT.b, 0.3)
	_add_rect(x - 6, ground_y - 30, 12, 28, glow_color)
	var glow_inner := Color(Palette.SUANTRAI_LAVENDER.r, Palette.SUANTRAI_LAVENDER.g, Palette.SUANTRAI_LAVENDER.b, 0.15)
	_add_rect(x - 4, ground_y - 24, 8, 20, glow_inner)

	# Lintel (top stone)
	_add_rect(x - 18, ground_y - 42, 36, 6, Palette.STONE_GREY)
	# Gold knotwork carving on lintel
	_add_rect(x - 10, ground_y - 41, 20, 3, Palette.CELTIC_GOLD_KNOT)
	# Knotwork detail dots
	_add_rect(x - 8, ground_y - 40, 2, 1, Palette.GEANTRAI_BRIGHT_GOLD)
	_add_rect(x - 2, ground_y - 40, 2, 1, Palette.GEANTRAI_BRIGHT_GOLD)
	_add_rect(x + 4, ground_y - 40, 2, 1, Palette.GEANTRAI_BRIGHT_GOLD)

	# Celtic spiral carvings on left jamb
	_add_rect(x - 14, ground_y - 28, 3, 3, Palette.STONE_CHALK)
	_add_rect(x - 15, ground_y - 27, 1, 1, Palette.STONE_CHALK)
	_add_rect(x - 14, ground_y - 20, 3, 3, Palette.STONE_CHALK)

	# Celtic spiral carvings on right jamb
	_add_rect(x + 12, ground_y - 28, 3, 3, Palette.STONE_CHALK)
	_add_rect(x + 12, ground_y - 20, 3, 3, Palette.STONE_CHALK)
	_add_rect(x + 13, ground_y - 19, 1, 1, Palette.STONE_CHALK)


func _build_cairn_rubble(ground_y: float) -> void:
	# Scattered rubble around the cairn
	_add_rect(680, ground_y - 4, 5, 4, Palette.STONE_GREY)
	_add_rect(690, ground_y - 3, 4, 3, Palette.STONE_DOLMEN)
	_add_rect(700, ground_y - 5, 6, 5, Palette.STONE_DARK)
	_add_rect(870, ground_y - 3, 4, 3, Palette.STONE_GREY)
	_add_rect(880, ground_y - 4, 5, 4, Palette.STONE_DOLMEN)
	_add_rect(895, ground_y - 3, 3, 3, Palette.STONE_DARK)
	_add_rect(910, ground_y - 4, 4, 4, Palette.STONE_GREY)

	# Moss on rubble
	_add_rect(701, ground_y - 6, 2, 2, Palette.FOREST_MOSS)
	_add_rect(881, ground_y - 5, 2, 2, Palette.FOREST_MOSS)
	# Glowing moss near cairn entrance
	_add_rect(900, ground_y - 5, 4, 3, Palette.FOREST_LICHEN)


# ── Navigation & Spawning ─────────────────────────────────────────────────

func _setup_walkable_area() -> void:
	var nav_poly := NavigationPolygon.new()
	# Walkable ground strip spanning the room
	var outline := PackedVector2Array([
		Vector2(0, 135),
		Vector2(960, 135),
		Vector2(960, 165),
		Vector2(0, 165),
	])
	nav_poly.add_outline(outline)
	var source_geo := NavigationMeshSourceGeometryData2D.new()
	NavigationServer2D.parse_source_geometry_data(nav_poly, source_geo, _nav_region)
	NavigationServer2D.bake_from_source_geometry_data(nav_poly, source_geo)
	_nav_region.navigation_polygon = nav_poly


func _place_hotspots() -> void:
	# Old Well (Screen 1)
	var well := _create_hotspot(
		"old_well", "Old Well", "interact",
		Vector2(105, 140), Vector2(24, 36),
		Vector2(130, 150),
		"A moss-covered well. The bucket is missing."
	)
	add_child(well)

	# Standing Stone (Screen 2)
	var stone := _create_hotspot(
		"standing_stone", "Standing Stone", "look",
		Vector2(488, 130), Vector2(20, 48),
		Vector2(470, 150),
		"Ancient ogham markings spiral up the stone."
	)
	add_child(stone)

	# Forest Spirit NPC (Screen 2)
	var spirit := _create_npc(
		"forest_spirit", "Forest Spirit", "spirit_greeting",
		Vector2(540, 140), Vector2(500, 150),
		"A shimmering figure between the trees."
	)
	add_child(spirit)

	# Mushroom Item (Screen 2)
	var mushroom := _create_item(
		"glowing_mushroom", "Glowing Mushroom",
		Vector2(600, 152), Vector2(600, 150),
		"A faintly luminous mushroom. Could be useful."
	)
	add_child(mushroom)

	# Cairn Door (Screen 3)
	var door := _create_hotspot(
		"cairn_door", "Cairn Door", "interact",
		Vector2(835, 130), Vector2(36, 42),
		Vector2(810, 150),
		"A heavy stone door, sealed shut. Strange symbols glow faintly."
	)
	add_child(door)


func _spawn_brigid() -> void:
	_brigid = _brigid_scene.instantiate()
	_brigid.global_position = SPAWN_POS
	add_child(_brigid)


func _setup_camera_limits() -> void:
	if not _brigid:
		return
	var cam: Camera2D = _brigid.get_node_or_null("Camera2D")
	if cam:
		cam.limit_left = 0
		cam.limit_right = int(LEVEL_WIDTH)
		cam.limit_top = 0
		cam.limit_bottom = int(LEVEL_HEIGHT)


# ── Factory Helpers ────────────────────────────────────────────────────────

func _create_hotspot(
	id: String, name: String, cursor: String,
	pos: Vector2, size: Vector2,
	walk_pos: Vector2, examine: String
) -> Hotspot:
	var hotspot := Hotspot.new()
	hotspot.hotspot_id = id
	hotspot.display_name = name
	hotspot.cursor_type = cursor
	hotspot.position = pos
	hotspot.walk_to_position = walk_pos
	hotspot.examine_text = examine

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	hotspot.add_child(shape)

	hotspot.input_pickable = true
	return hotspot


func _create_npc(
	id: String, name: String, dialogue: String,
	pos: Vector2, walk_pos: Vector2, examine: String
) -> NPC:
	var npc := NPC.new()
	npc.npc_id = id
	npc.display_name = name
	npc.dialogue_id = dialogue
	npc.position = pos
	npc.walk_to_position = walk_pos
	npc.examine_text = examine

	# Visual — ethereal Forest Spirit composed of layered glows
	var visual := Node2D.new()
	visual.name = "Visual"

	# Outer glow (largest, most transparent)
	_add_entity_rect(visual, -12, -36, 24, 36, Color(Palette.SUANTRAI_LAVENDER.r, Palette.SUANTRAI_LAVENDER.g, Palette.SUANTRAI_LAVENDER.b, 0.08))
	# Mid glow
	_add_entity_rect(visual, -9, -32, 18, 30, Color(Palette.SUANTRAI_LAVENDER.r, Palette.SUANTRAI_LAVENDER.g, Palette.SUANTRAI_LAVENDER.b, 0.12))
	# Inner glow
	_add_entity_rect(visual, -6, -30, 12, 26, Color(Palette.SUANTRAI_PRIMARY.r, Palette.SUANTRAI_PRIMARY.g, Palette.SUANTRAI_PRIMARY.b, 0.18))

	# Body core
	_add_entity_rect(visual, -4, -28, 8, 22, Color(Palette.MOONLIGHT.r, Palette.MOONLIGHT.g, Palette.MOONLIGHT.b, 0.6))
	# Highlight center
	_add_entity_rect(visual, -2, -26, 4, 16, Color(1, 1, 1, 0.4))

	# Head
	_add_entity_rect(visual, -3, -32, 6, 6, Color(Palette.MOONLIGHT.r, Palette.MOONLIGHT.g, Palette.MOONLIGHT.b, 0.7))
	# Glowing purple eyes
	_add_entity_rect(visual, -2, -30, 2, 2, Color(Palette.SUANTRAI_PRIMARY.r, Palette.SUANTRAI_PRIMARY.g, Palette.SUANTRAI_PRIMARY.b, 0.9))
	_add_entity_rect(visual, 1, -30, 2, 2, Color(Palette.SUANTRAI_PRIMARY.r, Palette.SUANTRAI_PRIMARY.g, Palette.SUANTRAI_PRIMARY.b, 0.9))

	# Trailing wisps on sides
	_add_entity_rect(visual, -8, -18, 3, 10, Color(Palette.SUANTRAI_LAVENDER.r, Palette.SUANTRAI_LAVENDER.g, Palette.SUANTRAI_LAVENDER.b, 0.15))
	_add_entity_rect(visual, 6, -20, 3, 12, Color(Palette.SUANTRAI_LAVENDER.r, Palette.SUANTRAI_LAVENDER.g, Palette.SUANTRAI_LAVENDER.b, 0.12))

	# Fading base (no solid feet — ghostly trail)
	_add_entity_rect(visual, -5, -8, 10, 8, Color(Palette.SUANTRAI_LAVENDER.r, Palette.SUANTRAI_LAVENDER.g, Palette.SUANTRAI_LAVENDER.b, 0.06))

	# Small sparkle dots
	_add_entity_rect(visual, -7, -26, 2, 2, Color(Palette.GEANTRAI_BRIGHT_GOLD.r, Palette.GEANTRAI_BRIGHT_GOLD.g, Palette.GEANTRAI_BRIGHT_GOLD.b, 0.7))
	_add_entity_rect(visual, 6, -22, 1, 1, Color(1, 1, 1, 0.8))
	_add_entity_rect(visual, -4, -14, 1, 1, Color(Palette.GEANTRAI_BRIGHT_GOLD.r, Palette.GEANTRAI_BRIGHT_GOLD.g, Palette.GEANTRAI_BRIGHT_GOLD.b, 0.5))
	_add_entity_rect(visual, 4, -30, 1, 1, Color(1, 1, 1, 0.6))

	npc.add_child(visual)

	# InteractArea (required by npc.gd)
	var area := Area2D.new()
	area.name = "InteractArea"
	area.input_pickable = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 36)
	shape.shape = rect
	shape.position = Vector2(0, -16)
	area.add_child(shape)
	npc.add_child(area)

	# Body collision
	var col := CollisionShape2D.new()
	var col_rect := RectangleShape2D.new()
	col_rect.size = Vector2(12, 28)
	col.shape = col_rect
	col.position = Vector2(0, -14)
	npc.add_child(col)

	return npc


func _create_item(
	id: String, name: String,
	pos: Vector2, walk_pos: Vector2, examine: String
) -> Item:
	var item := Item.new()
	item.item_id = id
	item.display_name = name
	item.position = pos
	item.walk_to_position = walk_pos
	item.examine_text = examine

	# Visual — glowing mushroom composed of layered parts
	var visual := Node2D.new()
	visual.name = "Visual"

	# Glow halo (signals interactivity)
	_add_entity_rect(visual, -8, -12, 16, 14, Color(Palette.FOREST_LICHEN.r, Palette.FOREST_LICHEN.g, Palette.FOREST_LICHEN.b, 0.2))
	# Outer glow ring
	_add_entity_rect(visual, -6, -10, 12, 10, Color(Palette.FOREST_LICHEN.r, Palette.FOREST_LICHEN.g, Palette.FOREST_LICHEN.b, 0.12))

	# Stem
	_add_entity_rect(visual, -1, -6, 3, 6, Palette.EARTH_SAND)
	# Stem highlight
	_add_entity_rect(visual, 0, -5, 1, 4, Color(1, 1, 1, 0.3))

	# Cap (main mushroom top)
	_add_entity_rect(visual, -4, -10, 9, 5, Palette.FOREST_MOSS)
	# Cap rounded top
	_add_entity_rect(visual, -3, -11, 7, 2, Palette.FOREST_MOSS)
	# Cap highlight
	_add_entity_rect(visual, -2, -10, 4, 2, Palette.FOREST_FERN)

	# Lichen dots on cap
	_add_entity_rect(visual, -3, -9, 1, 1, Palette.FOREST_LICHEN)
	_add_entity_rect(visual, 2, -10, 1, 1, Palette.FOREST_LICHEN)

	# Gold gleam dot on top
	_add_entity_rect(visual, 0, -11, 1, 1, Color(Palette.GEANTRAI_BRIGHT_GOLD.r, Palette.GEANTRAI_BRIGHT_GOLD.g, Palette.GEANTRAI_BRIGHT_GOLD.b, 0.8))

	item.add_child(visual)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 14)
	shape.shape = rect
	shape.position = Vector2(0, -6)
	item.add_child(shape)

	item.input_pickable = true
	return item


# ── Drawing Helpers ────────────────────────────────────────────────────────

func _add_rect(x: float, y: float, w: float, h: float, color: Color) -> void:
	var rect := ColorRect.new()
	rect.position = Vector2(x, y)
	rect.size = Vector2(w, h)
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)


func _add_entity_rect(parent: Node, x: float, y: float, w: float, h: float, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = Vector2(x, y)
	rect.size = Vector2(w, h)
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
	return rect
