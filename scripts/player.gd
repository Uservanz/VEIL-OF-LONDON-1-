
extends CharacterBody2D

signal npc_nearby(message: String)
signal form_changed(new_form: String)
signal action_performed(action: String)
signal reputation_changed(score: int)

const WALK_SPEED := 190.0
const RUN_SPEED := 285.0
const JUMP_VELOCITY := -390.0

var gravity := 980.0
var touch_move := 0
var touch_sprint := false
var jump_requested := false

var form := "CITIZEN"
var facing := 1

var power_cooldown := 0.0
var nearby_cooldown := 0.0
var power_flash := 0.0
var action_cooldown := 0.0

var reputation_score := 0

var animation_time := 0.0
var movement_blend := 0.0
var coat_sway := 0.0


func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()

	shape.size = Vector2(22, 42)
	collision.shape = shape
	collision.position = Vector2(0, -21)

	add_child(collision)
	queue_redraw()


func set_touch_move(direction: int) -> void:
	touch_move = direction


func set_touch_sprint(enabled: bool) -> void:
	touch_sprint = enabled


func request_jump() -> void:
	jump_requested = true


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	elif jump_requested:
		velocity.y = JUMP_VELOCITY

	jump_requested = false

	var direction := Input.get_axis("ui_left", "ui_right")

	if touch_move != 0:
		direction = touch_move

	if direction != 0:
		facing = int(sign(direction))

	var sprinting := Input.is_key_pressed(KEY_SHIFT) or touch_sprint
	var target_speed := RUN_SPEED if sprinting else WALK_SPEED

	velocity.x = direction * target_speed
	move_and_slide()

	power_cooldown = maxf(0.0, power_cooldown - delta)
	nearby_cooldown = maxf(0.0, nearby_cooldown - delta)
	power_flash = maxf(0.0, power_flash - delta)
	action_cooldown = maxf(0.0, action_cooldown - delta)

	if Input.is_action_just_pressed("ui_accept"):
		request_jump()

	if Input.is_action_just_pressed("ui_select"):
		toggle_form()

	if Input.is_action_just_pressed("ui_focus_next"):
		use_power()

	_check_npcs()


func _process(delta: float) -> void:
	animation_time += delta

	var moving := absf(velocity.x) > 10.0
	var target_blend := 1.0 if moving else 0.0

	movement_blend = move_toward(
		movement_blend,
		target_blend,
		delta * 5.0
	)

	coat_sway = sin(animation_time * 8.0) * movement_blend

	queue_redraw()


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
		npc_nearby.emit("The shadows stir around you.")
	elif form == "THE RADIANT":
		npc_nearby.emit("Radiant light illuminates the fog.")
	else:
		npc_nearby.emit("Your ordinary form has no supernatural power.")

	queue_redraw()


func perform_help_action() -> void:
	_perform_social_action("HELP", 10)


func perform_crime_action() -> void:
	_perform_social_action("CRIME", -10)


func _perform_social_action(action: String, amount: int) -> void:
	if action_cooldown > 0.0:
		return

	var nearest_npc: Node2D = null
	var nearest_distance := 100.0

	for npc in get_parent().get_children():
		if npc.has_method("react_to_action"):
			var distance := global_position.distance_to(npc.global_position)

			if distance < nearest_distance:
				nearest_distance = distance
				nearest_npc = npc

	if nearest_npc == null:
		npc_nearby.emit("No citizen nearby.")
		return

	nearest_npc.react_to_action(action)

	reputation_score = clampi(
		reputation_score + amount,
		-100,
		100
	)

	reputation_changed.emit(reputation_score)
	action_performed.emit(action)

	action_cooldown = 3.0

	if action == "HELP":
		npc_nearby.emit("You helped a citizen. Reputation increased.")
	else:
		npc_nearby.emit("You committed a crime. Reputation decreased.")


func _check_npcs() -> void:
	if nearby_cooldown > 0.0:
		return

	var root := get_parent()

	for npc in root.get_children():
		if npc.has_method("react_to_player"):
			if global_position.distance_to(npc.global_position) < 95.0:
				npc.react_to_player(form)
				nearby_cooldown = 2.0
				break


