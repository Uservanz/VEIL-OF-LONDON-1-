extends CharacterBody2D

signal npc_nearby(message: String)
signal form_changed(new_form: String)

const SPEED := 190.0
const JUMP_VELOCITY := -390.0
var gravity := 980.0
var touch_move := 0
var jump_requested := false
var form := "CITIZEN"
var facing := 1
var power_cooldown := 0.0
var nearby_cooldown := 0.0
var power_flash := 0.0

func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 42)
	collision.shape = shape
	collision.position = Vector2(0,-21)
	add_child(collision)
	queue_redraw()

func set_touch_move(direction: int) -> void:
	touch_move = direction

func request_jump() -> void:
	jump_requested = true

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		if jump_requested:
			velocity.y = JUMP_VELOCITY
	jump_requested = false
	var dir := Input.get_axis("ui_left", "ui_right")
	if touch_move != 0:
		dir = touch_move
	if dir != 0:
		facing = int(sign(dir))
	velocity.x = dir * SPEED
	move_and_slide()
	power_cooldown = maxf(0.0,power_cooldown-delta)
	nearby_cooldown = maxf(0.0,nearby_cooldown-delta)
	power_flash = maxf(0.0,power_flash-delta)
	if Input.is_action_just_pressed("ui_accept"):
		request_jump()
	if Input.is_action_just_pressed("ui_select"):
		toggle_form()
	if Input.is_action_just_pressed("ui_focus_next"):
		use_power()
	_check_npcs()

func toggle_form() -> void:
	if form == "CITIZEN":
		form = "THE ABYSS"
	elif form == "THE ABYSS":
		form = "THE RADIANT"
	else:
		form = "CITIZEN"
	form_changed.emit(form)
	queue_redraw()

func use_power() -> void:
	if power_cooldown > 0.0:
		return
	power_cooldown = 1.0
	power_flash = 0.35
	if form == "THE ABYSS":
		npc_nearby.emit("Shadow tendrils lash outward. Nearby townsfolk recoil!")
	elif form == "THE RADIANT":
		npc_nearby.emit("A burst of radiant light illuminates the fog.")
	else:
		npc_nearby.emit("You have no supernatural power in your ordinary form.")
	queue_redraw()

func _check_npcs() -> void:
	if nearby_cooldown > 0.0:
		return
	var root := get_parent()
	for n in root.get_children():
		if n.has_method("react_to_player") and global_position.distance_to(n.global_position) < 95:
			n.react_to_player(form)
			nearby_cooldown = 2.0
			break

func _draw() -> void:
	# Small deliberately blocky placeholder sprite.
	var coat := Color(0.18,0.20,0.28)
	if form == "THE ABYSS":
		coat = Color(0.035,0.025,0.075)
	elif form == "THE RADIANT":
		coat = Color(0.78,0.69,0.35)
	draw_rect(Rect2(-8,-39,16,14),Color(0.78,0.58,0.42))
	draw_rect(Rect2(-10,-25,20,22),coat)
	draw_rect(Rect2(-9,-4,7,5),Color(0.12,0.10,0.12))
	draw_rect(Rect2(2,-4,7,5),Color(0.12,0.10,0.12))
	draw_rect(Rect2(-11,-42,22,4),Color(0.08,0.07,0.10))
	draw_rect(Rect2(-6,-48,12,7),Color(0.08,0.07,0.10))
	if form == "THE ABYSS":
		for i in range(3):
			var sway := sin(Time.get_ticks_msec()*0.012+i)*5.0
			draw_line(Vector2(-7*facing,-18),Vector2(-22*facing+sway,-29-i*5),Color(0.10,0.02,0.18),4.0)
			draw_line(Vector2(7*facing,-18),Vector2(22*facing-sway,-25-i*4),Color(0.18,0.03,0.24),3.0)
	elif form == "THE RADIANT":
		draw_rect(Rect2(-13,-30,3,15),Color(1.0,0.88,0.45,0.9))
		draw_rect(Rect2(10,-30,3,15),Color(1.0,0.88,0.45,0.9))
	if power_flash > 0:
		draw_circle(Vector2(20*facing,-20),35*power_flash/0.35,Color(0.7,0.8,1.0,0.35))
