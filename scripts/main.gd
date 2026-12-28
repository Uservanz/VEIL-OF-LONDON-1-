
extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const NPCScript = preload("res://scripts/npc.gd")

const WORLD_WIDTH := 2200.0
const FLOOR_Y := 454.0
const WITNESS_RADIUS := 300.0
const GUARD_RADIUS := 420.0
const ARREST_RADIUS := 48.0
const ARREST_DURATION := 7.0

var player: CharacterBody2D
var npcs: Array[Node2D] = []
var lamp_positions: Array[Vector2] = []

var world_time := 0.0
var notice_time := 6.0

var status := "CITIZEN"
var reputation := 0

var wanted_score := 0
var wanted_level := "NOT WANTED"
var crime_witnesses := 0
var reported_crimes := 0

var is_arrested := false
var arrest_timer := 0.0

var hud_label: Label
var status_label: Label
var reputation_label: Label
var day_label: Label
var wanted_label: Label
var arrest_label: Label

var npc_names := [
	"Thomas Blackwood",
	"Arthur Whitmore",
	"Edmund Graves",
	"William Ashford"
]

var npc_jobs := [
	"WORKER",
	"MERCHANT",
	"GUARD",
	"DOCTOR"
]


func _ready() -> void:
	randomize()
	_build_world()
	_build_player()
	_build_hud()


func _build_world() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(WORLD_WIDTH / 2.0, FLOOR_Y + 18.0)
	add_child(floor_body)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(WORLD_WIDTH, 48.0)
	collision.shape = shape
	floor_body.add_child(collision)

	for x in range(-100, 2300, 240):
		_build_building(float(x))

	_add_rect(Vector2(0, FLOOR_Y), Vector2(WORLD_WIDTH, 110), Color("#191B25"))
	_add_rect(Vector2(0, FLOOR_Y), Vector2(WORLD_WIDTH, 8), Color("#393743"))

	for x in range(0, 2300, 42):
		_add_rect(
			Vector2(float(x), 445.0 + randf_range(0.0, 5.0)),
			Vector2(28, 4),
			Color("#343440")
		)

	var npc_positions := [
		Vector2(390, FLOOR_Y),
		Vector2(690, FLOOR_Y),
		Vector2(1040, FLOOR_Y),
		Vector2(1390, FLOOR_Y)
	]

	for i in range(npc_positions.size()):
		var npc := Node2D.new()
		npc.name = "NPC_" + str(i + 1)
		npc.position = npc_positions[i]
		npc.set_script(NPCScript)
		add_child(npc)

		npc.set("npc_name", npc_names[i])
		npc.call("set_occupation", npc_jobs[i])

		npc.connect("dialogue_requested", _on_npc_dialogue)
		npc.connect("crime_reported", _on_citizen_crime_reported)

		npcs.append(npc)


func _build_building(x: float) -> void:
	var height := randf_range(145.0, 225.0)
	var width := 180.0
	var top := FLOOR_Y - height

	_add_rect(Vector2(x, top), Vector2(width, height), Color("#171A25"))

	var roof := Polygon2D.new()
	roof.polygon = PackedVector2Array([
		Vector2(-10, 0),
		Vector2(30, -22),
		Vector2(80, -22),
		Vector2(110, -38),
		Vector2(145, -22),
		Vector2(190, 0)
	])
	roof.position = Vector2(x, top)
	roof.color = Color("#10121B")
	add_child(roof)

	_add_rect(Vector2(x + 5, top + 8), Vector2(width - 10, 4), Color("#393442"))

	for wx in range(20, 160, 42):
		for wy in range(25, int(height) - 25, 48):
			var window_color := Color("#C18A43", 0.75)

			if randf() > 0.65:
				window_color = Color("#080C16")

			_add_rect(Vector2(x + wx, top + wy), Vector2(13, 20), window_color)
			_add_rect(Vector2(x + wx + 5, top + wy), Vector2(2, 20), Color("#27232B"))
			_add_rect(Vector2(x + wx, top + wy + 9), Vector2(13, 2), Color("#27232B"))

	_add_rect(Vector2(x + 75, FLOOR_Y - 42), Vector2(25, 42), Color("#090B12"))
	_add_rect(Vector2(x + 77, FLOOR_Y - 40), Vector2(21, 38), Color("#30242B"))

	var lamp_x := x + 205.0
	var lamp_pos := Vector2(lamp_x, FLOOR_Y - 29.0)
	lamp_positions.append(lamp_pos)

	_add_rect(Vector2(lamp_x - 2, FLOOR_Y - 59), Vector2(4, 30), Color("#51483C"))
	_add_rect(Vector2(lamp_x - 9, FLOOR_Y - 69), Vector2(18, 12), Color("#26232A"))
	_add_rect(Vector2(lamp_x - 6, FLOOR_Y - 66), Vector2(12, 7), Color("#E8AD55"))
	_add_rect(Vector2(lamp_x - 11, FLOOR_Y - 71), Vector2(22, 3), Color("#62513B"))


