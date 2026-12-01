extends Node2D
## SOLSTICE — Partie 1 (Les Profondeurs) + début Partie 2 (L'Abîme Lumineux)
## Jalon 4 : upgrade visuel HD-2D (brume, vignette, poussière, tuiles détaillées) + Partie 2

const TILE := 32
const ATLAS := {
	".": Vector2i(0, 0), ",": Vector2i(1, 0),
	"#": Vector2i(2, 0),
	"m": Vector2i(4, 0), "c": Vector2i(5, 0), "F": Vector2i(6, 0),
	"d": Vector2i(7, 0), ";": Vector2i(3, 1),
	"D": Vector2i(0, 1), "w": Vector2i(1, 1), "p": Vector2i(2, 1),
}
const ATLAS2 := {
	".": Vector2i(0, 0), ",": Vector2i(1, 0),
	"#": Vector2i(2, 0),
	"k": Vector2i(4, 0), "j": Vector2i(5, 0), "r": Vector2i(6, 0), "c": Vector2i(7, 0),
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
	"gardien": preload("res://assets/gardien.png"),
	"plongeon": preload("res://assets/plongeon.png"),
	"malded": preload("res://assets/malded.png"),
	"thalassa": preload("res://assets/thalassa.png"),
	"anguile": preload("res://assets/anguile.png"),
	"rodeur": preload("res://assets/rodeur.png"),
}
const FOG_TEX := preload("res://assets/fog.png")
const VIGNETTE_TEX := preload("res://assets/vignette.png")
const CAUSTICS_TEX := preload("res://assets/caustics.png")
const DUST_TEX := preload("res://assets/dust.png")

var tilemap: TileMapLayer
var player: Node2D
var cm: CanvasModulate
var lights: Array = []
var occluders := {}
var amb_parts: Array = []
var caustics: Sprite2D = null
var fog_layer: CanvasLayer = null
var broken := {}
var pix := false

# état de partie
var part := 1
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
var fins := 0

var ents: Array = []
var battle: CanvasLayer

# dialogues
var dialog_layer: CanvasLayer
var dialog_name: Label
var dialog_text: Label
var dialog_open := false
signal dialog_advanced

# HUD & overlays
var toast_label: Label
var crew_label: Label
var toast_t := 0.0
var fin_layer: CanvasLayer
var rewards_layer: CanvasLayer
var fog_rects: Array = []
var fog_base: Array = []
var world_t := 0.0

func _ready() -> void:
	_build_tilemap()
	_build_atmosphere()
	_build_overlays()
	_build_dialog_ui()
	_build_hud()
	_spawn_player()
	_ambient_lights()
	_spawn_entities_p1()
	battle = preload("res://scripts/battle.gd").new()
	battle.main = self
	add_child(battle)
	_intro()

func _process(delta: float) -> void:
	world_t += delta
	for i in fog_rects.size():
		var f: TextureRect = fog_rects[i]
		var b: Vector2 = fog_base[i]
		f.position = b + Vector2(sin(world_t * 0.10 + i * 2.1) * 46.0, cos(world_t * 0.07 + i * 1.3) * 28.0)
	if toast_label.visible:
		toast_t -= delta
		if toast_t <= 0.0:
			toast_label.visible = false
	for li in lights:
		if is_instance_valid(li["node"]):
			li["node"].energy = li["base"] * (0.86 + 0.14 * sin(world_t * 1.7 + li["phase"]))
	if caustics != null and caustics.visible:
		caustics.region_rect = Rect2(caustics.region_rect.position + Vector2(12.0, 4.0) * delta, Vector2(960, 544))
	if not ui_busy and not dialog_open:
		_wander_foes(delta)

# ---------------------------------------------------------------- construction
func cur_map() -> Array:
	return MapData2.MAP if part == 2 else MapData.MAP

