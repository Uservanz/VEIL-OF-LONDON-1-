
extends CharacterBody2D

signal npc_nearby(message: String)
signal form_changed(new_form: String)
signal action_performed(action: String)
signal reputation_changed(score: int)
signal attack_performed

const WALK_SPEED := 190.0
const RUN_SPEED := 285.0
const MOVE_ACCELERATION := 1250.0
const MOVE_DECELERATION := 1650.0
var touch_move := Vector2.ZERO
var virtual_move := Vector2.ZERO
var touch_sprint := false

var form := "CITIZEN"
var facing := 1
var facing_direction := Vector2.DOWN

var power_cooldown := 0.0
var nearby_cooldown := 0.0
var power_flash := 0.0
var action_cooldown := 0.0
var action_state := ""
var action_timer := 0.0
var transform_effect_timer := 0.0
var hit_reaction_timer := 0.0

var reputation_score := 0

var animation_time := 0.0
var movement_blend := 0.0
var coat_sway := 0.0
var character_sprite: AnimatedSprite2D


func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()

	shape.size = Vector2(22, 18)
	collision.shape = shape
	collision.position = Vector2.ZERO

	add_child(collision)

	character_sprite = AnimatedSprite2D.new()
	character_sprite.name = "CharacterSprite"
	character_sprite.position = Vector2(0, -8)
	character_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	character_sprite.sprite_frames = _create_character_frames()
	add_child(character_sprite)
	character_sprite.play("idle")


func set_touch_move(direction: int) -> void:
	match direction:
		-1: touch_move = Vector2.LEFT
		1: touch_move = Vector2.RIGHT
		2: touch_move = Vector2.UP
		3: touch_move = Vector2.DOWN
		_: touch_move = Vector2.ZERO


func set_virtual_move(direction: Vector2) -> void:
	virtual_move = direction.limit_length(1.0)


func set_touch_sprint(enabled: bool) -> void:
	touch_sprint = enabled


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if virtual_move.length() > 0.01:
		direction = virtual_move
	elif touch_move != Vector2.ZERO:
		direction = touch_move

	if direction.length() > 1.0:
		direction = direction.normalized()

	if direction.length() > 0.05:
		facing_direction = direction
		if absf(direction.x) > 0.1:
			facing = int(signf(direction.x))

	var sprinting := Input.is_key_pressed(KEY_SHIFT) or touch_sprint
	var target_speed := RUN_SPEED if sprinting else WALK_SPEED
	var target_velocity := direction * target_speed
	var acceleration := MOVE_ACCELERATION if direction.length() > 0.05 else MOVE_DECELERATION
	velocity = velocity.move_toward(target_velocity, acceleration * delta)
	if direction == Vector2.ZERO and velocity.length() < 3.0:
		velocity = Vector2.ZERO
	move_and_slide()

	power_cooldown = maxf(0.0, power_cooldown - delta)
	nearby_cooldown = maxf(0.0, nearby_cooldown - delta)
	power_flash = maxf(0.0, power_flash - delta)
	action_cooldown = maxf(0.0, action_cooldown - delta)

	if Input.is_action_just_pressed("ui_select"):
		toggle_form()
	if Input.is_action_just_pressed("ui_focus_next"):
		use_power()

	_check_npcs()

func _process(delta: float) -> void:
	animation_time += delta
	transform_effect_timer = maxf(0.0, transform_effect_timer - delta)
	hit_reaction_timer = maxf(0.0, hit_reaction_timer - delta)

	var moving := velocity.length() > 10.0
	var target_blend := 1.0 if moving else 0.0

	movement_blend = move_toward(
		movement_blend,
		target_blend,
		delta * 5.0
	)

	coat_sway = sin(animation_time * 8.0) * movement_blend

	if action_timer > 0.0:
		action_timer = maxf(0.0, action_timer - delta)
		if action_timer <= 0.0:
			action_state = ""

	if character_sprite != null:
		character_sprite.flip_h = facing < 0
		var body_bob := absf(sin(animation_time * (11.0 if velocity.length() > WALK_SPEED else 8.5))) * movement_blend
		var coat_sway_amount := sin(animation_time * 8.0) * movement_blend * 1.15
		character_sprite.position = Vector2(coat_sway_amount, -8.0 + body_bob * 1.15)
		character_sprite.scale = Vector2.ONE
		character_sprite.speed_scale = 1.0
		match action_state:
			"jump":
				character_sprite.play("jump")
				character_sprite.speed_scale = 1.15
				var jump_progress := 1.0 - (action_timer / 0.52)
				character_sprite.position.y -= sin(jump_progress * PI) * 18.0
				character_sprite.position.x += sin(jump_progress * PI) * float(facing) * 1.5
				character_sprite.scale = Vector2(1.0, 1.0 + sin(jump_progress * PI) * 0.08)
			"attack":
				character_sprite.play("attack")
				character_sprite.speed_scale = 1.3
				character_sprite.position.x += float(facing) * 5.0
				character_sprite.scale = Vector2(1.04, 0.98)
			"talk":
				character_sprite.play("talk")
				character_sprite.speed_scale = 1.0
				character_sprite.position.y = -8.0 + sin(animation_time * 14.0) * 1.0
			_:
				if velocity.length() < 10.0:
					character_sprite.play("idle")
				elif velocity.length() > WALK_SPEED + 5.0:
					character_sprite.play("run")
				else:
					character_sprite.play("walk")
				character_sprite.speed_scale = lerpf(0.9, 1.35, clampf(velocity.length() / RUN_SPEED, 0.0, 1.0))

		_apply_character_visual_effects()