func _add_rect(pos: Vector2, size: Vector2, color: Color) -> void:
	var polygon := Polygon2D.new()
	polygon.polygon = PackedVector2Array([
		Vector2.ZERO,
		Vector2(size.x, 0),
		size,
		Vector2(0, size.y)
	])
	polygon.position = pos
	polygon.color = color
	add_child(polygon)


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.position = Vector2(130, FLOOR_Y)
	player.set_script(PlayerScript)
	add_child(player)

	player.npc_nearby.connect(_on_npc_nearby)
	player.form_changed.connect(_on_form_changed)
	player.action_performed.connect(_on_player_action)
	player.reputation_changed.connect(_on_reputation_changed)

	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = 0
	camera.limit_right = int(WORLD_WIDTH)
	camera.limit_top = 0
	camera.limit_bottom = 540
	player.add_child(camera)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 14)
	panel.custom_minimum_size = Vector2(300, 175)
	layer.add_child(panel)

	var col := VBoxContainer.new()
	panel.add_child(col)

	status_label = Label.new()
	status_label.text = "IDENTITY: " + status
	status_label.add_theme_font_size_override("font_size", 20)
	col.add_child(status_label)

	reputation_label = Label.new()
	reputation_label.text = "REPUTATION: 0"
	col.add_child(reputation_label)

	wanted_label = Label.new()
	wanted_label.text = "WANTED: NOT WANTED"
	col.add_child(wanted_label)

	arrest_label = Label.new()
	arrest_label.text = "STATUS: FREE"
	col.add_child(arrest_label)

	day_label = Label.new()
	day_label.text = "NIGHTFALL • LONDON, 1888"
	col.add_child(day_label)

	hud_label = Label.new()
	hud_label.position = Vector2(16, 195)
	hud_label.text = "London, 1888 — a city hiding something beneath the fog."
	layer.add_child(hud_label)

	var left := _make_button(layer, "◀", Vector2(22, 430), Vector2(76, 76))
	var right := _make_button(layer, "▶", Vector2(108, 430), Vector2(76, 76))
	var jump := _make_button(layer, "JUMP", Vector2(735, 430), Vector2(82, 76))
	var power := _make_button(layer, "POWER", Vector2(825, 430), Vector2(112, 76))
	var form := _make_button(layer, "FORM", Vector2(826, 340), Vector2(110, 64))
	var talk := _make_button(layer, "TALK", Vector2(700, 340), Vector2(110, 64))
	var help := _make_button(layer, "HELP", Vector2(460, 340), Vector2(105, 64))
	var crime := _make_button(layer, "CRIME", Vector2(575, 340), Vector2(110, 64))

	left.button_down.connect(func(): _player_move(-1))
	left.button_up.connect(func(): _player_move(0))
	right.button_down.connect(func(): _player_move(1))
	right.button_up.connect(func(): _player_move(0))

	jump.pressed.connect(func(): _player_jump())
	power.pressed.connect(func(): _player_power())
	form.pressed.connect(func(): _player_form())
	talk.pressed.connect(_talk_to_nearest_npc)
	help.pressed.connect(func(): _player_help())
	crime.pressed.connect(func(): _player_crime())