func _build_tilemap() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/tileset.png" if part == 1 else "res://assets/tileset2.png")
	src.texture_region_size = Vector2i(TILE, TILE)
	var atlas: Dictionary = ATLAS if part == 1 else ATLAS2
	for coords: Vector2i in atlas.values():
		src.create_tile(coords)
	ts.add_source(src, 0)
	tilemap = TileMapLayer.new()
	tilemap.tile_set = ts
	var map: Array = cur_map()
	for y in MapData.MH:
		for x in MapData.MW:
			var ch: String = map[y][x]
			if not atlas.has(ch):
				continue
			var coords: Vector2i = atlas[ch]
			if ch == "#" and (x + y) % 2 == 1:
				coords = Vector2i(3, 0)
			tilemap.set_cell(Vector2i(x, y), 0, coords)
	add_child(tilemap)
	_add_occluders()

func _build_atmosphere() -> void:
	cm = CanvasModulate.new()
	cm.color = Color(0.22, 0.2, 0.34) if part == 1 else Color(0.10, 0.16, 0.30)
	add_child(cm)
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = true
	env.glow_intensity = 1.0
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _build_overlays() -> void:
	fog_layer = CanvasLayer.new()
	fog_layer.layer = 5
	add_child(fog_layer)
	var fog_mat := CanvasItemMaterial.new()
	fog_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for i in 3:
		var f := TextureRect.new()
		f.texture = FOG_TEX
		f.custom_minimum_size = Vector2(520, 520)
		f.size = Vector2(520, 520)
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.stretch_mode = TextureRect.STRETCH_SCALE
		f.material = fog_mat
		f.modulate = Color(0.45, 0.62, 0.95, 0.10)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		f.position = Vector2(60 + i * 300, 40 + (i % 2) * 260)
		fog_layer.add_child(f)
		fog_rects.append(f)
		fog_base.append(f.position)
	caustics = Sprite2D.new()
	caustics.texture = CAUSTICS_TEX
	caustics.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	caustics.region_enabled = true
	caustics.region_rect = Rect2(0, 0, 960, 544)
	caustics.centered = false
	caustics.material = fog_mat
	caustics.modulate = Color(0.4, 0.8, 1.0, 0.08)
	caustics.visible = false
	fog_layer.add_child(caustics)
	var vig_layer := CanvasLayer.new()
	vig_layer.layer = 6
	add_child(vig_layer)
	var v := TextureRect.new()
	v.texture = VIGNETTE_TEX
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v.stretch_mode = TextureRect.STRETCH_SCALE
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vig_layer.add_child(v)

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
	player.set_part(part)
	add_child(player)

func _ambient_lights() -> void:
	var map: Array = cur_map()
	for y in MapData.MH:
		for x in MapData.MW:
			var ch: String = map[y][x]
			if part == 1 and ch == "m":
				_add_amb_light(x, y, Color(0.44, 0.89, 0.66), 0.75, 0.4)
			elif part == 1 and ch == "c":
				_add_amb_light(x, y, Color(1.0, 0.65, 0.3), 0.5, 0.35)
			elif part == 1 and ch == "F":
				_add_amb_light(x, y, Color(1.0, 0.8, 0.45), 0.45, 0.4)
			elif part == 2 and ch == "j":
				_add_amb_light(x, y, Color(0.55, 0.78, 1.0), 0.85, 0.45)
			elif part == 2 and ch == "k":
				_add_amb_light(x, y, Color(0.4, 0.9, 0.65), 0.5, 0.4)
			elif part == 2 and ch == "c":
				_add_amb_light(x, y, Color(1.0, 0.6, 0.75), 0.4, 0.35)
	_add_amb_particles()

func _add_amb_light(x: int, y: int, col: Color, energy: float, scale_f: float) -> void:
	var l := PointLight2D.new()
	l.texture = LIGHT_TEX
	l.color = col
	l.energy = energy
	l.texture_scale = scale_f
	l.position = Vector2(x * TILE + 16, y * TILE + 16)
	add_child(l)
	lights.append({"node": l, "base": energy, "phase": randf() * TAU})