func _draw() -> void:
	var coat_color := Color("#252735")
	var trim_color := Color("#77717D")
	var glow_color := Color("#B7C8FF")

	if form == "THE ABYSS":
		coat_color = Color("#100D20")
		trim_color = Color("#56316E")
		glow_color = Color("#A64DFF")
	elif form == "THE RADIANT":
		coat_color = Color("#B49A55")
		trim_color = Color("#F4D98A")
		glow_color = Color("#FFE9A3")

	draw_set_transform(
		Vector2.ZERO,
		0.0,
		Vector2(float(facing), 1.0)
	)

	var walk := sin(animation_time * 11.0) * 3.0 * movement_blend
	var bob := absf(sin(animation_time * 11.0)) * 1.5 * movement_blend

	if form == "THE RADIANT":
		draw_circle(
			Vector2(0, -27),
			23.0 + sin(animation_time * 3.0) * 2.0,
			Color(1.0, 0.83, 0.40, 0.10)
		)

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-8, -5),
			Vector2(-13 - coat_sway, -17),
			Vector2(-10, -36),
			Vector2(0, -40),
			Vector2(10, -36),
			Vector2(13, -17),
			Vector2(8, -5)
		]),
		Color(0.015, 0.015, 0.03, 0.35)
	)

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-8, -23),
			Vector2(-13 - coat_sway * 2.0, -15),
			Vector2(-15 - coat_sway * 3.0, -3),
			Vector2(-7, -5),
			Vector2(0, -23)
		]),
		coat_color.darkened(0.15)
	)

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(8, -23),
			Vector2(13 + coat_sway * 2.0, -15),
			Vector2(15 + coat_sway * 3.0, -3),
			Vector2(7, -5),
			Vector2(0, -23)
		]),
		coat_color
	)

	draw_line(Vector2(-4, -9), Vector2(-5 + walk, -2), Color("#171720"), 5.0)
	draw_line(Vector2(4, -9), Vector2(5 - walk, -2), Color("#171720"), 5.0)

	draw_rect(Rect2(-9 + walk, -3, 7, 3), Color("#090A10"))
	draw_rect(Rect2(2 - walk, -3, 7, 3), Color("#090A10"))

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-8, -29),
			Vector2(8, -29),
			Vector2(11, -8),
			Vector2(6, -5),
			Vector2(-6, -5),
			Vector2(-11, -8)
		]),
		coat_color
	)

	draw_line(Vector2(0, -28), Vector2(0, -7), trim_color, 1.5)
	draw_circle(Vector2(2, -20), 1.0, trim_color)
	draw_circle(Vector2(2, -15), 1.0, trim_color)

	var arm_swing := walk * 0.8

	draw_line(Vector2(-8, -26), Vector2(-12 + arm_swing, -12), coat_color, 4.0)
	draw_line(Vector2(8, -26), Vector2(12 - arm_swing, -13), coat_color, 4.0)

	draw_circle(Vector2(-12 + arm_swing, -11), 2.5, Color("#C18B70"))
	draw_circle(Vector2(12 - arm_swing, -12), 2.5, Color("#C18B70"))

	draw_rect(Rect2(-3, -34, 6, 7), Color("#B98269"))

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-7, -45 - bob),
			Vector2(7, -45 - bob),
			Vector2(8, -36 - bob),
			Vector2(4, -32 - bob),
			Vector2(-4, -32 - bob),
			Vector2(-8, -36 - bob)
		]),
		Color("#D5A184")
	)

	draw_rect(Rect2(-8, -46 - bob, 16, 4), Color("#17141B"))
	draw_rect(Rect2(2, -41 - bob, 2, 2), glow_color)

	draw_rect(Rect2(-11, -49 - bob, 22, 3), Color("#090A10"))
	draw_rect(Rect2(-7, -57 - bob, 14, 9), Color("#11121B"))
	draw_rect(Rect2(-7, -50 - bob, 14, 2), trim_color)

	if form == "THE ABYSS":
		for i in range(3):
			var wave := sin(animation_time * 5.0 + float(i)) * 5.0

			draw_line(
				Vector2(-7, -20),
				Vector2(-20 - wave, -29 - i * 5),
				Color("#32134E"),
				3.0
			)

			draw_line(
				Vector2(7, -20),
				Vector2(20 + wave, -27 - i * 5),
				Color("#7533A0"),
				2.5
			)

		draw_circle(Vector2(0, -42), 2.0, Color("#B76BFF"))

	elif form == "THE RADIANT":
		for i in range(4):
			var angle := animation_time * 1.5 + i * PI / 2.0
			var point := Vector2(cos(angle), sin(angle)) * 25.0

			draw_circle(
				Vector2(0, -27) + point,
				2.0,
				glow_color
			)

		draw_line(Vector2(-12, -29), Vector2(-12, -12), trim_color, 2.0)
		draw_line(Vector2(12, -29), Vector2(12, -12), trim_color, 2.0)

	if power_flash > 0.0:
		draw_circle(
			Vector2(20, -23),
			35.0 * power_flash / 0.35,
			Color(glow_color.r, glow_color.g, glow_color.b, 0.25)
		)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
