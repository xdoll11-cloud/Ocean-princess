extends CanvasLayer
## Combat tour par tour — portage fidèle de game.js (jalon 2)

const THEME_BG := Color(0.035, 0.045, 0.09, 0.97)
const THEME_CARD := Color(0.10, 0.13, 0.22)
const THEME_GOLD := Color(1.0, 0.84, 0.4)
const THEME_GOOD := Color(0.55, 0.95, 0.65)
const THEME_BAD := Color(0.98, 0.55, 0.5)
const THEME_COMBO := Color(1.0, 0.72, 0.3)

var main: Node2D
var party: Array = []
var foes: Array = []
var over := false
var round_hits := {}
var round_num := 1
var log_lines: Array = []

var root: Control
var foes_box: HBoxContainer
var party_box: HBoxContainer
var log_label: Label
var turn_label: Label
var actions_box: HBoxContainer
var prompts_box: HBoxContainer

signal _action_picked(a: Dictionary)
signal _target_picked(u: Dictionary)

func _ready() -> void:
	layer = 10
	visible = false
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var bg := ColorRect.new()
	bg.color = THEME_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	turn_label = _make_label("", 15, THEME_GOLD)
	turn_label.position = Vector2(20, 10)
	turn_label.size = Vector2(920, 24)
	root.add_child(turn_label)
	foes_box = HBoxContainer.new()
	foes_box.position = Vector2(20, 44)
	foes_box.size = Vector2(920, 120)
	foes_box.add_theme_constant_override("separation", 14)
	foes_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(foes_box)
	log_label = _make_label("", 13, Color(0.78, 0.84, 0.98))
	log_label.position = Vector2(20, 176)
	log_label.size = Vector2(920, 150)
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(log_label)
	party_box = HBoxContainer.new()
	party_box.position = Vector2(20, 336)
	party_box.size = Vector2(600, 110)
	party_box.add_theme_constant_override("separation", 14)
	party_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(party_box)
	actions_box = HBoxContainer.new()
	actions_box.position = Vector2(20, 458)
	actions_box.size = Vector2(920, 76)
	actions_box.add_theme_constant_override("separation", 10)
	actions_box.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(actions_box)
	prompts_box = HBoxContainer.new()
	prompts_box.position = Vector2(20, 458)
	prompts_box.size = Vector2(920, 76)
	prompts_box.add_theme_constant_override("separation", 10)
	prompts_box.mouse_filter = Control.MOUSE_FILTER_PASS
	root.add_child(prompts_box)

func _make_label(txt: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _card(u: Dictionary, parent: Control, foe: bool) -> void:
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(170, 0)
	var bgc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = THEME_CARD
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	bgc.add_theme_stylebox_override("panel", sb)
	v.add_child(bgc)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 2)
	bgc.add_child(inner)
	var nm := _make_label(u["name"], 14, THEME_GOLD if foe else Color(0.92, 0.95, 1.0))
	inner.add_child(nm)
	var rl := _make_label(u["post"], 11, Color(0.55, 0.62, 0.82))
	inner.add_child(rl)
	var bar := ProgressBar.new()
	bar.max_value = u["max_hp"]
	bar.value = u["hp"]
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 10)
	var sb_bg := StyleBoxFlat.new()
	sb_bg.bg_color = Color(0.06, 0.08, 0.14)
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = THEME_BAD if foe else THEME_GOOD
	bar.add_theme_stylebox_override("background", sb_bg)
	bar.add_theme_stylebox_override("fill", sb_fill)
	inner.add_child(bar)
	var hpl := _make_label("%d / %d PV" % [u["hp"], u["max_hp"]], 11, Color(0.5, 0.6, 0.8))
	inner.add_child(hpl)
	u["bar"] = bar
	u["hp_label"] = hpl
	u["panel"] = bgc
	parent.add_child(v)

func _refresh() -> void:
	for u in party + foes:
		if not u.has("bar"):
			continue
		u["bar"].value = maxf(0.0, float(u["hp"]))
		u["hp_label"].text = "%d / %d PV" % [maxi(0, u["hp"]), u["max_hp"]]
		var sb: StyleBoxFlat = u["panel"].get_theme_stylebox("panel").duplicate()
		sb.bg_color = Color(0.06, 0.07, 0.12) if u["hp"] <= 0 else THEME_CARD
		u["panel"].add_theme_stylebox_override("panel", sb)
	var chips := ""
	for u in party:
		if u["hp"] > 0: chips += "⚓ %s   " % u["name"]
	for u in foes:
		if u["hp"] > 0: chips += "☠ %s   " % u["name"]
	turn_label.text = "TOUR %d — %s" % [round_num, chips]