func _add_occluders() -> void:
	for k in occluders:
		if is_instance_valid(occluders[k]):
			occluders[k].queue_free()
	occluders.clear()
	var map: Array = cur_map()
	var h := TILE / 2.0
	for y in MapData.MH:
		for x in MapData.MW:
			var ch: String = map[y][x]
			var solid: bool = (part == 1 and (ch == "#" or ch == "c" or ch == "F" or ch == "w" or ch == "D")) \
				or (part == 2 and (ch == "#" or ch == "r" or ch == "c"))
			if not solid:
				continue
			var occ := LightOccluder2D.new()
			var poly := OccluderPolygon2D.new()
			poly.polygon = PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
			occ.occluder = poly
			occ.position = Vector2(x * TILE + 16, y * TILE + 16)
			add_child(occ)
			occluders[Vector2i(x, y)] = occ

func _add_amb_particles() -> void:
	for p in amb_parts:
		if is_instance_valid(p):
			p.queue_free()
	amb_parts.clear()
	var parts := CPUParticles2D.new()
	parts.texture = DUST_TEX
	parts.amount = 26 if part == 1 else 30
	parts.lifetime = 6.0 if part == 1 else 4.0
	parts.preprocess = 3.0
	parts.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	parts.emission_rect_extents = Vector2(480, 272)
	parts.position = Vector2(480, 272)
	parts.gravity = Vector2(0, -3) if part == 1 else Vector2(0, -22)
	parts.initial_velocity_min = 2.0
	parts.initial_velocity_max = 8.0
	parts.scale_amount_min = 0.4
	parts.scale_amount_max = 1.0
	parts.color = Color(0.6, 0.95, 1.0, 0.5) if part == 1 else Color(0.75, 0.9, 1.0, 0.55)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	parts.material = mat
	add_child(parts)
	amb_parts.append(parts)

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

func _add_ent(kind: String, id: String, tex: String, cx: int, cy: int,
		dlg: String = "", ename: String = "", loot: String = "") -> Dictionary:
	var e := {"kind": kind, "id": id, "dlg": dlg, "name": ename, "loot": loot,
		"key": tex, "node": _sprite(tex, cx, cy)}
	ents.append(e)
	return e

func _spawn_entities_p1() -> void:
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
	if not flags.has("boss"):
		_add_ent("boss", "gardien", "gardien", 23, 8, "", "LE GARDIEN ÉTEINT")
	_add_ent("sub", "plongeon", "plongeon", 23, 11, "", "Le Plongeon")
	if not flags.has("malded"):
		var mb := _add_ent("miniboss", "malded", "malded", 18, 11, "", "MALDUC, le Canard des Profondeurs")
		mb["home"] = mb["node"].position
		mb["wander_t"] = randf_range(0.0, 1.5)
		mb["dir"] = Vector2.ZERO
	var foes := [["rongelot", 8, 4], ["rongelot", 13, 5], ["spore", 16, 12], ["spore", 14, 9],
		["mygale", 13, 11], ["mygale", 17, 12], ["rongelot", 25, 4]]
	_spawn_foes(foes, "foe")

func _spawn_entities_p2() -> void:
	_add_ent("sub", "plongeon", "plongeon", 4, 8, "", "Le Plongeon")
	_add_ent("npc", "thalassa", "thalassa", 24, 8)
	_add_ent("sign", "carte", "sign", 10, 4, "carte_ciel", "Carte du Ciel")
	_add_ent("autel", "autel2", "autel", 6, 11, "", "Autel de Flamme")
	_add_ent("chest", "cp2", "chest", 26, 13, "", "Coffre", "pain2")
	_spawn_foes([["anguile", 11, 6], ["anguile", 19, 12], ["rodeur", 15, 9], ["rodeur", 9, 10]], "p2foe")

