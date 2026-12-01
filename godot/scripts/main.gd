extends Node2D
## SOLSTICE — Jalon 1 : caverne, mouvement, lanterne (HD-2D)

const TILE := 32
const ATLAS := {
	".": Vector2i(0, 0), ",": Vector2i(1, 0),
	"#": Vector2i(2, 0),
	"m": Vector2i(4, 0), "c": Vector2i(5, 0), "F": Vector2i(6, 0),
	"d": Vector2i(7, 0), ";": Vector2i(3, 1),
	"D": Vector2i(0, 1), "w": Vector2i(1, 1), "p": Vector2i(2, 1),
}
const LIGHT_TEX := preload("res://assets/light_radial.png")

var tilemap: TileMapLayer
var player: Node2D
var broken := {}
var pix := false

func _ready() -> void:
	_build_tilemap()
	_build_atmosphere()
	_spawn_player()
	_mushroom_lights()

func _build_tilemap() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/tileset.png")
	src.texture_region_size = Vector2i(TILE, TILE)
	for coords: Vector2i in ATLAS.values():
		src.create_tile(coords)
	ts.add_source(src, 0)
	tilemap = TileMapLayer.new()
	tilemap.tile_set = ts
	for y in MapData.MH:
		for x in MapData.MW:
			var ch: String = MapData.MAP[y][x]
			if not ATLAS.has(ch):
				continue
			var coords: Vector2i = ATLAS[ch]
			if ch == "#":
				coords = Vector2i(2, 0) if (x + y) % 2 == 0 else Vector2i(3, 0)
			tilemap.set_cell(Vector2i(x, y), 0, coords)
	add_child(tilemap)

func _build_atmosphere() -> void:
	var cm := CanvasModulate.new()
	cm.color = Color(0.22, 0.2, 0.34)
	add_child(cm)
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _spawn_player() -> void:
	player = preload("res://scripts/player.gd").new()
	player.main = self
	player.position = Vector2(6 * TILE + 16, 9 * TILE + 16)
	add_child(player)

func _mushroom_lights() -> void:
	for y in MapData.MH:
		for x in MapData.MW:
			if MapData.MAP[y][x] == "m":
				var l := PointLight2D.new()
				l.texture = LIGHT_TEX
				l.color = Color(0.44, 0.89, 0.66)
				l.energy = 0.75
				l.texture_scale = 0.4
				l.position = Vector2(x * TILE + 16, y * TILE + 16)
				add_child(l)

func is_blocked(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= MapData.MW or cell.y >= MapData.MH:
		return true
	var ch: String = MapData.MAP[cell.y][cell.x]
	if ch == "#":
		return true
	if ch == "w":
		return not broken.has(cell)
	if ch == "D":
		return not pix
	return ch == "c" or ch == "F"

func break_wall(cell: Vector2i) -> void:
	broken[cell] = true
	tilemap.set_cell(cell, 0, ATLAS["."])

func set_pix(on: bool) -> void:
	pix = on
	if on and is_instance_valid(player):
		player.on_pix()
