extends Node2D
## SOLSTICE — Jalon 2 : monde (entités, dialogues, recrutement) + combat tour par tour

const TILE := 32
const ATLAS := {
	".": Vector2i(0, 0), ",": Vector2i(1, 0),
	"#": Vector2i(2, 0),
	"m": Vector2i(4, 0), "c": Vector2i(5, 0), "F": Vector2i(6, 0),
	"d": Vector2i(7, 0), ";": Vector2i(3, 1),
	"D": Vector2i(0, 1), "w": Vector2i(1, 1), "p": Vector2i(2, 1),
}
const LIGHT_TEX := preload("res://assets/light_radial.png")
const TEX := {
	"fenn": preload("res://assets/fenn.png"),
	"brak": preload("res://assets/brak.png"),
	"pix": preload("res://assets/pix.png"),
	"rongelot": preload("res://assets/rongelot.png"),
	"spore": preload("res://assets/spore.png"),
	"mygale": preload("res://assets/mygale.png"),
	"chest": preload("res://assets/chest.png"),
	"autel": preload("res://assets/autel.png"),
	"sign": preload("res://assets/sign.png"),
}

var tilemap: TileMapLayer
var player: Node2D
var broken := {}
var pix := false

# état de partie
var crew: Array = []
var inv_pain := 2
var flags := {}
var opened := {}
var hero_hp := 60
var hero_max_hp := 60
var hero_atk := 12
var hero_xp := 0
var hero_level := 1
var ui_busy := false

var ents: Array = []
var battle: CanvasLayer

# dialogues
var dialog_layer: CanvasLayer
var dialog_name: Label
var dialog_text: Label
var dialog_open := false
signal dialog_advanced

var toast_label: Label
var crew_label: Label
var toast_t := 0.0

func _ready() -> void:
	_build_tilemap()
	_build_atmosphere()
	_build_dialog_ui()
	_build_hud()
	_spawn_player()
	_mushroom_lights()
	_spawn_entities()
	battle = preload("res://scripts/battle.gd").new()
	battle.main = self
	add_child(battle)
	_intro()

func _process(delta: float) -> void:
	if toast_label.visible:
		toast_t -= delta
		if toast_t <= 0.0:
			toast_label.visible = false
	if not ui_busy and not dialog_open:
		_wander_foes(delta)

# ---------------------------------------------------------------- construction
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

func _build_dialog_ui() -> void:
	dialog_layer = CanvasLayer.new()
	dialog_layer.layer = 20
	dialog_layer.visible = false
	add_child(dialog_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 424)
	panel.size = Vector2(920, 104)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.12, 0.95)
	sb.border_color = Color(1.0, 0.84, 0.4)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	dialog_layer.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	dialog_name = Label.new()
	dialog_name.add_theme_font_size_override("font_size", 15)
	dialog_name.add_theme_color_override("font_color", Color(1.0, 0.84, 0.4))
	v.add_child(dialog_name)
	dialog_text = Label.new()
	dialog_text.add_theme_font_size_override("font_size", 14)
	dialog_text.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0))
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.custom_minimum_size = Vector2(890, 48)
	v.add_child(dialog_text)

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 15
	add_child(hud)
	crew_label = Label.new()
	crew_label.position = Vector2(14, 8)
	crew_label.add_theme_font_size_override("font_size", 14)
	crew_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.4))
	crew_label.text = "Équipage : Luce"
	hud.add_child(crew_label)
	toast_label = Label.new()
	toast_label.position = Vector2(14, 34)
	toast_label.add_theme_font_size_override("font_size", 14)
	toast_label.add_theme_color_override("font_color", Color(0.78, 0.84, 0.98))
	toast_label.visible = false
	hud.add_child(toast_label)

func _spawn_player() -> void:
	player = preload("res://scripts/player.gd").new()
	player.main = self
	player.position = Vector2(6 * TILE + 16, 10 * TILE + 16)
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

func _sprite(kind: String, x: int, y: int) -> Node2D:
	if kind == "":
		var n := Node2D.new()
		n.position = Vector2(x * TILE + 16, y * TILE + 16)
		add_child(n)
		return n
	var s := Sprite2D.new()
	s.texture = TEX[kind]
	s.position = Vector2(x * TILE + 16, y * TILE + 16)
	add_child(s)
	return s