func _spawn_foes(list: Array, prefix: String) -> void:
	for i in list.size():
		if not flags.has("%s%d" % [prefix, i]):
			var f: Array = list[i]
			var e := _add_ent("foe", "%s%d" % [prefix, i], f[0], f[1], f[2], "", GameData.FOES[f[0]]["name"])
			e["flag"] = "%s%d" % [prefix, i]
			e["home"] = e["node"].position
			e["wander_t"] = randf_range(0.0, 1.5)
			e["dir"] = Vector2.ZERO

func _intro() -> void:
	await say([
		"… Il fait froid. Les lanternes du Creux s'éteignent, une à une.",
		"Toi, Luce, tu refuses de dormir. Devant toi : le village, puis les Docks, puis — on le dit — la surface.",
		"Première étape : parle à l'Ancien Fenn. Il sait toujours où commencent les histoires."],
		"Le Creux")

func _intro2() -> void:
	await say(GameData.DIALOGS["part2_intro"], "L'Abîme Lumineux")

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
			"boss":
				await _boss(e)
			"sub":
				await _sub(e)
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
		"thalassa":
			if crew.has("thalassa"):
				await say(GameData.DIALOGS["thalassa_again"], "Thalassa")
			elif not flags.has("thalassa"):
				flags["thalassa"] = true
				crew.append("thalassa")
				player.add_follower("thalassa")
				_sync_crew()
				await say(GameData.DIALOGS["thalassa_wake"], "Marée-Basse")

func _boss(e: Dictionary) -> void:
	if crew.size() < 2:
		await say(["Le Gardien Éteint ne bouge pas. Sa lanterne de poitrine est morte.",
			"(Il manque quelque chose à votre équipage : l'Ancien parlait d'un contremaître ET d'une lumière vive.)"],
			"Le Gardien Éteint")
		return
	await say(["Le Gardien Éteint se tourne vers vous. La pierre craque. Ça commence."], "Le Gardien Éteint")
	battle.start_battle(["gardien"])

func _sub(_e: Dictionary) -> void:
	if part == 1:
		if not flags.has("boss"):
			await say(["Le Plongeon attend. Sa lanterne est morte — et entre lui et vous, le Gardien Éteint surveille le quai."], "Le Plongeon")
		else:
			await say(["Le Plongeon est prêt. Sa lanterne attend ton Souffle de Braise."], "Le Plongeon")
	else:
		await say(GameData.DIALOGS["plongeon2"], "Le Plongeon")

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
	if part != 1:
		return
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
	if fins >= 1:
		names += "   ·   Fins : %d/5   ·   Skin « Braise » débloqué" % fins
	crew_label.text = "Équipage : " + names

func toast(t: String) -> void:
	toast_label.text = t
	toast_label.visible = true
	toast_t = 3.0

# ---------------------------------------------------------------- rencontres
func _wander_foes(delta: float) -> void:
	for e in ents:
		if not (e["kind"] == "foe" or e["kind"] == "miniboss") or not is_instance_valid(e["node"]):
			continue
		e["wander_t"] -= delta
		if e["wander_t"] <= 0.0:
			e["wander_t"] = randf_range(0.8, 2.0)
			if randf() < 0.4:
				e["dir"] = Vector2.ZERO
			else:
				e["dir"] = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)].pick_random()
		if e["dir"] != Vector2.ZERO:
			var speed := 30.0 if e["kind"] == "miniboss" else 40.0
			var target: Vector2 = e["node"].position + e["dir"] * speed * delta
			var next_cell := cell_of(target)
			if not is_blocked(next_cell) and e["home"].distance_to(target) < 96.0:
				e["node"].position = target
		if e["node"].position.distance_to(player.position) < 26.0:
			if e["kind"] == "miniboss":
				_start_malded(e)
			else:
				_start_foe_battle(e)
			return

func _start_foe_battle(e: Dictionary) -> void:
	flags[e["flag"]] = true
	e["node"].queue_free()
	battle.start_battle([e["key"]])

