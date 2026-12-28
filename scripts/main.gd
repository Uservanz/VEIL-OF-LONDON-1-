
extends Node2D

const PlayerScript = preload("res://scripts/player.gd")

var player: CharacterBody2D
var camera: Camera2D

var npc_positions := [
	Vector2(390, 434),
	Vector2(690, 434),
	Vector2(1040, 434),
	Vector2(1390, 434)
]

var npcs: Array[Node2D] = []
var world_time := 0.0

var status := "CITIZEN"
var notice := "London, 1888 — a city hiding something beneath the fog."
var notice_time := 6.0

var hud_label: Label
var status_label: Label
var day_label: Label

var action_button: Button
var left_button: Button
var right_button: Button
var run_button: Button
var jump_button: Button
var attack_button: Button


func _ready() -> void:
	_build_world()
	_build_player()
	_build_hud()
	_update_hud()


func _build_world() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.name = "StreetFloor"
	floor_body.position = Vector2(850, 454)
	add_child(floor_body)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(2200, 48)
	shape.shape = rect
	floor_body.add_child(shape)

	for x in range(-100, 1900, 240):
		var building := Polygon2D.new()

		building.polygon = PackedVector2Array([
			Vector2(0, 0),
			Vector2(180, 0),
			Vector2(180, randf_range(120, 230)),
			Vector2(0, randf_range(120, 230))
		])

		building.position = Vector2(
			x,
			454 - building.polygon[2].y
		)

		building.color = Color(0.10, 0.12, 0.18)
		add_child(building)

		for wx in range(20, 160, 42):
			for wy in range(25, 170, 48):
				var window := Polygon2D.new()

				window.polygon = PackedVector2Array([
					Vector2(0, 0),
					Vector2(12, 0),
					Vector2(12, 18),
					Vector2(0, 18)
				])

				window.position = building.position + Vector2(wx, wy)
				window.color = Color(0.72, 0.57, 0.30, 0.65) if randf() > 0.3 else Color(0.05, 0.07, 0.12)

				add_child(window)

		var lamp := Polygon2D.new()
		lamp.polygon = PackedVector2Array([
			Vector2(-3, -30),
			Vector2(3, -30),
			Vector2(3, 0),
			Vector2(-3, 0)
		])

		lamp.position = Vector2(x + 205, 425)
		lamp.color = Color(0.35, 0.31, 0.25)
		add_child(lamp)

		var glow := Polygon2D.new()
		glow.polygon = PackedVector2Array([
			Vector2(-8, -38),
			Vector2(8, -38),
			Vector2(8, -22),
			Vector2(-8, -22)
		])

		glow.position = lamp.position + Vector2(0, -12)
		glow.color = Color(1.0, 0.72, 0.32, 0.85)
		add_child(glow)

	for i in range(npc_positions.size()):
		var npc := Node2D.new()
		npc.position = npc_positions[i]
		npc.set_script(preload("res://scripts/npc.gd"))
		add_child(npc)
		npcs.append(npc)


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.position = Vector2(130, 430)
	player.set_script(PlayerScript)

	add_child(player)

	player.npc_nearby.connect(_on_npc_nearby)
	player.form_changed.connect(_on_form_changed)

	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = 0
	camera.limit_right = 1900
	camera.limit_top = 0
	camera.limit_bottom = 540

	player.add_child(camera)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 14)
	panel.custom_minimum_size = Vector2(300, 84)
	layer.add_child(panel)

	var col := VBoxContainer.new()
	panel.add_child(col)

	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 20)
	col.add_child(status_label)

	day_label = Label.new()
	day_label.text = "NIGHTFALL  •  LONDON, 1888"
	col.add_child(day_label)

	hud_label = Label.new()
	hud_label.position = Vector2(16, 108)
	hud_label.add_theme_font_size_override("font_size", 14)
	hud_label.text = notice
	layer.add_child(hud_label)

	left_button = _make_button(
		layer, "◀", Vector2(22, 430), Vector2(76, 76)
	)

	right_button = _make_button(
		layer, "▶", Vector2(108, 430), Vector2(76, 76)
	)

	run_button = _make_button(
		layer, "RUN", Vector2(194, 430), Vector2(76, 76)
	)

	jump_button = _make_button(
		layer, "JUMP", Vector2(735, 430), Vector2(82, 76)
	)

	attack_button = _make_button(
		layer, "POWER", Vector2(825, 430), Vector2(112, 76)
	)

	action_button = _make_button(
		layer, "FORM", Vector2(826, 340), Vector2(110, 64)
	)

	left_button.button_down.connect(
		func(): player.set_touch_move(-1)
	)

	left_button.button_up.connect(
		func(): player.set_touch_move(0)
	)

	right_button.button_down.connect(
		func(): player.set_touch_move(1)
	)

	right_button.button_up.connect(
		func(): player.set_touch_move(0)
	)

	run_button.button_down.connect(
		func(): player.set_touch_sprint(true)
	)

	run_button.button_up.connect(
		func(): player.set_touch_sprint(false)
	)

	jump_button.button_down.connect(
		func(): player.request_jump()
	)

	attack_button.button_down.connect(
		func(): player.use_power()
	)

	action_button.pressed.connect(
		func(): player.toggle_form()
	)


func _make_button(
	parent: Node,
	label_text: String,
	pos: Vector2,
	button_size: Vector2
) -> Button:
	var button := Button.new()

	button.text = label_text
	button.position = pos
	button.size = button_size

	button.add_theme_font_size_override("font_size", 18)
	button.modulate = Color(0.82, 0.88, 1.0, 0.92)

	parent.add_child(button)

	return button


func _on_npc_nearby(message: String) -> void:
	_show_notice(message)


func _on_form_changed(new_form: String) -> void:
	status = new_form
	_update_hud()

	if new_form == "THE ABYSS":
		_show_notice("The shadows answer. Your silhouette is no longer human.")
	elif new_form == "THE RADIANT":
		_show_notice("A pulse of light awakens inside you.")
	else:
		_show_notice("You return to an ordinary human form.")


func _show_notice(message: String) -> void:
	notice = message
	notice_time = 4.0

	if is_instance_valid(hud_label):
		hud_label.text = notice


func _update_hud() -> void:
	if is_instance_valid(status_label):
		status_label.text = "IDENTITY: " + status


func _process(delta: float) -> void:
	world_time += delta
	notice_time -= delta

	if notice_time <= 0 and is_instance_valid(hud_label):
		hud_label.text = "Explore freely • FORM changes your nature • POWER uses your ability"

	if is_instance_valid(day_label):
		day_label.text = (
			"NIGHTFALL" if sin(world_time * 0.08) < 0.2 else "LATE EVENING"
		) + "  •  LONDON, 1888"

	queue_redraw()


func _draw() -> void:
	for i in range(5):
		var y := 300.0 + i * 34.0 + sin(world_time * 0.25 + i) * 7.0

		draw_rect(
			Rect2(
				Vector2(fmod(world_time * 12 + i * 220, 2100) - 150, y),
				Vector2(260, 12)
			),
			Color(0.65, 0.72, 0.84, 0.035),
			true
		)