func _spawn_entities() -> void:
	ents = []
	_add_ent("npc", "fenn", "fenn", 6, 9)
	_add_ent("npc", "brak", "brak", 7, 6)
	_add_ent("npc", "pix", "pix", 15, 11)
	_add_ent("sign", "s1", "sign", 5, 11, "sign1", "Panneau")
	_add_ent("sign", "s2", "sign", 23, 3, "sign2", "Panneau")
	_add_ent("mural", "m1", "", 20, 3, "mural1", "Fresque I — Les Deux Étoiles")
	_add_ent("mural", "m2", "", 23, 3, "mural2", "Fresque II — Le Bateau-Lanterne")
	_add_ent("mural", "m3", "", 26, 3, "mural3", "Fresque III — La Princesse de l'Eau")
	_add_ent("autel", "autel", "autel", 4, 10, "", "Autel de Flamme")
	_add_ent("chest", "hammer", "chest", 15, 3, "", "Coffre scellé", "hammer")
	_add_ent("chest", "c1", "chest", 9, 4, "", "Coffre", "pain")
	_add_ent("chest", "c2", "chest", 26, 11, "", "Coffre", "pain2")
	var foes := [["rongelot", 8, 4], ["rongelot", 13, 5], ["spore", 16, 12], ["spore", 14, 9],
		["mygale", 13, 11], ["mygale", 17, 12], ["rongelot", 25, 4]]
	for i in foes.size():
		if not flags.has("foe%d" % i):
			var f: Array = foes[i]
			var e := _add_ent("foe", "foe%d" % i, f[0], f[1], f[2], "", GameData.FOES[f[0]]["name"])
			e["idx"] = i
			e["home"] = e["node"].position
			e["wander_t"] = randf_range(0.0, 1.5)
			e["dir"] = Vector2.ZERO

func _add_ent(kind: String, id: String, tex: String, cx: int, cy: int,
		dlg: String = "", ename: String = "", loot: String = "") -> Dictionary:
	var e := {"kind": kind, "id": id, "dlg": dlg, "name": ename, "loot": loot,
		"key": tex, "node": _sprite(tex, cx, cy)}
	ents.append(e)
	return e

func _intro() -> void:
	await say([
		"… Il fait froid. Les lanternes du Creux s'éteignent, une à une.",
		"Toi, Luce, tu refuses de dormir. Devant toi : le village, puis les Docks, puis — on le dit — la surface.",
		"Première étape : parle à l'Ancien Fenn. Il sait toujours où commencent les histoires."],
		"Le Creux")

# ---------------------------------------------------------------- dialogues
func say(lines: Array, who: String = "") -> void:
	dialog_open = true
	ui_busy = true
	dialog_layer.visible = true
	var queue := lines.duplicate()
	while not queue.is_empty():
		dialog_name.text = who
		dialog_text.text = queue[0].replace("\n", " · ")
		await dialog_advanced
		queue.pop_front()
	dialog_open = false
	ui_busy = false
	dialog_layer.visible = false

func advance_dialog() -> void:
	if dialog_open:
		dialog_advanced.emit()

func on_e() -> void:
	if dialog_open:
		advance_dialog()
	elif not ui_busy:
		interact()

# ---------------------------------------------------------------- interactions
func nearest_ent() -> Dictionary:
	var best := {}
	var bd := 48.0
	for e in ents:
		if not is_instance_valid(e["node"]):
			continue
		var d: float = e["node"].position.distance_to(player.position)
		if d < bd:
			bd = d
			best = e
	return best

func interact() -> void:
	var e := nearest_ent()
	if not e.is_empty():
		match e["kind"]:
			"npc":
				await _npc(e)
			"sign", "mural":
				await say(GameData.DIALOGS[e["dlg"]], e["name"])
			"autel":
				toast("La flamme enregistre votre descente.")
			"chest":
				_open_chest(e)
	_check_cracked_wall()

func _npc(e: Dictionary) -> void:
	match e["id"]:
		"fenn":
			if not flags.has("fenn"):
				flags["fenn"] = true
				await say(GameData.DIALOGS["fenn_first"], "Ancien Fenn")
			else:
				await say(GameData.DIALOGS["fenn_again"], "Ancien Fenn")
		"brak":
			if crew.has("brak"):
				await say(["On va où on râle ? Les deux ? Les deux."], "Brak")
			elif opened.has("hammer"):
				crew.append("brak")
				player.add_follower("brak")
				_sync_crew()
				await say(GameData.DIALOGS["brak_join"], "Brak")
			else:
				await say(GameData.COMP["brak"]["lines"], "Brak")
		"pix":
			if crew.has("pix"):
				await say(["Pouf ! Là haut, il y a du ciel. C'est comme un plafond… triste ?"], "Pix")
			else:
				crew.append("pix")
				pix = true
				player.add_follower("pix")
				player.on_pix()
				_sync_crew()
				await say(GameData.DIALOGS["pix_join"], "Pix")