func _start_malded(e: Dictionary) -> void:
	flags["malded"] = true
	e["node"].queue_free()
	await say(GameData.DIALOGS["malded"], "MALDUC")
	battle.start_battle(["malded"])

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
		if battle.foes.any(func(f): return f["boss"]):
			flags["boss"] = true
			await end_of_part1()
		elif battle.foes.any(func(f): return f["key"] == "malded"):
			toast("MALDUC s'envole dans le noir… en gloussant. La mare est libre.")
	elif result == "lose":
		toast("L'équipage s'évanouit… et se réveille à l'autel de flamme.")
		hero_hp = maxi(1, roundi(hero_max_hp * 0.5))
		player.position = Vector2(4 * TILE + 16, 10 * TILE + 16) if part == 1 else Vector2(6 * TILE + 16, 11 * TILE + 16)

# ---------------------------------------------------------------- fin de partie 1 → partie 2
func end_of_part1() -> void:
	await say([
		"… Le Gardien tombe à genoux. Dans sa poitrine éteinte, une voix — minuscule, fatiguée — murmure :",
		"« Elle dort encore… la Princesse de l'eau. »",
		"Brak : « … J'ai pas tout suivi, mais j'aime pas cette phrase. »",
		"Derrière le quai, sous les fresques : LE PLONGEON. Le bateau-lanterne des gravures. À l'identique."],
		"Les Profondeurs")
	fins = 1
	_sync_crew()
	_open_fin()

