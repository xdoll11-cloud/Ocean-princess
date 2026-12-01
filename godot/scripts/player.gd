extends Node2D
## Luce — déplacement, lanterne, interaction, suiveurs (jalons 2-4)

const TILE := 32
const SPEED := 150.0
const LIGHT_TEX := preload("res://assets/light_radial.png")

var main: Node2D
var light: PointLight2D
var spr: Sprite2D
var dust: CPUParticles2D
var pix := false
var e_cd := 0.0
var trail: Array = []
var followers: Array = []
var walk_t := 0.0
var flick_t := 0.0
var base_energy := 1.15
var part := 1

func _ready() -> void:
	spr = Sprite2D.new()
	spr.texture = preload("res://assets/luce.png")
	add_child(spr)
	light = PointLight2D.new()
	light.texture = LIGHT_TEX
	light.color = Color(1.0, 0.85, 0.55)
	light.energy = 1.15
	light.texture_scale = 0.55
	light.position = Vector2(10, -4)
	light.shadow_enabled = true
	light.shadow_filter = PointLight2D.SHADOW_FILTER_PCF13
	light.shadow_filter_smooth = 2.0
	light.shadow_color = Color(0.0, 0.0, 0.05, 0.6)
	add_child(light)
	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = 960
	cam.limit_bottom = 544
	cam.make_current()
	add_child(cam)
	dust = CPUParticles2D.new()
	dust.texture = preload("res://assets/dust.png")
	dust.amount = 10
	dust.lifetime = 2.2
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	dust.emission_sphere_radius = 26.0
	dust.gravity = Vector2(0, -7)
	dust.initial_velocity_min = 2.0
	dust.initial_velocity_max = 8.0
	dust.scale_amount_min = 0.5
	dust.scale_amount_max = 1.0
	dust.color = Color(1.0, 0.9, 0.7, 0.55)
	add_child(dust)
	set_part(part)

func on_pix() -> void:
	pix = true
	light.texture_scale = 0.95
	base_energy = 1.3

func set_part(p: int) -> void:
	part = p
	if dust == null:
		return
	if p == 2:
		dust.color = Color(0.6, 0.9, 1.0, 0.6)
		dust.gravity = Vector2(0, -18)
		dust.direction = Vector2(0, -1)
		dust.spread = 25.0
		dust.initial_velocity_min = 6.0
		dust.initial_velocity_max = 14.0

func add_follower(id: String) -> void:
	var texs := {
		"brak": preload("res://assets/brak.png"),
		"pix": preload("res://assets/pix.png"),
		"thalassa": preload("res://assets/thalassa.png"),
	}
	var s := Sprite2D.new()
	s.texture = texs[id]
	main.add_child(s)
	s.position = position
	followers.append(s)

func _process(delta: float) -> void:
	flick_t += delta
	light.energy = base_energy + 0.05 * sin(flick_t * 9.0) + 0.03 * sin(flick_t * 23.7)
	e_cd = maxf(0.0, e_cd - delta)
	if Input.is_key_pressed(KEY_E) and e_cd == 0.0:
		e_cd = 0.25
		main.on_e()
		return
	if main.ui_busy or main.dialog_open:
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_Q):
		dir.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		dir.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_Z):
		dir.y -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		dir.y += 1
	if dir == Vector2.ZERO:
		spr.position.y = 0.0
		return
	walk_t += delta
	if dir.x != 0:
		spr.flip_h = dir.x < 0
	spr.position.y = -1.5 + absf(sin(walk_t * 8.0)) * 2.5
	var step := dir.normalized() * SPEED * delta
	_move(step)
	_follow()

func _move(step: Vector2) -> void:
	if not main.is_blocked(main.cell_of(position + Vector2(step.x, 0))):
		position.x += step.x
	if not main.is_blocked(main.cell_of(position + Vector2(0, step.y))):
		position.y += step.y

func _follow() -> void:
	trail.append(position)
	if trail.size() > 64:
		trail.pop_front()
	for i in followers.size():
		var idx: int = trail.size() - 1 - 12 * (i + 1)
		if idx >= 0:
			followers[i].position = trail[idx]
