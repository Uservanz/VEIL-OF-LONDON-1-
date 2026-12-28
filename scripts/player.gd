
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
var character_sprite: AnimatedSprite2D


func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()

	shape.size = Vector2(22, 42)
	collision.shape = shape
	collision.position = Vector2(0, -21)

	add_child(collision)

	character_sprite = AnimatedSprite2D.new()
	character_sprite.name = "CharacterSprite"
	character_sprite.position = Vector2(0, -45)
	character_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	character_sprite.sprite_frames = _create_character_frames()
	add_child(character_sprite)
	character_sprite.play("idle")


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

	if character_sprite != null:
		character_sprite.flip_h = facing < 0
		if absf(velocity.x) < 10.0:
			character_sprite.play("idle")
		elif absf(velocity.x) > WALK_SPEED + 5.0:
			character_sprite.play("run")
		else:
			character_sprite.play("walk")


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



func _create_character_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var atlas := load("res://assets/characters/player_outcast.svg") as Texture2D

	frames.add_animation("idle")
	frames.set_animation_loop("idle", true)
	frames.add_frame("idle", _atlas_frame(atlas, 0))

	frames.add_animation("walk")
	frames.set_animation_loop("walk", true)
	frames.set_animation_speed("walk", 8.0)
	for frame_index in range(1, 5):
		frames.add_frame("walk", _atlas_frame(atlas, frame_index))

	frames.add_animation("run")
	frames.set_animation_loop("run", true)
	frames.set_animation_speed("run", 11.0)
	frames.add_frame("run", _atlas_frame(atlas, 4))
	frames.add_frame("run", _atlas_frame(atlas, 5))
	return frames


func _atlas_frame(atlas: Texture2D, frame_index: int) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = atlas
	frame.region = Rect2(frame_index * 96, 0, 96, 96)
	return frame
