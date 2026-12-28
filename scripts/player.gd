
extends CharacterBody2D

signal npc_nearby(message: String)
signal form_changed(new_form: String)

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

var animation_clock := 0.0
var movement_amount := 0.0
var is_running := false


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
	animation_clock += delta

	if not is_on_floor():
		velocity.y += gravity * delta
	elif jump_requested:
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("ui_accept"):
		jump_requested = true

	if is_on_floor() and jump_requested:
		velocity.y = JUMP_VELOCITY

	jump_requested = false

	var direction := Input.get_axis("ui_left", "ui_right")

	if touch_move != 0:
		direction = float(touch_move)

	if direction != 0:
		facing = int(sign(direction))

	is_running = touch_sprint or Input.is_key_pressed(KEY_SHIFT)

	var current_speed := RUN_SPEED if is_running else WALK_SPEED
	velocity.x = direction * current_speed

	movement_amount = absf(direction)

	move_and_slide()

	if Input.is_action_just_pressed("ui_select"):
		toggle_form()

	if Input.is_action_just_pressed("ui_focus_next"):
		use_power()

	power_cooldown = maxf(0.0, power_cooldown - delta)
	nearby_cooldown = maxf(0.0, nearby_cooldown - delta)
	power_flash = maxf(0.0, power_flash - delta)

	_check_npcs()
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
		npc_nearby.emit("A mysterious shadow surrounds you.")
	elif form == "THE RADIANT":
		npc_nearby.emit("Radiant light illuminates the fog.")
	else:
		npc_nearby.emit("Your ordinary form has no supernatural ability.")

	queue_redraw()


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
	var airborne := not is_on_floor()
	var moving := movement_amount > 0.1

	var speed_factor := 1.0
	if is_running:
		speed_factor = 1.45

	var cycle := animation_clock * (9.0 if not is_running else 14.0)

	var bob := 0.0
	var leg_swing := 0.0
	var arm_swing := 0.0

	if moving and not airborne:
		bob = absf(sin(cycle)) * 2.0
		leg_swing = sin(cycle) * 5.0 * speed_factor
		arm_swing = sin(cycle + PI) * 4.0 * speed_factor
	elif not airborne:
		bob = sin(animation_clock * 2.0) * 0.8

	if airborne:
		bob = -2.0

	var coat := Color(0.18, 0.20, 0.28)
	var coat_dark := Color(0.09, 0.10, 0.16)
	var accent := Color(0.45, 0.38, 0.30)

	if form == "THE ABYSS":
		coat = Color(0.035, 0.025, 0.075)
		coat_dark = Color(0.015, 0.01, 0.035)
		accent = Color(0.30, 0.08, 0.55)
	elif form == "THE RADIANT":
		coat = Color(0.78, 0.69, 0.35)
		coat_dark = Color(0.38, 0.29, 0.12)
		accent = Color(1.0, 0.88, 0.48)

	# Face the direction of movement.
	draw_set_transform(
		Vector2.ZERO,
		0.0,
		Vector2(float(facing), 1.0)
	)

	# Ground shadow.
	draw_circle(
		Vector2(0, -1),
		11.0 if not airborne else 8.0,
		Color(0.0, 0.0, 0.0, 0.25)
	)

	# Coat movement.
	var coat_sway := leg_swing * 0.35

	# Back arm.
	draw_line(
		Vector2(-7, -25 + bob),
		Vector2(-10 + arm_swing * 0.4, -14 + bob),
		coat_dark,
		5.0
	)

	# Legs.
	var left_leg_end := Vector2(-5 + leg_swing, -3 + bob)
	var right_leg_end := Vector2(5 - leg_swing, -3 + bob)

	if airborne:
		left_leg_end = Vector2(-8, -7)
		right_leg_end = Vector2(7, -5)

	draw_line(
		Vector2(-4, -11 + bob),
		left_leg_end,
		coat_dark,
		5.0
	)

	draw_line(
		Vector2(4, -11 + bob),
		right_leg_end,
		coat_dark,
		5.0
	)

	# Shoes.
	draw_rect(
		Rect2(left_leg_end.x - 3, left_leg_end.y - 1, 7, 4),
		Color(0.10, 0.08, 0.10)
	)

	draw_rect(
		Rect2(right_leg_end.x - 3, right_leg_end.y - 1, 7, 4),
		Color(0.10, 0.08, 0.10)
	)

	# Main coat.
	draw_rect(
		Rect2(-10, -29 + bob, 20, 20),
		coat
	)

	# Coat front detail.
	draw_rect(
		Rect2(-2, -27 + bob, 4, 17),
		coat_dark
	)

	draw_rect(
		Rect2(3, -25 + bob, 2, 3),
		accent
	)

	# Moving coat tails.
	draw_line(
		Vector2(-7, -12 + bob),
		Vector2(-10 - coat_sway, -5 + bob),
		coat,
		4.0
	)

	draw_line(
		Vector2(7, -12 + bob),
		Vector2(10 + coat_sway, -5 + bob),
		coat,
		4.0
	)

	# Front arm.
	draw_line(
		Vector2(7, -25 + bob),
		Vector2(10 + arm_swing * 0.4, -15 + bob),
		coat,
		5.0
	)

	draw_circle(
		Vector2(10 + arm_swing * 0.4, -14 + bob),
		2.5,
		Color(0.78, 0.58, 0.42)
	)

	# Neck and head.
	draw_rect(
		Rect2(-3, -33 + bob, 6, 5),
		Color(0.64, 0.43, 0.33)
	)

	draw_rect(
		Rect2(-7, -43 + bob, 14, 12),
		Color(0.78, 0.58, 0.42)
	)

	# Face detail.
	draw_rect(
		Rect2(2, -38 + bob, 2, 2),
		Color(0.08, 0.07, 0.09)
	)

	# Victorian hat.
	draw_rect(
		Rect2(-10, -45 + bob, 20, 3),
		Color(0.07, 0.06, 0.09)
	)

	draw_rect(
		Rect2(-6, -52 + bob, 12, 8),
		Color(0.09, 0.07, 0.11)
	)

	draw_rect(
		Rect2(-6, -45 + bob, 12, 2),
		accent
	)

	# Abyss form details.
	if form == "THE ABYSS":
		for i in range(3):
			var sway := sin(animation_clock * 5.0 + i) * 5.0

			draw_line(
				Vector2(-7, -19 + bob),
				Vector2(-22 + sway, -27 - i * 5 + bob),
				Color(0.10, 0.02, 0.18),
				3.5
			)

			draw_line(
				Vector2(7, -19 + bob),
				Vector2(22 - sway, -25 - i * 4 + bob),
				Color(0.18, 0.03, 0.24),
				3.0
			)

	# Radiant form details.
	elif form == "THE RADIANT":
		var glow_alpha := 0.25 + absf(sin(animation_clock * 3.0)) * 0.25

		draw_circle(
			Vector2(0, -24 + bob),
			18.0,
			Color(1.0, 0.82, 0.35, glow_alpha)
		)

		draw_rect(
			Rect2(-13, -29 + bob, 3, 15),
			Color(1.0, 0.88, 0.45, 0.9)
		)

		draw_rect(
			Rect2(10, -29 + bob, 3, 15),
			Color(1.0, 0.88, 0.45, 0.9)
		)

	# Power effect.
	if power_flash > 0.0:
		draw_circle(
			Vector2(20, -20),
			35.0 * power_flash / 0.35,
			Color(0.7, 0.8, 1.0, 0.35)
		)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