func blog(t: String, col: Color = Color(0.78, 0.84, 0.98)) -> void:
	log_lines.append(t)
	if log_lines.size() > 6:
		log_lines = log_lines.slice(log_lines.size() - 6)
	log_label.text = "\n".join(log_lines)
	log_label.add_theme_color_override("font_color", col)

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func build_unit(def: Dictionary, is_foe: bool) -> Dictionary:
	var u := {
		"name": def["name"], "post": def.get("race", "Ennemi"),
		"hp": def["hp"], "max_hp": def["hp"], "atk": def["atk"], "is_foe": is_foe,
		"skill": def.get("skill"), "skill_cur": 99 if def.has("skill") else 0,
		"buff_turns": 0, "xp": def.get("xp", 0), "boss": def.get("boss", false),
		"enraged": false, "guard": false}
	return u

func hero_unit() -> Dictionary:
	var h: Dictionary = main.hero_stats()
	var u := {"name": h["name"], "post": "Creusoise", "hp": int(h["hp"]), "max_hp": int(h["max_hp"]),
		"atk": h["atk"], "is_foe": false, "hero": true, "skill": GameData.HERO["skill"],
		"skill_cur": 0, "buff_turns": 0, "xp": 0, "boss": false, "enraged": false, "guard": false}
	return u

func alive(list: Array) -> Array:
	return list.filter(func(u): return u["hp"] > 0)

func start_battle(foe_keys: Array) -> void:
	party = [hero_unit()]
	for id in main.crew:
		var cu: Dictionary = GameData.COMP[id]
		party.append(build_unit(cu, false))
	foes = []
	for k in foe_keys:
		foes.append(build_unit(GameData.FOES[k], true))
	over = false
	round_num = 1
	round_hits = {}
	log_lines = []
	for c in foes_box.get_children() + party_box.get_children():
		c.queue_free()
	for u in party:
		_card(u, party_box, false)
	for u in foes:
		_card(u, foes_box, true)
	visible = true
	main.ui_busy = true
	blog("— " + ", ".join(foes.map(func(f): return f["name"])) + " —", THEME_GOLD)
	_refresh()
	await battle_loop()

func dmg_calc(base: float) -> int:
	return maxi(1, roundi(base * randf_range(0.85, 1.15)))

func _ask_action(u: Dictionary) -> Dictionary:
	for c in actions_box.get_children():
		c.queue_free()
	_add_btn(actions_box, "Attaquer", func(): _action_picked.emit({"a": "atk"}))
	_add_btn(actions_box, u["skill"]["name"], func(): _action_picked.emit({"a": "skill"}),
		u["skill_cur"] < u["skill"]["cd"], u["skill"]["desc"])
	_add_btn(actions_box, "Pain (%d)" % main.inv_pain, func(): _action_picked.emit({"a": "item"}),
		main.inv_pain <= 0, "Rend 25 PV")
	_add_btn(actions_box, "Défendre", func(): _action_picked.emit({"a": "def"}))
	_add_btn(actions_box, "Fuir", func(): _action_picked.emit({"a": "flee"}),
		foes.any(func(f): return f["boss"]))
	var a: Dictionary = await _action_picked
	return a

func _add_btn(parent: Control, txt: String, cb: Callable, dis: bool = false, tip: String = "") -> void:
	var b := Button.new()
	b.text = txt
	b.disabled = dis
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(150, 44)
	b.pressed.connect(cb)
	parent.add_child(b)

func choose_foe() -> Dictionary:
	return await _pick_unit(foes, "Choisissez une cible :")

func choose_ally() -> Dictionary:
	return await _pick_unit(alive(party), "Choisissez un allié :")

func _pick_unit(list: Array, title: String) -> Dictionary:
	for c in actions_box.get_children():
		c.queue_free()
	prompts_box.add_child(_make_label(title, 13, THEME_GOLD))
	var result: Array = [null]
	for u in list:
		var uu: Dictionary = u
		var b := Button.new()
		b.text = "%s (%d/%d)" % [uu["name"], maxi(0, uu["hp"]), uu["max_hp"]]
		b.custom_minimum_size = Vector2(190, 44)
		b.pressed.connect(func():
			result[0] = uu
			_target_picked.emit(uu))
		prompts_box.add_child(b)
	await _target_picked
	for c in prompts_box.get_children():
		c.queue_free()
	return result[0]

func hit_foe(attacker: Dictionary, foe: Dictionary, amount: int, label: String) -> void:
	foe["hp"] -= amount
	blog("%s → %s subit %d dégâts !" % [label, foe["name"], amount], THEME_GOOD)
	_refresh()
	if foe["boss"] and not foe["enraged"] and foe["hp"] < foe["max_hp"] / 2:
		foe["enraged"] = true
		foe["atk"] += 4
		foe["skill"] = {"name": "Poing de Cendre", "cd": 2, "mult": 1.6, "type": "dmg"}
		foe["skill_cur"] = 0
		blog("La lanterne du Gardien s'embrase ! Il entre en frénésie (+4 ATK).", THEME_COMBO)
	await _wait(0.42)
	if foe["hp"] <= 0:
		blog("%s est vaincu !" % foe["name"], THEME_COMBO)
		_refresh()
		await _wait(0.3)