func _open_fin() -> void:
	if fin_layer != null:
		fin_layer.visible = true
		return
	fin_layer = CanvasLayer.new()
	fin_layer.layer = 30
	add_child(fin_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.08, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	fin_layer.add_child(bg)
	var v := VBoxContainer.new()
	v.position = Vector2(140, 120)
	v.custom_minimum_size = Vector2(680, 0)
	v.add_theme_constant_override("separation", 14)
	fin_layer.add_child(v)
	var t := Label.new()
	t.text = "FIN DE LA PARTIE 1 — LES PROFONDEURS"
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", Color(1.0, 0.84, 0.4))
	v.add_child(t)
	var body := Label.new()
	body.text = "Luce rallume la lanterne du Plongeon de son Souffle de Braise.\n\nLe submersible s'enfonce dans les eaux noires du puits central —\net la Partie 2 s'ouvre sous l'eau, dans la même respiration.\n\nRecompense débloquée : Skin n°1 de Luce — « Braise »\n\n(Fins accomplies : 1/5 — récompense palier 1 fin : Skin « Braise »)"
	body.add_theme_font_size_override("font_size", 15)
	body.add_theme_color_override("font_color", Color(0.92, 0.95, 1.0))
	v.add_child(body)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var b1 := Button.new()
	b1.text = "Récompenses (R)"
	b1.custom_minimum_size = Vector2(200, 44)
	b1.pressed.connect(_toggle_rewards)
	h.add_child(b1)
	var b2 := Button.new()
	b2.text = "Poursuivre la descente (Partie 2)"
	b2.custom_minimum_size = Vector2(280, 44)
	b2.pressed.connect(_close_fin)
	h.add_child(b2)

func _close_fin() -> void:
	if fin_layer != null:
		fin_layer.visible = false
	ui_busy = false
	if part == 1 and flags.has("boss"):
		_switch_to_part2()
	else:
		toast("Explore le Creux en attendant la suite !")

func _switch_to_part2() -> void:
	part = 2
	for li in lights:
		if is_instance_valid(li["node"]):
			li["node"].queue_free()
	lights.clear()
	for e in ents:
		if is_instance_valid(e["node"]):
			e["node"].queue_free()
	ents.clear()
	broken.clear()
	tilemap.queue_free()
	cm.color = Color(0.10, 0.16, 0.30)
	for f in fog_rects:
		f.modulate = Color(0.4, 0.75, 0.9, 0.12)
	_build_tilemap()
	_ambient_lights()
	_spawn_entities_p2()
	if caustics != null:
		caustics.visible = true
	player.position = Vector2(4 * TILE + 16, 10 * TILE + 16)
	player.trail.clear()
	player.set_part(2)
	await _intro2()

func _toggle_rewards() -> void:
	if rewards_layer == null:
		_build_rewards()
	rewards_layer.visible = not rewards_layer.visible

func _build_rewards() -> void:
	rewards_layer = CanvasLayer.new()
	rewards_layer.layer = 35
	rewards_layer.visible = false
	add_child(rewards_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.09, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	rewards_layer.add_child(bg)
	var v := VBoxContainer.new()
	v.position = Vector2(120, 40)
	v.custom_minimum_size = Vector2(720, 0)
	v.add_theme_constant_override("separation", 8)
	rewards_layer.add_child(v)
	var t := Label.new()
	t.text = "RECOMPENSES — Skins & Paliers"
	t.add_theme_font_size_override("font_size", 22)
	t.add_theme_color_override("font_color", Color(1.0, 0.84, 0.4))
	v.add_child(t)
	var skins := ["Braise", "Lanterne d'Or", "Marée", "Fanal", "Nuée",
		"Cendré", "Irradié", "Éclipse", "Allumeur", "Solstice"]
	for i in skins.size():
		var l := Label.new()
		if i == 0 and fins >= 1:
			l.text = "Skin %d — %s  [DEBLOQUE]" % [i + 1, skins[i]]
			l.add_theme_color_override("font_color", Color(0.55, 0.95, 0.65))
		else:
			l.text = "Skin %d — %s  [verrouillé]" % [i + 1, skins[i]]
			l.add_theme_color_override("font_color", Color(0.45, 0.5, 0.65))
		l.add_theme_font_size_override("font_size", 14)
		v.add_child(l)
	var tiers := Label.new()
	tiers.text = ("\nPaliers d'achèvement (1 fin par partie terminée) :\n"
		+ "1 fin : Skin « Braise » + Luce niveau départ boosté\n"
		+ "3 fins : Perso exclusif jouable — Crache-Spore royal\n"
		+ "5 fins : Perso exclusif jouable — Mygale de Cristal Mère\n"
		+ "10 fins : Perso exclusif jouable — LE GARDIEN ÉTEINT\n"
		+ "15 fins : Skins dorés pour tout l'équipage\n"
		+ "20 fins : L'ÉQUIPAGE COMPLET DES OMBRES (fin secrète C)")
	tiers.add_theme_font_size_override("font_size", 14)
	tiers.add_theme_color_override("font_color", Color(0.78, 0.84, 0.98))
	v.add_child(tiers)
	var b := Button.new()
	b.text = "Fermer (R)"
	b.custom_minimum_size = Vector2(160, 40)
	b.pressed.connect(_toggle_rewards)
	v.add_child(b)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			_toggle_rewards()
		elif event.keycode == KEY_ESCAPE:
			if fin_layer != null:
				fin_layer.visible = false
			if rewards_layer != null:
				rewards_layer.visible = false

# ---------------------------------------------------------------- collisions
func is_blocked(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= MapData.MW or cell.y >= MapData.MH:
		return true
	var ch: String = cur_map()[cell.y][cell.x]
	if part == 1:
		if ch == "#":
			return true
		if ch == "w":
			return not broken.has(cell)
		if ch == "D":
			return not pix
		return ch == "c" or ch == "F"
	return ch == "#" or ch == "r" or ch == "c"

func cell_of(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / float(TILE)), floori(pos.y / float(TILE)))

func break_wall(cell: Vector2i) -> void:
	broken[cell] = true
	tilemap.set_cell(cell, 0, ATLAS["."])
	if occluders.has(cell) and is_instance_valid(occluders[cell]):
		occluders[cell].queue_free()
	occluders.erase(cell)

func set_pix(on: bool) -> void:
	pix = on
	if on and is_instance_valid(player):
		player.on_pix()
	if on:
		var map: Array = cur_map()
		for cell: Vector2i in occluders.keys():
			if map[cell.y][cell.x] == "D" and is_instance_valid(occluders[cell]):
				occluders[cell].queue_free()
				occluders.erase(cell)