func _make_button(parent: Node, label_text: String, pos: Vector2, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = label_text
	button.position = pos
	button.size = button_size
	button.add_theme_font_size_override("font_size", 18)
	button.modulate = Color(0.82, 0.88, 1.0, 0.92)
	parent.add_child(button)
	return button


func _player_move(direction: int) -> void:
	if not is_arrested:
		player.set_touch_move(direction)


func _player_jump() -> void:
	if not is_arrested:
		player.request_jump()


func _player_power() -> void:
	if not is_arrested:
		player.use_power()


func _player_form() -> void:
	if not is_arrested:
		player.toggle_form()


func _player_help() -> void:
	if not is_arrested:
		player.perform_help_action()


func _player_crime() -> void:
	if not is_arrested:
		player.perform_crime_action()


func _talk_to_nearest_npc() -> void:
	if is_arrested:
		return

	var nearest: Node2D = null
	var nearest_distance := 90.0

	for npc in npcs:
		if not is_instance_valid(npc):
			continue

		var distance := player.global_position.distance_to(npc.global_position)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest = npc

	if nearest != null:
		nearest.call("interact")
	else:
		_show_notice("There is nobody nearby.")


func _on_npc_dialogue(character_name: String, dialogue: String) -> void:
	_show_notice(character_name + ": " + dialogue)


func _on_npc_nearby(message: String) -> void:
	_show_notice(message)


func _on_form_changed(new_form: String) -> void:
	if is_arrested:
		return

	for npc in npcs:
		if is_instance_valid(npc):
			if player.global_position.distance_to(npc.global_position) < 260.0:
				npc.call("react_to_player", new_form)

	if new_form == "THE ABYSS":
		_show_notice("The shadows answer your call.")
	elif new_form == "THE RADIANT":
		_show_notice("Radiant light awakens inside you.")
	else:
		_show_notice("You return to your ordinary form.")


func _on_player_action(action: String) -> void:
	if is_arrested:
		return

	var witnesses := 0
	var guards_alerted := 0
	var nearest_target: Node2D = null
	var nearest_distance := 100.0

	for npc in npcs:
		if not is_instance_valid(npc):
			continue

		var distance := player.global_position.distance_to(npc.global_position)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_target = npc

	for npc in npcs:
		if not is_instance_valid(npc):
			continue

		var distance := player.global_position.distance_to(npc.global_position)
		var is_guard := npc.get("occupation") == "GUARD"

		if action == "CRIME" and is_guard and distance <= GUARD_RADIUS:
			npc.call("alert_guard", player)
			guards_alerted += 1

		if npc == nearest_target:
			continue

		if distance <= WITNESS_RADIUS:
			npc.call("react_to_action", action)
			witnesses += 1

	crime_witnesses = witnesses

	if action == "CRIME":
		if guards_alerted > 0:
			_increase_wanted(25 * guards_alerted)
			_show_notice("A GUARD HAS WITNESSED YOUR CRIME!")
		elif witnesses > 0:
			_show_notice("Citizens witnessed your actions. They may report you.")
		else:
			_show_notice("No one witnessed your crime.")

	elif action == "HELP":
		_show_notice("Nearby citizens witnessed your kindness.")

	print("PLAYER ACTION: ", action)
	print("WITNESSES: ", witnesses)
	print("GUARDS ALERTED: ", guards_alerted)


func _on_citizen_crime_reported(reporter_name: String) -> void:
	if is_arrested:
		return

	reported_crimes += 1
	_increase_wanted(15)

	_show_notice(reporter_name + " reported your crime to the authorities!")

	print("CRIME REPORTED BY: ", reporter_name)

	var nearest_guard: Node2D = null
	var nearest_distance := GUARD_RADIUS

	for npc in npcs:
		if not is_instance_valid(npc):
			continue

		if npc.get("occupation") != "GUARD":
			continue

		var distance := player.global_position.distance_to(npc.global_position)

		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_guard = npc

	if nearest_guard != null:
		nearest_guard.call("alert_guard", player)
		_show_notice("THE AUTHORITIES ARE COMING! YOU ARE WANTED!")


func _increase_wanted(amount: int) -> void:
	wanted_score = clampi(wanted_score + amount, 0, 100)
	_update_wanted_level()


func _update_wanted_level() -> void:
	if wanted_score >= 75:
		wanted_level = "HIGHLY WANTED"
	elif wanted_score >= 45:
		wanted_level = "WANTED"
	elif wanted_score >= 15:
		wanted_level = "SUSPECTED"
	else:
		wanted_level = "NOT WANTED"

	if is_instance_valid(wanted_label):
		wanted_label.text = "WANTED: " + wanted_level


func _check_guard_arrest() -> void:
	if is_arrested or wanted_score < 15:
		return

	for npc in npcs:
		if not is_instance_valid(npc):
			continue

		if npc.get("occupation") != "GUARD":
			continue

		var distance := player.global_position.distance_to(npc.global_position)

		if distance <= ARREST_RADIUS:
			_begin_arrest()
			return


func _begin_arrest() -> void:
	if is_arrested:
		return

	is_arrested = true
	arrest_timer = ARREST_DURATION

	player.velocity = Vector2.ZERO
	player.set_touch_move(0)
	player.set_physics_process(false)
	player.set_process(false)

	arrest_label.text = "STATUS: ARRESTED"
	_show_notice("YOU HAVE BEEN ARRESTED! Await your release.")

	print("PLAYER ARRESTED")


func _finish_arrest() -> void:
	is_arrested = false
	arrest_timer = 0.0

	wanted_score = maxi(0, wanted_score - 30)
	_update_wanted_level()

	player.set_process(true)
	player.set_physics_process(true)
	player.velocity = Vector2.ZERO
	player.set_touch_move(0)

	arrest_label.text = "STATUS: FREE"
	_show_notice("Your sentence is over. You are free to continue.")

	print("PLAYER RELEASED")


func _on_reputation_changed(score: int) -> void:
	reputation = score

	if reputation >= 50:
		status = "HERO"
	elif reputation <= -50:
		status = "VILLAIN"
	else:
		status = "CITIZEN"

	status_label.text = "IDENTITY: " + status
	reputation_label.text = "REPUTATION: " + str(reputation)

	if status == "HERO":
		_show_notice("Your actions have revealed the path of a HERO.")
	elif status == "VILLAIN":
		_show_notice("Your actions have revealed the path of a VILLAIN.")
	else:
		_show_notice("Your reputation has changed: " + str(reputation))


func _show_notice(message: String) -> void:
	hud_label.text = message
	notice_time = 4.0


func _process(delta: float) -> void:
	world_time += delta

	if is_arrested:
		arrest_timer -= delta
		arrest_label.text = "STATUS: ARRESTED (" + str(ceili(arrest_timer)) + "s)"

		if arrest_timer <= 0.0:
			_finish_arrest()

	else:
		_check_guard_arrest()

	if notice_time > 0.0:
		notice_time -= delta
	elif not is_arrested:
		hud_label.text = "Explore freely • HELP citizens • TALK to meet people"

	if sin(world_time * 0.08) >= 0.2:
		day_label.text = "LATE EVENING • LONDON, 1888"
	else:
		day_label.text = "NIGHTFALL • LONDON, 1888"

	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 2300, 540), Color("#090D19"))

	draw_circle(Vector2(1550, 85), 34, Color("#D9D5C5", 0.85))
	draw_circle(Vector2(1562, 76), 31, Color("#090D19"))

	for i in range(35):
		var sx := float((i * 137) % 1900)
		var sy := float((i * 71) % 240)
		draw_circle(Vector2(sx, sy), 1.2, Color(0.8, 0.83, 0.9, 0.45))

	for i in range(lamp_positions.size()):
		var lamp := lamp_positions[i]
		var flicker := 0.85 + sin(world_time * 8.0 + i) * 0.08

		draw_circle(
			lamp + Vector2(0, -35),
			31.0 * flicker,
			Color(1.0, 0.65, 0.25, 0.07)
		)

		draw_circle(
			lamp + Vector2(0, -35),
			15.0 * flicker,
			Color(1.0, 0.72, 0.38, 0.10)
		)

	for i in range(100):
		var rx := fposmod(float(i * 83) + world_time * 150.0, 2300.0)
		var ry := fposmod(float(i * 47) + world_time * 240.0, 540.0)

		draw_line(
			Vector2(rx, ry),
			Vector2(rx - 5, ry + 13),
			Color(0.58, 0.67, 0.82, 0.20),
			1.0
		)

	for i in range(8):
		var y := 310.0 + float(i) * 23.0
		var drift := fposmod(world_time * (12.0 + i) + i * 250.0, 2500.0)

		draw_rect(
			Rect2(Vector2(drift - 300.0, y + sin(world_time + i) * 5.0), Vector2(340, 15)),
			Color(0.68, 0.74, 0.86, 0.055)
		)
