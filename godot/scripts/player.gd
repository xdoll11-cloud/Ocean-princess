extends Node2D
## Luce — déplacement + lanterne (jalon 1)

const TILE := 32
const SPEED := 150.0
const LIGHT_TEX := preload("res://assets/light_radial.png")

var main: Node2D
var light: PointLight2D
var pix := false
var e_cd := 0.0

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

func _process(delta: float) -> void:
	e_cd = maxf(0.0, e_cd - delta)
	if Input.is_key_pressed(KEY_L) and not pix and main:
		main.set_pix(true)
	if Input.is_key_pressed(KEY_E) and e_cd == 0.0:
		e_cd = 0.4
		_try_break_wall()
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

func _move(step: Vector2) -> void:
	if not main.is_blocked(_cell(position + Vector2(step.x, 0))):
		position.x += step.x
	if not main.is_blocked(_cell(position + Vector2(0, step.y))):
		position.y += step.y

func _cell(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / float(TILE)), floori(pos.y / float(TILE)))

func _try_break_wall() -> void:
	for off: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c: Vector2i = _cell(position) + off
		if c.y < 0 or c.y >= MapData.MH or c.x < 0 or c.x >= MapData.MW:
			continue
		if MapData.MAP[c.y][c.x] == "w" and main.is_blocked(c):
			main.break_wall(c)
			return
