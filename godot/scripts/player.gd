extends Node2D
## Luce — déplacement, lanterne, interaction (jalon 2)

const TILE := 32
const SPEED := 150.0
const LIGHT_TEX := preload("res://assets/light_radial.png")

var main: Node2D
var light: PointLight2D
var pix := false
var e_cd := 0.0
var trail: Array = []
var followers: Array = []

func _ready() -> void:
	var spr := Sprite2D.new()
	spr.texture = preload("res://assets/luce.png")
	add_child(spr)
	light = PointLight2D.new()
	light.texture = LIGHT_TEX
	light.color = Color(1.0, 0.85, 0.55)
	light.energy = 1.15
	light.texture_scale = 0.55
	light.position = Vector2(10, -4)
	add_child(light)
	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = 960
	cam.limit_bottom = 544
	cam.make_current()
	add_child(cam)

func on_pix() -> void:
	pix = true
	light.texture_scale = 0.95
	light.energy = 1.3

func add_follower(id: String) -> void:
	var texs := {
		"brak": preload("res://assets/brak.png"),
		"pix": preload("res://assets/pix.png"),
	}
	var s := Sprite2D.new()
	s.texture = texs[id]
	main.add_child(s)
	s.position = position
	followers.append(s)

func _process(delta: float) -> void:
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
		return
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
	if trail.size() > 48:
		trail.pop_front()
	for i in followers.size():
		var idx: int = trail.size() - 1 - 12 * (i + 1)
		if idx >= 0:
			followers[i].position = trail[idx]