func _open_chest(e: Dictionary) -> void:
	opened[e["id"]] = true
	e["node"].queue_free()
	match e["loot"]:
		"hammer":
			opened["hammer"] = true
			await say(GameData.DIALOGS["hammer"], "Coffre scellé")
		"pain":
			inv_pain += 1
			await say(GameData.DIALOGS["pain"], "Coffre")
		"pain2":
			inv_pain += 2
			await say(GameData.DIALOGS["pain2"], "Coffre")

func _check_cracked_wall() -> void:
	var cell := cell_of(player.position)
	for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c: Vector2i = cell + off
		if c.x < 0 or c.y < 0 or c.x >= MapData.MW or c.y >= MapData.MH:
			continue
		if MapData.MAP[c.y][c.x] != "w" or broken.has(c):
			continue
		if not crew.has("brak"):
			toast("Un mur fissuré. Il faudrait un contremaître et un gros marteau.")
		else:
			break_wall(c)
			toast("ÉBOULEMENT ! Le mur cède.")
			say(["BOUGEZ-VOUS. … Voilà. Du travail bien fait, ça fait du bruit."], "Brak")
		return

func _sync_crew() -> void:
	var names := "Luce"
	for id in crew:
		names += ", " + GameData.COMP[id]["name"]
	crew_label.text = "Équipage : " + names

func toast(t: String) -> void:
	toast_label.text = t
	toast_label.visible = true
	toast_t = 3.0

# ---------------------------------------------------------------- rencontres
func _wander_foes(delta: float) -> void:
	for e in ents:
		if e["kind"] != "foe" or not is_instance_valid(e["node"]):
			continue
		e["wander_t"] -= delta
		if e["wander_t"] <= 0.0:
			e["wander_t"] = randf_range(0.8, 2.0)
			if randf() < 0.4:
				e["dir"] = Vector2.ZERO
			else:
				e["dir"] = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)].pick_random()
		if e["dir"] != Vector2.ZERO:
			var target: Vector2 = e["node"].position + e["dir"] * 40.0 * delta
			var next_cell := cell_of(target)
			if not is_blocked(next_cell) and e["home"].distance_to(target) < 96.0:
				e["node"].position = target
		if e["node"].position.distance_to(player.position) < 26.0:
			_start_foe_battle(e)
			return

func _start_foe_battle(e: Dictionary) -> void:
	flags["foe%d" % e["idx"]] = true
	e["node"].queue_free()
	battle.start_battle([e["key"]])

# ---------------------------------------------------------------- combat → monde
func hero_stats() -> Dictionary:
	return {"name": "Luce", "hp": hero_hp, "max_hp": hero_max_hp, "atk": hero_atk}

func battle_result(result: String, hero_u: Dictionary) -> void:
	hero_hp = maxi(1, int(hero_u["hp"]))
	if result == "win":
		var xp := 0
		for f in battle.foes:
			xp += f["xp"]
		hero_xp += xp
		toast("Victoire ! +%d XP" % xp)
		while hero_xp >= hero_level * 30:
			hero_xp -= hero_level * 30
			hero_level += 1
			hero_atk += 2
			hero_max_hp += 8
			hero_hp = hero_max_hp
			toast("Luce passe niveau %d ! (+2 ATK, +8 PV max)" % hero_level)
		hero_hp = clampi(hero_hp + roundi(hero_max_hp * 0.25),
			roundi(hero_max_hp * 0.4), hero_max_hp)
	elif result == "lose":
		toast("L'équipage s'évanouit… et se réveille à l'autel de flamme.")
		hero_hp = maxi(1, roundi(hero_max_hp * 0.5))
		player.position = Vector2(4 * TILE + 16, 10 * TILE + 16)

# ---------------------------------------------------------------- collisions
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

func cell_of(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / float(TILE)), floori(pos.y / float(TILE)))

func break_wall(cell: Vector2i) -> void:
	broken[cell] = true
	tilemap.set_cell(cell, 0, ATLAS["."])

func set_pix(on: bool) -> void:
	pix = on
	if on and is_instance_valid(player):
		player.on_pix()