func battle_loop() -> void:
	while not over:
		round_hits = {}
		for u in party:
			if over or u["hp"] <= 0:
				continue
			_refresh()
			var act: Dictionary = await _ask_action(u)
			while (act["a"] == "skill" and u["skill_cur"] < u["skill"]["cd"]) \
					or (act["a"] == "item" and main.inv_pain <= 0):
				act = await _ask_action(u)
			match act["a"]:
				"flee":
					if randf() < 0.65:
						blog("Vous vous glissez dans un tunnel latéral…")
						await end_battle("flee")
						return
					blog("La fuite échoue !", THEME_BAD)
					await _wait(0.4)
				"def":
					u["guard"] = true
					blog("%s lève la garde (dégâts subis -50%% ce tour)." % u["name"])
					await _wait(0.35)
				"item":
					main.inv_pain -= 1
					u["hp"] = mini(u["max_hp"], u["hp"] + 25)
					blog("Pain des Profondeurs ! +25 PV pour %s." % u["name"], THEME_GOOD)
					_refresh()
					await _wait(0.45)
				"atk":
					var foe: Dictionary = await choose_foe()
					var d := dmg_calc(u["atk"] * (1.3 if u["buff_turns"] > 0 else 1.0))
					await hit_foe(u, foe, d, "%s attaque" % u["name"])
					_round_hit(foe, u["atk"])
				"skill":
					var s: Dictionary = u["skill"]
					u["skill_cur"] = 0
					if s["type"] == "healbuff":
						var ally: Dictionary = await choose_ally()
						ally["hp"] = mini(ally["max_hp"], ally["hp"] + s["heal"])
						ally["buff_turns"] = 2
						blog("%s ! %s : +%d PV et enflammé (+30%% ATK)." % [s["name"], ally["name"], s["heal"]], THEME_GOOD)
						_refresh()
						await _wait(0.45)
					elif s["type"] == "aoe":
						blog("%s ! L'ensemble du couloir s'effondre sur les ennemis." % s["name"], THEME_GOOD)
						for f in alive(foes):
							if f["hp"] > 0:
								await hit_foe(u, f, dmg_calc(u["atk"] * s["aoe"]), "Éboulement")
								_round_hit(f, u["atk"])
					else:
						var foe2: Dictionary = await choose_foe()
						var d2 := dmg_calc(u["atk"] * s["mult"])
						await hit_foe(u, foe2, d2, s["name"])
						_round_hit(foe2, u["atk"])
			u["skill_cur"] = mini(u["skill"]["cd"], u["skill_cur"] + 1)
			if not over and alive(foes).is_empty():
				await end_battle("win")
				return
		if not over:
			await _combined_attacks()
		if over:
			return
		for f in foes:
			if over or f["hp"] <= 0:
				continue
			var targets := alive(party)
			if targets.is_empty():
				await end_battle("lose")
				return
			var target: Dictionary = targets.pick_random()
			if f["skill"] != null and f["skill_cur"] >= f["skill"]["cd"]:
				f["skill_cur"] = 0
				var d: int = dmg_calc(f["atk"] * f["skill"]["mult"])
				target["hp"] -= d
				blog("%s — %s ! %s subit %d dégâts !" % [f["name"], f["skill"]["name"], target["name"], d], THEME_BAD)
			else:
				var d2: int = dmg_calc(f["atk"])
				var crit := randf() < 0.1
				if crit:
					d2 = roundi(d2 * 1.5)
				if target["guard"]:
					d2 = roundi(d2 / 2.0)
				target["hp"] -= d2
				blog("%s%s frappe %s : %d dégâts !" % [f["name"], " CRITIQUE" if crit else "", target["name"], d2], THEME_BAD)
			_refresh()
			await _wait(0.48)
			if target["hp"] <= 0:
				blog("%s s'effondre…" % target["name"], THEME_BAD)
				_refresh()
			if alive(party).is_empty():
				await end_battle("lose")
				return
		for u in party:
			u["guard"] = false
			if u["buff_turns"] > 0:
				u["buff_turns"] -= 1
		for f in foes:
			f["skill_cur"] += 1
		round_num += 1

func _round_hit(foe: Dictionary, atk: int) -> void:
	var key: String = foe["name"]
	if not round_hits.has(key):
		round_hits[key] = []
	round_hits[key].append(atk)

func _combined_attacks() -> void:
	for key in round_hits:
		if round_hits[key].size() < 2:
			continue
		var foe: Dictionary = {}
		for f in foes:
			if f["name"] == key and f["hp"] > 0:
				foe = f
				break
		if foe.is_empty():
			continue
		var bonus := roundi(0.4 * float(round_hits[key].reduce(func(a, b): return a + b, 0)))
		await hit_foe({}, foe, bonus, "ATTAQUE COMBINÉE !")
		if alive(foes).is_empty():
			await end_battle("win")
			return

func end_battle(result: String) -> void:
	over = true
	main.battle_result(result, party[0])
	if result != "lose":
		blog("Combat terminé.", THEME_GOLD)
	await _wait(0.4)
	visible = false
	for c in actions_box.get_children() + prompts_box.get_children():
		c.queue_free()
	main.ui_busy = false