func _apply_character_visual_effects() -> void:
	if character_sprite == null:
		return

	var tint := Color.WHITE
	if power_flash > 0.0:
		var power_strength := clampf(power_flash / 0.35, 0.0, 1.0)
		var power_color := Color(0.60, 0.72, 1.0) if form == "THE ABYSS" else Color(1.0, 0.88, 0.62)
		tint = tint.lerp(power_color, power_strength * 0.55)

	if transform_effect_timer > 0.0:
		var progress := 1.0 - (transform_effect_timer / 0.62)
		var pulse := sin(progress * PI)
		var form_color := Color(0.52, 0.66, 0.96) if form == "THE ABYSS" else Color(1.0, 0.84, 0.54)
		tint = tint.lerp(form_color, pulse * 0.48)
		var scale_pulse := pulse * 0.055
		character_sprite.scale *= Vector2(1.0 + scale_pulse, 1.0 - scale_pulse * 0.45)

	if hit_reaction_timer > 0.0:
		var hit_progress := 1.0 - (hit_reaction_timer / 0.24)
		var recoil := sin(hit_progress * PI) * 4.0
		character_sprite.position -= facing_direction.normalized() * recoil
		if int(animation_time * 22.0) % 2 == 0:
			tint = tint.lerp(Color(1.0, 0.72, 0.72), 0.55)

	character_sprite.modulate = tint


func perform_jump() -> void:
	# Jump is an independent action and must remain available while movement is held.
	if action_state == "jump":
		return
	action_state = "jump"
	action_timer = 0.52


func perform_attack() -> void:
	if action_timer > 0.0:
		return
	action_state = "attack"
	action_timer = 0.38
	attack_performed.emit()


func play_talk() -> void:
	action_state = "talk"
	action_timer = 0.75


func play_transform() -> void:
	transform_effect_timer = 0.62
	power_flash = maxf(power_flash, 0.35)


func perform_hit_reaction() -> void:
	hit_reaction_timer = 0.24


func toggle_form() -> void:
	if form == "CITIZEN":
		form = "THE ABYSS"
	elif form == "THE ABYSS":
		form = "THE RADIANT"
	else:
		form = "CITIZEN"

	play_transform()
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



func _create_character_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var atlas := load("res://assets/characters/player_gothic_atlas.svg") as Texture2D

	frames.add_animation("idle")
	frames.set_animation_loop("idle", true)
	frames.set_animation_speed("idle", 4.0)
	frames.add_frame("idle", _atlas_frame(atlas, 0, 0))
	frames.add_frame("idle", _atlas_frame(atlas, 0, 0))

	frames.add_animation("walk")
	frames.set_animation_loop("walk", true)
	frames.set_animation_speed("walk", 10.0)
	for frame_index in range(1, 6):
		frames.add_frame("walk", _atlas_frame(atlas, frame_index, 0))

	frames.add_animation("run")
	frames.set_animation_loop("run", true)
	frames.set_animation_speed("run", 14.0)
	for frame_index in [1, 2, 3, 4, 5, 4, 3, 2]:
		frames.add_frame("run", _atlas_frame(atlas, frame_index, 0))

	# Temporary action clips reuse locomotion poses until dedicated action artwork is authored.
	frames.add_animation("jump")
	frames.set_animation_loop("jump", false)
	frames.set_animation_speed("jump", 8.0)
	for frame_index in [2, 3, 4, 3]:
		frames.add_frame("jump", _atlas_frame(atlas, frame_index, 0))

	frames.add_animation("attack")
	frames.set_animation_loop("attack", false)
	frames.set_animation_speed("attack", 14.0)
	for frame_index in [1, 3, 5, 4]:
		frames.add_frame("attack", _atlas_frame(atlas, frame_index, 0))

	frames.add_animation("talk")
	frames.set_animation_loop("talk", true)
	frames.set_animation_speed("talk", 4.0)
	for frame_index in [0, 1, 0, 2]:
		frames.add_frame("talk", _atlas_frame(atlas, frame_index, 0))
	return frames


func _atlas_frame(atlas: Texture2D, column: int, row: int) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = atlas
	frame.region = Rect2(column * 96, row * 96, 96, 96)
	return frame
