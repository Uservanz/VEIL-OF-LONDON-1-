
extends Node2D

class VirtualJoystick extends Control:
	signal direction_changed(direction: Vector2)
	var active_touch := -1
	var center := Vector2(92, 92)
	var knob := Vector2(92, 92)
	var radius := 66.0

	func _ready() -> void:
		custom_minimum_size = Vector2(184, 184)
		size = Vector2(184, 184)
		mouse_filter = Control.MOUSE_FILTER_STOP
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and active_touch == -1:
				active_touch = event.index
				_update_stick(event.position)
			elif not event.pressed and event.index == active_touch:
				active_touch = -1
				_reset_stick()
			accept_event()
		elif event is InputEventScreenDrag and event.index == active_touch:
			_update_stick(event.position)
			accept_event()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and active_touch == -1:
				active_touch = -2
				_update_stick(event.position)
			elif not event.pressed and active_touch == -2:
				active_touch = -1
				_reset_stick()
			accept_event()
		elif event is InputEventMouseMotion and active_touch == -2:
			_update_stick(event.position)
			accept_event()

	func _reset_stick() -> void:
		knob = center
		direction_changed.emit(Vector2.ZERO)
		queue_redraw()

	func _update_stick(point: Vector2) -> void:
		var offset := point - center
		if offset.length() > radius:
			offset = offset.normalized() * radius
		knob = center + offset
		var direction := offset / radius
		if direction.length() < 0.16:
			direction = Vector2.ZERO
		direction_changed.emit(direction)
		queue_redraw()

	func _draw() -> void:
		draw_circle(center, radius + 8.0, Color(0.025, 0.035, 0.055, 0.78))
		draw_arc(center, radius + 7.0, 0.0, TAU, 48, Color("#8D7657"), 3.0, false)
		draw_circle(center, radius - 5.0, Color(0.11, 0.13, 0.18, 0.72))
		draw_circle(knob, 29.0, Color("#C8AE83"))
		draw_arc(knob, 29.0, 0.0, TAU, 32, Color("#F0D7AC"), 3.0, false)
		draw_circle(knob, 20.0, Color("#39333A"))


class WorldMapPanel extends Control:
	signal close_requested
	var player_world_position := Vector2.ZERO
	var district_data: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch and event.pressed:
			close_requested.emit()
			accept_event()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			close_requested.emit()
			accept_event()

	func set_player_position(world_position: Vector2) -> void:
		player_world_position = world_position
		queue_redraw()

	func _draw() -> void:
		var viewport_size := size
		if viewport_size.x < 100.0 or viewport_size.y < 100.0:
			return
		draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.015, 0.02, 0.035, 0.88))
		var panel_size := Vector2(minf(viewport_size.x - 28.0, 760.0), minf(viewport_size.y - 36.0, 520.0))
		var panel_rect := Rect2((viewport_size - panel_size) * 0.5, panel_size)
		draw_rect(panel_rect, Color("#111722"))
		draw_rect(panel_rect, Color("#A58A63"), false, 2.0)
		var font := ThemeDB.fallback_font
		var title_position := panel_rect.position + Vector2(22, 34)
		draw_string(font, title_position, "LONDON 1888  /  CITY MAP", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#E6C99A"))
		draw_string(font, title_position + Vector2(0, 25), "DISTRICTS • CURRENT POSITION", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#AEB9C8"))
		var map_rect := Rect2(panel_rect.position + Vector2(22, 76), panel_rect.size - Vector2(44, 112))
		var scale_x := map_rect.size.x / 12000.0
		var scale_y := map_rect.size.y / 2600.0
		for district in district_data:
			var bounds: Rect2 = district["bounds"]
			var district_rect := Rect2(
				map_rect.position + Vector2(bounds.position.x * scale_x, bounds.position.y * scale_y),
				Vector2(bounds.size.x * scale_x, bounds.size.y * scale_y)
			)
			draw_rect(district_rect, Color("#303744"))
			draw_rect(district_rect, Color("#8D7657"), false, 1.0)
			var district_name := str(district["name"])
			var label_size := font.get_string_size(district_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
			if district_rect.size.x > label_size.x + 8.0 and district_rect.size.y > 15.0:
				draw_string(font, district_rect.position + Vector2(4, minf(16.0, district_rect.size.y - 3.0)), district_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#D6D0C4"))
		var marker := map_rect.position + Vector2(player_world_position.x * scale_x, player_world_position.y * scale_y)
		draw_circle(marker, 7.0, Color("#F4C879"))
		draw_arc(marker, 11.0, 0.0, TAU, 32, Color("#FFF1D5"), 2.0)
		draw_string(font, panel_rect.position + Vector2(22, panel_rect.size.y - 24), "GOLD MARKER  •  YOUR LOCATION     |     MAP IS FOR ORIENTATION", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#C7B99E"))


func _update_day_night() -> void:
	var cycle_elapsed := fposmod(world_time + DAY_START_OFFSET_SECONDS, DAY_CYCLE_SECONDS)
	var clock_minutes: float

	if cycle_elapsed < DAY_DURATION_SECONDS:
		clock_minutes = float(DAY_START_MINUTES) + (cycle_elapsed / DAY_DURATION_SECONDS) * 720.0
	else:
		clock_minutes = float(DAY_END_MINUTES) + ((cycle_elapsed - DAY_DURATION_SECONDS) / NIGHT_DURATION_SECONDS) * 720.0

	clock_minutes = fposmod(clock_minutes, 1440.0)
	var hour := int(floor(clock_minutes / 60.0))
	var minute := int(floor(fposmod(clock_minutes, 60.0)))
	var is_day := cycle_elapsed < DAY_DURATION_SECONDS
	var city_hour := float(hour) + float(minute) / 60.0
	for npc in npcs:
		if is_instance_valid(npc) and npc.has_method("set_city_time"):
			npc.call("set_city_time", city_hour, is_day)

	if cycle_elapsed < DAY_DURATION_SECONDS - LIGHT_TRANSITION_SECONDS:
		night_strength = 0.0
	elif cycle_elapsed < DAY_DURATION_SECONDS:
		night_strength = smoothstep(
			DAY_DURATION_SECONDS - LIGHT_TRANSITION_SECONDS,
			DAY_DURATION_SECONDS,
			cycle_elapsed
		)
	elif cycle_elapsed < DAY_DURATION_SECONDS + LIGHT_TRANSITION_SECONDS:
		night_strength = 1.0
	elif cycle_elapsed > DAY_CYCLE_SECONDS - LIGHT_TRANSITION_SECONDS:
		night_strength = 1.0 - smoothstep(
			DAY_CYCLE_SECONDS - LIGHT_TRANSITION_SECONDS,
			DAY_CYCLE_SECONDS,
			cycle_elapsed
		)
	else:
		night_strength = 1.0

	if is_instance_valid(world_modulate):
		world_modulate.color = Color.WHITE.lerp(Color(0.58, 0.64, 0.78), night_strength)

	var period := "DAY"
	if hour >= 17 and hour < 19:
		period = "DUSK" if hour < 18 else "NIGHT"
	elif hour >= 5 and hour < 7:
		period = "DAWN" if hour < 6 else "DAY"
	elif not is_day:
		period = "NIGHT"

	var clock_text := "%02d:%02d" % [hour, minute]
	day_label.text = "%s • %s • %s" % [period, clock_text, weather_state]
	day_label.add_theme_color_override(
		"font_color",
		Color("#E9C27C").lerp(Color("#AFC3E0"), night_strength)
	)


const WorldLayout = preload("res://scripts/world_layout.gd")
const PlayerScript = preload("res://scripts/player.gd")
const NPCScript = preload("res://scripts/npc.gd")

const WORLD_WIDTH := WorldLayout.WORLD_WIDTH
const WORLD_HEIGHT := WorldLayout.WORLD_HEIGHT
const FLOOR_Y := 454.0

const WITNESS_RADIUS := 300.0
const GUARD_RADIUS := 420.0
const ARREST_RADIUS := 48.0

const JAIL_SENTENCE := 15.0
const JAIL_CELL_POSITION := Vector2(1900, FLOOR_Y)
const CITY_RETURN_POSITION := WorldLayout.PLAYER_START

var player: CharacterBody2D
var npcs: Array[Node2D] = []
var discovered_clues: Array[String] = []
var lamp_positions: Array[Vector2] = []
var building_interior := false

var world_time := 0.0
var save_timer := 0.0
const SAVE_INTERVAL_SECONDS := 20.0
const SAVE_VERSION := 2
const SAVE_PATH := "user://veil_of_london_save.cfg"
const SAVE_BACKUP_PATH := "user://veil_of_london_save.backup.cfg"
var notice_time := 6.0

# A complete in-game day lasts 20 real minutes:
# 06:00-18:00 daylight (12 minutes), 18:00-06:00 night (8 minutes).
const DAY_DURATION_SECONDS := 720.0
const NIGHT_DURATION_SECONDS := 480.0
const DAY_CYCLE_SECONDS := DAY_DURATION_SECONDS + NIGHT_DURATION_SECONDS
const DAY_START_MINUTES := 6 * 60
const DAY_END_MINUTES := 18 * 60
const DAY_START_OFFSET_SECONDS := 120.0 # Begin at 08:00.
const LIGHT_TRANSITION_SECONDS := 60.0
const WEATHER_CYCLE_SECONDS := 900.0
const WORLD_EVENT_CYCLE_SECONDS := 960.0
const WORLD_EVENT_PHASE_SECONDS := 240.0
var weather_state := "CLEAR"
var world_event_state := "QUIET_STREETS"
var night_strength := 0.0
var world_modulate: CanvasModulate

var status := "CITIZEN"
var reputation := 0

var wanted_score := 0
var wanted_level := "NOT WANTED"
var crime_witnesses := 0
var reported_crimes := 0

var is_arrested := false
var arrest_timer := 0.0
var saved_city_position := Vector2.ZERO

var escape_button: Button
var escape_progress := 0
var escape_alert_timer := 0.0
var escape_guard_alert := false

var interior_button: Button
var is_inside_interior := false
var saved_exterior_position := Vector2(470, FLOOR_Y)
const HOUSE_DOOR_POSITION := Vector2(470, FLOOR_Y)
const INTERIOR_ENTRY_POSITION := Vector2(6460, FLOOR_Y)

var hud_label: Label
var joystick: VirtualJoystick
var status_label: Label
var reputation_label: Label
var day_label: Label
var world_event_label: Label
var district_label: Label
var world_map: WorldMapPanel
var map_button: Button
var jump_button: Button
var current_district_name := ""
var wanted_label: Label
var arrest_label: Label

var jail_guard: Node2D



func _ready() -> void:
	y_sort_enabled = true
	# Build the HUD first so a later world-startup error cannot leave a blank screen.
	_build_hud()
	_build_background()
	world_modulate = CanvasModulate.new()
	world_modulate.name = "DayNightWorldLighting"
	world_modulate.color = Color.WHITE
	add_child(world_modulate)
	_build_world()
	_build_jail()
	_build_interior()
	_build_player()
	_load_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_save_game()


func _load_game() -> void:
	var config := ConfigFile.new()
	var load_error := config.load(SAVE_PATH)
	var saved_version := int(config.get_value("meta", "version", 1)) if load_error == OK else 0
	var primary_is_usable := load_error == OK and saved_version >= 1 and saved_version <= SAVE_VERSION

	if not primary_is_usable:
		var backup_config := ConfigFile.new()
		var backup_error := backup_config.load(SAVE_BACKUP_PATH)
		var backup_version := int(backup_config.get_value("meta", "version", 1)) if backup_error == OK else 0
		if backup_error != OK or backup_version < 1 or backup_version > SAVE_VERSION:
			if load_error == OK:
				push_warning("Unsupported VEIL OF LONDON save version: " + str(saved_version))
			return
		config = backup_config
		saved_version = backup_version
		push_warning("Primary save unavailable. Restored the last valid backup.")

	# Saves created before versioning remain compatible as version 1.

	world_time = maxf(0.0, float(config.get_value("world", "time", 0.0)))
	var saved_position: Variant = config.get_value("player", "position", CITY_RETURN_POSITION)
	if saved_position is Vector2:
		var candidate: Vector2 = saved_position
		if candidate.x >= 32.0 and candidate.x <= WORLD_WIDTH - 32.0 and candidate.y >= 32.0 and candidate.y <= WORLD_HEIGHT - 32.0:
			player.global_position = candidate

	var saved_form := str(config.get_value("player", "form", "CITIZEN"))
	if saved_form in ["CITIZEN", "THE ABYSS", "THE RADIANT"]:
		player.set("form", saved_form)
	var saved_reputation := clampi(int(config.get_value("player", "reputation", 0)), -100, 100)
	player.set("reputation_score", saved_reputation)
	reputation = saved_reputation
	if reputation >= 50:
		status = "HERO"
	elif reputation <= -50:
		status = "VILLAIN"
	else:
		status = "CITIZEN"

	var saved_clues: Variant = config.get_value("progress", "clues", [])
	discovered_clues.clear()
	if saved_clues is Array:
		for clue in saved_clues:
			if clue is String and not discovered_clues.has(clue):
				discovered_clues.append(clue)

	var saved_npc_memory: Variant = config.get_value("progress", "npc_memory", {})
	if saved_npc_memory is Dictionary:
		for npc in npcs:
			if not is_instance_valid(npc):
				continue
			var character_id := str(npc.get_meta("unique_character_id", npc.name))
			var memory: Variant = saved_npc_memory.get(character_id, {})
			if not memory is Dictionary:
				continue
			npc.set("trust", clampf(float(memory.get("trust", 0.0)), 0.0, 100.0))
			npc.set("fear", clampf(float(memory.get("fear", 0.0)), 0.0, 100.0))
			npc.set("help_count", maxi(0, int(memory.get("help_count", 0))))
			npc.set("crime_count", maxi(0, int(memory.get("crime_count", 0))))
			npc.set("talk_count", maxi(0, int(memory.get("talk_count", 0))))
			npc.set("has_seen_crime", bool(memory.get("has_seen_crime", false)))
			npc.set("has_reported_crime", bool(memory.get("has_reported_crime", false)))
			var report_delay := maxf(0.0, float(npc.get("report_delay")))
			npc.set("report_timer", clampf(float(memory.get("report_timer", 0.0)), 0.0, report_delay))
			npc.call("update_mood")

	# Restore the current play session, including locations that use temporary player states.
	is_inside_interior = bool(config.get_value("session", "is_inside_interior", false))
	var saved_exterior: Variant = config.get_value("session", "saved_exterior_position", HOUSE_DOOR_POSITION)
	if saved_exterior is Vector2:
		var exterior_position: Vector2 = saved_exterior
		if exterior_position.x >= 32.0 and exterior_position.x <= WORLD_WIDTH - 32.0 and exterior_position.y >= 32.0 and exterior_position.y <= WORLD_HEIGHT - 32.0:
			saved_exterior_position = exterior_position
	else:
		saved_exterior_position = HOUSE_DOOR_POSITION

	is_arrested = bool(config.get_value("session", "is_arrested", false))
	if is_arrested:
		var saved_city: Variant = config.get_value("session", "saved_city_position", CITY_RETURN_POSITION)
		if saved_city is Vector2:
			var city_position: Vector2 = saved_city
			if city_position.x >= 32.0 and city_position.x <= WORLD_WIDTH - 32.0 and city_position.y >= 32.0 and city_position.y <= WORLD_HEIGHT - 32.0:
				saved_city_position = city_position
			else:
				saved_city_position = CITY_RETURN_POSITION
		else:
			saved_city_position = CITY_RETURN_POSITION
		arrest_timer = clampf(float(config.get_value("session", "arrest_timer", JAIL_SENTENCE)), 0.1, JAIL_SENTENCE * 8.0)
		escape_progress = clampi(int(config.get_value("session", "escape_progress", 0)), 0, 3)
		player.global_position = JAIL_CELL_POSITION
		player.velocity = Vector2.ZERO
		player.set_physics_process(false)
		player.set_process(false)
		escape_button.visible = true
		arrest_label.text = "STATUS: IN PRISON"
	else:
		arrest_timer = 0.0
		escape_progress = 0
		escape_button.visible = false

	wanted_score = clampi(int(config.get_value("world", "wanted_score", 0)), 0, 100)
	_update_wanted_level()
	status_label.text = "IDENTITY: " + status
	reputation_label.text = "REPUTATION: " + str(reputation)
	_show_notice("Saved progress restored. Clues: " + str(discovered_clues.size()) + "/6")


func _save_game() -> void:
	if not is_instance_valid(player):
		return
	var config := ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	config.set_value("world", "time", world_time)
	config.set_value("world", "wanted_score", wanted_score)
	config.set_value("player", "position", player.global_position)
	config.set_value("player", "form", str(player.get("form")))
	config.set_value("player", "reputation", int(player.get("reputation_score")))
	config.set_value("progress", "clues", discovered_clues)
	var npc_memory: Dictionary = {}
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		var character_id := str(npc.get_meta("unique_character_id", npc.name))
		npc_memory[character_id] = {
			"trust": float(npc.get("trust")),
			"fear": float(npc.get("fear")),
			"help_count": int(npc.get("help_count")),
			"crime_count": int(npc.get("crime_count")),
			"talk_count": int(npc.get("talk_count")),
			"has_seen_crime": bool(npc.get("has_seen_crime")),
			"has_reported_crime": bool(npc.get("has_reported_crime")),
			"report_timer": maxf(0.0, float(npc.get("report_timer")))
		}
	config.set_value("progress", "npc_memory", npc_memory)
	config.set_value("session", "is_arrested", is_arrested)
	config.set_value("session", "arrest_timer", maxf(0.0, arrest_timer))
	config.set_value("session", "saved_city_position", saved_city_position)
	config.set_value("session", "escape_progress", escape_progress)
	config.set_value("session", "is_inside_interior", is_inside_interior)
	config.set_value("session", "saved_exterior_position", saved_exterior_position)
	# Preserve the previous save only when it can be parsed and its schema is supported.
	var previous_config := ConfigFile.new()
	if previous_config.load(SAVE_PATH) == OK:
		var previous_version := int(previous_config.get_value("meta", "version", 1))
		if previous_version >= 1 and previous_version <= SAVE_VERSION:
			var backup_error := DirAccess.copy_absolute(
				ProjectSettings.globalize_path(SAVE_PATH),
				ProjectSettings.globalize_path(SAVE_BACKUP_PATH)
			)
			if backup_error != OK:
				push_warning("Could not create VEIL OF LONDON save backup: " + str(backup_error))

	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save VEIL OF LONDON progress: " + str(error))


func _build_background() -> void:
	# Fixed screen-space background, independent of the world camera.
	var layer := CanvasLayer.new()
	layer.name = "BackgroundLayer"
	layer.layer = -1
	add_child(layer)
	var background := ColorRect.new()
	background.name = "ScreenBackground"
	background.color = Color("#090D18")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(background)


func _build_world() -> void:
	# Large top-down city ground with connected streets and walkable courtyards.
	_add_rect(Vector2(0, 0), Vector2(WORLD_WIDTH, WORLD_HEIGHT), Color("#171923"))
	_add_rect(Vector2(0, 0), Vector2(WORLD_WIDTH, WORLD_HEIGHT), Color("#1B2028"))

	# Victorian streets: worn charcoal cobbles, narrow stone gutters, no modern lane paint.
	_add_rect(Vector2(0, 380), Vector2(WORLD_WIDTH, 170), Color("#292832"))
	_add_rect(Vector2(0, 435), Vector2(WORLD_WIDTH, 5), Color("#514B4A"))
	_add_rect(Vector2(0, 490), Vector2(WORLD_WIDTH, 4), Color("#514B4A"))
	_add_rect(Vector2(0, 1030), Vector2(WORLD_WIDTH, 125), Color("#292832"))
	_add_rect(Vector2(0, 1580), Vector2(WORLD_WIDTH, 132), Color("#292832"))
	_add_rect(Vector2(0, 2140), Vector2(WORLD_WIDTH, 132), Color("#292832"))

	# Cross streets connect all districts; the map remains one continuous space.
	for road_x in [820.0, 2250.0, 3800.0, 5350.0, 6800.0, 8250.0, 9700.0, 11000.0]:
		_add_rect(Vector2(road_x, 0), Vector2(120, WORLD_HEIGHT), Color("#302E38"))
		_add_rect(Vector2(road_x + 8.0, 0), Vector2(3, WORLD_HEIGHT), Color("#5C514B"))
		_add_rect(Vector2(road_x + 108.0, 0), Vector2(3, WORLD_HEIGHT), Color("#5C514B"))

	# Courtyards and paved squares give the districts distinct silhouettes.
	for square in [Vector2(220, 620), Vector2(1120, 620), Vector2(2600, 620), Vector2(4200, 620), Vector2(5750, 620), Vector2(7600, 620), Vector2(9000, 620), Vector2(10400, 620)]:
		_add_rect(square, Vector2(260, 210), Color("#252832"))
		_add_rect(square + Vector2(12, 12), Vector2(236, 186), Color("#292D35"))

	# Top-down buildings: roof footprints, trim, doorways and solid collision.
	var buildings := [
		[Vector2(180, 100), Vector2(260, 190), Color("#51404A")],
		[Vector2(520, 780), Vector2(230, 190), Color("#48515A")],
		[Vector2(1040, 100), Vector2(250, 200), Color("#5A4540")],
		[Vector2(1430, 790), Vector2(270, 190), Color("#51404A")],
		[Vector2(2440, 100), Vector2(280, 200), Color("#48515A")],
		[Vector2(2800, 790), Vector2(250, 190), Color("#59463B")],
		[Vector2(3250, 100), Vector2(260, 200), Color("#51404A")],
		[Vector2(4000, 100), Vector2(270, 200), Color("#48515A")],
		[Vector2(4380, 790), Vector2(250, 190), Color("#5A4540")],
		[Vector2(4850, 100), Vector2(260, 200), Color("#51404A")],
		[Vector2(5550, 100), Vector2(270, 200), Color("#48515A")],
		[Vector2(5900, 790), Vector2(250, 190), Color("#59463B")],
		[Vector2(7100, 100), Vector2(260, 200), Color("#51404A")],
		[Vector2(7100, 790), Vector2(260, 190), Color("#48515A")]
	]
	for building in buildings:
		_add_topdown_building(building[0], building[1], building[2])
	_add_pixel_world_details()
	_add_animated_environment_details()
	_add_street_details()

	# New eastern districts and a southern city belt make the world substantially larger.
	# Every district is part of the same continuous walkable map.
	var expansion_buildings := [
		[Vector2(7850, 110), Vector2(260, 205), Color("#51404A")],
		[Vector2(8500, 760), Vector2(280, 205), Color("#48515A")],
		[Vector2(9200, 110), Vector2(270, 210), Color("#59463B")],
		[Vector2(9900, 760), Vector2(290, 205), Color("#5A4540")],
		[Vector2(10600, 110), Vector2(270, 210), Color("#51404A")],
		[Vector2(11300, 760), Vector2(270, 205), Color("#48515A")],
		[Vector2(350, 1770), Vector2(270, 205), Color("#59463B")],
		[Vector2(1150, 2290), Vector2(280, 205), Color("#51404A")],
		[Vector2(2550, 1770), Vector2(270, 205), Color("#48515A")],
		[Vector2(3900, 2290), Vector2(290, 205), Color("#5A4540")],
		[Vector2(5350, 1770), Vector2(270, 205), Color("#51404A")],
		[Vector2(6800, 2290), Vector2(280, 205), Color("#59463B")],
		[Vector2(8200, 1770), Vector2(290, 205), Color("#48515A")],
		[Vector2(9700, 2290), Vector2(280, 205), Color("#51404A")],
		[Vector2(11000, 1770), Vector2(280, 205), Color("#5A4540")]
	]
	for building in expansion_buildings:
		_add_topdown_building(building[0], building[1], building[2])

	# Alleys, plazas and tree lines distinguish the new neighborhoods.
	for plaza in [Vector2(7600, 1220), Vector2(8950, 1220), Vector2(10300, 1220), Vector2(1800, 1870), Vector2(4650, 1870), Vector2(7450, 1870), Vector2(10350, 1870)]:
		_add_rect(plaza, Vector2(310, 190), Color("#252832"))
		_add_rect(plaza + Vector2(10, 10), Vector2(290, 170), Color("#292D35"))
	for tree_pos in [Vector2(7900, 520), Vector2(8700, 690), Vector2(9400, 520), Vector2(10100, 690), Vector2(10800, 520), Vector2(11600, 690), Vector2(700, 1320), Vector2(3000, 1320), Vector2(5600, 1320), Vector2(8200, 1320), Vector2(10800, 1320), Vector2(900, 2460), Vector2(3200, 2460), Vector2(5900, 2460), Vector2(8600, 2460), Vector2(11300, 2460)]:
		_add_pixel_tree(tree_pos)
	for i in range(94):
		var paving_x := 100.0 + float(i) * 126.0
		_add_pixel_paving(paving_x, 1250.0 if i % 2 == 0 else 1490.0)
	for lamp in [Vector2(7900, 360), Vector2(8750, 360), Vector2(9600, 360), Vector2(10450, 360), Vector2(11300, 360), Vector2(900, 1540), Vector2(2600, 1540), Vector2(4300, 1540), Vector2(6000, 1540), Vector2(7700, 1540), Vector2(9400, 1540), Vector2(11100, 1540), Vector2(900, 2100), Vector2(2800, 2100), Vector2(4700, 2100), Vector2(6600, 2100), Vector2(8500, 2100), Vector2(10400, 2100)]:
		lamp_positions.append(lamp)
		_add_pixel_lamp(lamp)

	# District titles are placed above the boulevard.
	_add_topdown_district(Vector2(180, 320), "OLD MARKET")
	_add_topdown_district(Vector2(1900, 320), "EAST DOCKS")
	_add_topdown_district(Vector2(3650, 320), "BLACKWELL QUARTER")
	_add_topdown_district(Vector2(5350, 320), "NORTH GATE")
	_add_topdown_district(Vector2(7600, 320), "WHITECHAPEL")
	_add_topdown_district(Vector2(9250, 320), "ASHEN GARDENS")
	_add_topdown_district(Vector2(10800, 320), "SOUTHWARK")
	_add_topdown_district(Vector2(350, 1490), "RIVERSIDE WARD")
	_add_topdown_district(Vector2(3900, 1490), "FOGBOUND ALLEYS")
	_add_topdown_district(Vector2(7900, 1490), "OLD CEMETERY")
	_add_topdown_district(Vector2(5450, 1800), "SOUTHERN WARDS")

	# Warm street lamps and small planted courtyards.
	lamp_positions.clear()
	for lamp in [Vector2(360, 360), Vector2(1080, 360), Vector2(1700, 360), Vector2(2550, 360), Vector2(3300, 360), Vector2(4150, 360), Vector2(4900, 360), Vector2(5750, 360), Vector2(6500, 360)]:
		lamp_positions.append(lamp)
		_add_rect(lamp + Vector2(-3, -22), Vector2(6, 25), Color("#5A4B3B"))
		_add_rect(lamp + Vector2(-10, -31), Vector2(20, 12), Color("#292630"))
		_add_rect(lamp + Vector2(-6, -28), Vector2(12, 7), Color("#E8AD55"))

	# Authored spawn points: story characters are placed in their narrative districts.
	# Lady Eleanor: North Gate noble quarter.
	# The Hollow King: secluded Blackwell courtyard.
	# The Red Veil: East Docks.
	# The Pale Surgeon: Blackwell's medical quarter.
	# Canonical named-character registry: stable IDs and coordinates live in world_layout.gd.
	for entry in WorldLayout.STORY_NPCS:
		_spawn_unique_npc(
			entry["name"],
			entry["occupation"],
			entry["position"],
			entry["id"]
		)

	# Additional named civilians populate the newly opened districts at authored positions.
	var expansion_citizens := [
		["Martha Doyle", "WORKER", Vector2(8050, 590)],
		["Henry Bell", "MERCHANT", Vector2(8850, 1460)],
		["Agnes Whitlock", "DOCTOR", Vector2(9450, 590)],
		["Peter Finch", "GUARD", Vector2(10050, 1460)],
		["Clara Wren", "NOBLE", Vector2(10900, 590)],
		["Samuel Pike", "WORKER", Vector2(11600, 900)],
		["Edith Marsh", "MERCHANT", Vector2(1450, 1900)],
		["Jonas Mercer", "WORKER", Vector2(3200, 2350)],
		["Beatrice Shaw", "DOCTOR", Vector2(5700, 1900)],
		["Oliver Crane", "GUARD", Vector2(8500, 2350)],
		["Nora Vale", "NOBLE", Vector2(10800, 1900)]
	]
	for i in range(expansion_citizens.size()):
		var citizen: Array = expansion_citizens[i]
		_spawn_unique_npc(str(citizen[0]), str(citizen[1]), citizen[2], "ExpansionCitizen_" + str(i + 1))

	# A continuous outer boundary keeps the player inside the explorable city.
	_add_world_boundary(Vector2(WORLD_WIDTH * 0.5, 12), Vector2(WORLD_WIDTH, 24))
	_add_world_boundary(Vector2(WORLD_WIDTH * 0.5, WORLD_HEIGHT - 12.0), Vector2(WORLD_WIDTH, 24))
	_add_world_boundary(Vector2(12, WORLD_HEIGHT * 0.5), Vector2(24, WORLD_HEIGHT))
	_add_world_boundary(Vector2(WORLD_WIDTH - 12, WORLD_HEIGHT * 0.5), Vector2(24, WORLD_HEIGHT))


func _spawn_unique_npc(character_name: String, occupation: String, spawn_position: Vector2, node_name: String) -> Node2D:
	# Protect named characters from duplicate instances if a district or room is rebuilt.
	for existing in get_tree().get_nodes_in_group("unique_story_character"):
		if is_instance_valid(existing) and str(existing.get_meta("unique_character_id", "")) == node_name:
			return existing as Node2D

	var npc := Node2D.new()
	npc.name = node_name
	npc.position = spawn_position
	npc.set_script(NPCScript)
	npc.set_meta("unique_character_id", node_name)
	npc.add_to_group("unique_story_character")
	# Set identity before add_child so _ready() sees the correct character data.
	npc.set("npc_name", character_name)
	npc.call("set_occupation", occupation)
	add_child(npc)
	npc.connect("dialogue_requested", _on_npc_dialogue)
	npc.connect("crime_reported", _on_citizen_crime_reported)
	npc.connect("special_interaction", _on_special_interaction)
	if not npcs.has(npc):
		npcs.append(npc)
	return npc


func _add_pixel_world_details() -> void:
	# Deterministic pixel-art foliage, paving and lantern details across districts.
	for tree_pos in [
		Vector2(110, 700), Vector2(430, 720), Vector2(930, 720), Vector2(1320, 680),
		Vector2(1780, 720), Vector2(2330, 720), Vector2(3000, 690), Vector2(3520, 720),
		Vector2(4050, 720), Vector2(5200, 700), Vector2(5600, 720), Vector2(6750, 720),
		Vector2(7350, 690), Vector2(760, 250), Vector2(3480, 250), Vector2(6500, 250)
	]:
		_add_pixel_tree(tree_pos)
	for i in range(52):
		var x := 90.0 + float(i) * 143.0
		var y := 590.0 if i % 2 == 0 else 900.0
		_add_pixel_paving(x, y)
	for puddle_pos in [Vector2(560, 560), Vector2(1560, 570), Vector2(2860, 560), Vector2(4380, 570), Vector2(6200, 560), Vector2(7100, 570)]:
		_add_rect(puddle_pos, Vector2(26, 5), Color("#293C49"))
		_add_rect(puddle_pos + Vector2(5, 2), Vector2(13, 2), Color("#526A70"))
	for lamp in lamp_positions:
		_add_pixel_lamp(lamp)


func _add_animated_environment_details() -> void:
	# Shared atlas rows keep each prop's silhouette and palette stable across frames.
	var animated_props := [
		[0, Vector2(500, 350)], [0, Vector2(1900, 350)], [0, Vector2(3000, 350)],
		[0, Vector2(4500, 350)], [0, Vector2(6100, 350)], [0, Vector2(7900, 350)],
		[0, Vector2(9600, 350)], [0, Vector2(11100, 350)],
		[1, Vector2(560, 570)], [1, Vector2(1560, 570)], [1, Vector2(2860, 570)],
		[1, Vector2(4380, 570)], [1, Vector2(6200, 570)], [1, Vector2(7100, 570)],
		[1, Vector2(8400, 570)], [1, Vector2(10100, 570)],
		[2, Vector2(700, 200)], [2, Vector2(2600, 200)], [2, Vector2(4300, 200)],
		[2, Vector2(6000, 200)], [2, Vector2(7800, 200)], [2, Vector2(9500, 200)],
		[2, Vector2(11000, 200)],
		[3, Vector2(600, 700)], [3, Vector2(2600, 700)], [3, Vector2(4700, 700)],
		[3, Vector2(6900, 700)], [3, Vector2(8900, 700)], [3, Vector2(10800, 700)],
		[3, Vector2(1500, 1350)], [3, Vector2(5200, 1350)], [3, Vector2(9000, 1350)],
		[3, Vector2(2000, 2250)], [3, Vector2(6000, 2250)], [3, Vector2(10000, 2250)]
	]
	for prop in animated_props:
		var sprite := Sprite2D.new()
		sprite.set_script(load("res://scripts/animated_environment_sprite.gd"))
		sprite.animation_row = int(prop[0])
		sprite.position = prop[1]
		sprite.z_index = -1 if int(prop[0]) == 1 else 0
		add_child(sprite)


func _add_pixel_tree(pos: Vector2) -> void:
	# Tree canopy is decorative; the trunk gets a compact physical obstacle.
	var obstacle := StaticBody2D.new()
	obstacle.name = "TreeTrunkCollision"
	obstacle.position = pos + Vector2(0, 10)
	var trunk_collision := CollisionShape2D.new()
	var trunk_shape := CircleShape2D.new()
	trunk_shape.radius = 16.0
	trunk_collision.shape = trunk_shape
	obstacle.add_child(trunk_collision)
	add_child(obstacle)

	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-28, 16), Vector2(-16, 6), Vector2(18, 6),
		Vector2(29, 17), Vector2(20, 25), Vector2(-20, 25)
	])
	shadow.position = pos
	shadow.color = Color("#0B1114")
	add_child(shadow)
	var trunk := Polygon2D.new()
	trunk.polygon = PackedVector2Array([
		Vector2(-5, -4), Vector2(5, -4), Vector2(6, 22), Vector2(-6, 22)
	])
	trunk.position = pos
	trunk.color = Color("#49372F")
	add_child(trunk)
	for leaf in [
		[Vector2(-20, -20), Vector2(0, -42), Vector2(20, -20), Vector2(15, 3), Vector2(-15, 3)],
		[Vector2(-25, -12), Vector2(-13, -31), Vector2(2, -24), Vector2(4, -4), Vector2(-18, 4)],
		[Vector2(4, -26), Vector2(19, -34), Vector2(29, -12), Vector2(18, 5), Vector2(2, 0)]
	]:
		var crown := Polygon2D.new()
		crown.polygon = PackedVector2Array(leaf)
		crown.position = pos
		crown.color = Color("#263D36")
		add_child(crown)
	var highlight := Polygon2D.new()
	highlight.polygon = PackedVector2Array([
		Vector2(-12, -21), Vector2(-2, -35), Vector2(8, -23),
		Vector2(2, -9), Vector2(-12, -9)
	])
	highlight.position = pos
	highlight.color = Color("#3D5A46")
	add_child(highlight)



func _add_street_details() -> void:
	# Period-appropriate Victorian streets: irregular setts, worn wheel grooves and stone gutters.
	# Deliberately avoid painted lane dividers and zebra crossings, which read as modern road design.
	for road_y in [380.0, 1030.0, 1580.0, 2140.0]:
		_add_rect(Vector2(0, road_y), Vector2(WORLD_WIDTH, 4), Color("#514B4A"), -9)
		_add_rect(Vector2(0, road_y + 126.0), Vector2(WORLD_WIDTH, 4), Color("#514B4A"), -9)
		# Faint paired wheel-worn tracks from horse-drawn carts.
		_add_rect(Vector2(0, road_y + 48.0), Vector2(WORLD_WIDTH, 2), Color("#22232B"), -9)
		_add_rect(Vector2(0, road_y + 82.0), Vector2(WORLD_WIDTH, 2), Color("#22232B"), -9)
		for i in range(0, 150):
			var cobble_x := float(i) * 81.0 + float((i * 17) % 19)
			var cobble_y: float = float(road_y) + 12.0 + float((i * 29) % 98)
			var cobble_width := 13.0 + float(i % 4) * 3.0
			_add_rect(Vector2(cobble_x, cobble_y), Vector2(cobble_width, 3), Color("#393741"), -9)
			_add_rect(Vector2(cobble_x + 3.0, cobble_y + 4.0), Vector2(cobble_width - 5.0, 2), Color("#242630"), -9)
		for i in range(0, 12):
			var drain_x := 360.0 + float(i) * 930.0
			_add_rect(Vector2(drain_x, road_y + 8.0), Vector2(38, 9), Color("#10151B"), -9)
			for grate in range(5):
				_add_rect(Vector2(drain_x + 4.0 + float(grate) * 7.0, road_y + 10.0), Vector2(2, 5), Color("#657078"), -9)
	for road_x in [820.0, 2250.0, 3800.0, 5350.0, 6800.0, 8250.0, 9700.0, 11000.0]:
		_add_rect(Vector2(road_x + 8.0, 0), Vector2(4, WORLD_HEIGHT), Color("#514B4A"), -9)
		_add_rect(Vector2(road_x + 108.0, 0), Vector2(4, WORLD_HEIGHT), Color("#514B4A"), -9)
		for i in range(0, 30):
			var cobble_y := float(i) * 84.0 + float((i * 13) % 17)
			_add_rect(Vector2(road_x + 15.0 + float(i % 3) * 27.0, cobble_y), Vector2(15, 3), Color("#393741"), -9)
			_add_rect(Vector2(road_x + 18.0 + float(i % 3) * 27.0, cobble_y + 5.0), Vector2(10, 2), Color("#242630"), -9)
	# Rain-darkened patches and scattered loose stones.
	for i in range(90):
		var cobble_x := 45.0 + float((i * 173) % 11900)
		var cobble_y := 565.0 + float((i * 97) % 430)
		_add_rect(Vector2(cobble_x, cobble_y), Vector2(9 + float(i % 3) * 3.0, 2), Color("#343640"), -9)


func _add_pixel_paving(x: float, y: float) -> void:
	_add_rect(Vector2(x, y), Vector2(18, 3), Color("#3A3941"))
	_add_rect(Vector2(x + 25, y + 9), Vector2(9, 3), Color("#45424A"))
	_add_rect(Vector2(x + 48, y - 5), Vector2(13, 3), Color("#30323B"))


func _add_pixel_lamp(pos: Vector2) -> void:
	_add_rect(pos + Vector2(-22, -56), Vector2(44, 27), Color(0.88, 0.56, 0.22, 0.07))
	_add_rect(pos + Vector2(-14, -50), Vector2(28, 18), Color(0.96, 0.68, 0.31, 0.11))
	_add_rect(pos + Vector2(-2, -35), Vector2(4, 36), Color("#574635"))
	_add_rect(pos + Vector2(-8, -44), Vector2(16, 10), Color("#25232B"))
	_add_rect(pos + Vector2(-5, -41), Vector2(10, 5), Color("#E9B65E"))
	_add_rect(pos + Vector2(-10, -46), Vector2(20, 3), Color("#8B704C"))
	_add_rect(pos + Vector2(-13, -35), Vector2(26, 2), Color("#574635"))


func _add_topdown_building(pos: Vector2, size: Vector2, trim: Color) -> void:
	var body := StaticBody2D.new()
	body.position = pos + size * 0.5
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size - Vector2(12, 12)
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	_add_rect(pos, size, Color("#0C0F18"))
	_add_rect(pos + Vector2(6, 6), size - Vector2(12, 12), Color("#25232D"))
	_add_rect(pos + Vector2(12, 12), size - Vector2(24, 24), Color("#171A25"))
	_add_rect(pos + Vector2(17, 17), Vector2(size.x - 34, 5), trim)
	_add_rect(pos + Vector2(17, 25), Vector2(size.x - 34, 3), Color("#34313A"))
	for tile_x in range(28, int(size.x) - 18, 28):
		_add_rect(pos + Vector2(tile_x, 35), Vector2(2, size.y - 70), Color("#30303A"))
	for tile_y in range(48, int(size.y) - 34, 30):
		_add_rect(pos + Vector2(20, tile_y), Vector2(size.x - 40, 2), Color("#30303A"))
	_add_rect(pos + Vector2(24, 31), Vector2(22, 13), Color("#8C6A4A"))
	_add_rect(pos + Vector2(27, 34), Vector2(16, 7), Color("#D4A45E"))
	_add_rect(pos + Vector2(size.x * 0.5 - 18, size.y - 28), Vector2(36, 24), Color("#090B12"))
	_add_rect(pos + Vector2(size.x * 0.5 - 13, size.y - 24), Vector2(26, 20), Color("#57413A"))
	_add_rect(pos + Vector2(size.x * 0.5 - 3, size.y - 22), Vector2(6, 18), Color("#A57C50"))
	_add_rect(pos + Vector2(size.x - 48, 24), Vector2(18, 16), Color("#10131C"))
	_add_rect(pos + Vector2(size.x - 46, 26), Vector2(14, 12), trim)

	# Layered Victorian facade: stone cornice, tall sash windows, sill shadows,
	# ironwork details and a chimney cap. All pieces stay within the building footprint.
	_add_rect(pos + Vector2(8, 8), Vector2(size.x - 16, 7), Color("#5B5050"))
	_add_rect(pos + Vector2(12, 16), Vector2(size.x - 24, 3), Color("#93806A"))
	_add_rect(pos + Vector2(10, size.y - 18), Vector2(size.x - 20, 5), Color("#0D1119"))
	var window_count := maxi(2, int(size.x / 72.0))
	var window_gap := (size.x - 42.0) / float(window_count)
	for window_index in range(window_count):
		var window_x := 21.0 + float(window_index) * window_gap
		var window_width := minf(30.0, window_gap - 10.0)
		var window_y := 58.0 if window_index % 2 == 0 else 91.0
		if window_y + 48.0 < size.y - 38.0:
			_add_rect(pos + Vector2(window_x, window_y), Vector2(window_width, 48), Color("#0B1420"))
			_add_rect(pos + Vector2(window_x + 3.0, window_y + 3.0), Vector2(window_width - 6.0, 42), Color("#9B7551", 0.28))
			_add_rect(pos + Vector2(window_x + window_width * 0.5 - 1.0, window_y), Vector2(2, 48), Color("#806A58"))
			_add_rect(pos + Vector2(window_x, window_y + 23.0), Vector2(window_width, 2), Color("#806A58"))
			_add_rect(pos + Vector2(window_x - 3.0, window_y + 46.0), Vector2(window_width + 6.0, 4), Color("#79634F"))
	# Corner quoins and roofline shadow make each block read as masonry, not a flat slab.
	for corner_y in range(34, int(size.y) - 28, 24):
		_add_rect(pos + Vector2(9, corner_y), Vector2(5, 12), Color("#6B5B55"))
		_add_rect(pos + Vector2(size.x - 14, corner_y), Vector2(5, 12), Color("#6B5B55"))
	_add_rect(pos + Vector2(18, 4), Vector2(38, 10), Color("#3A3034"))
	_add_rect(pos + Vector2(21, 1), Vector2(32, 5), Color("#76604D"))


func _add_topdown_district(pos: Vector2, district_name: String) -> void:
	_add_rect(pos, Vector2(260, 34), Color("#211C26"))
	var label := Label.new()
	label.text = district_name
	label.position = pos + Vector2(12, 5)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color("#D7B889"))
	add_child(label)


func _add_world_boundary(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _add_district_marker(x: float, district_name: String) -> void:
	_add_rect(Vector2(x, FLOOR_Y - 145.0), Vector2(190.0, 34.0), Color("#211C26"))
	var label := Label.new()
	label.text = district_name
	label.position = Vector2(x + 10.0, FLOOR_Y - 141.0)
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color("#D7B889"))
	add_child(label)


func _build_jail() -> void:
	var jail_x := 1770.0
	var jail_top := 205.0

	# Prison structure.
	_add_rect(
		Vector2(jail_x, jail_top),
		Vector2(380, 249),
		Color("#171923")
	)

	# Roof.
	_add_rect(
		Vector2(jail_x - 15, jail_top - 12),
		Vector2(410, 13),
		Color("#090B13")
	)

	# Stone details.
	for i in range(8):
		_add_rect(
			Vector2(jail_x + float(i) * 48.0, jail_top + 45),
			Vector2(2, 185),
			Color("#35323B")
		)

	# Windows.
	for i in range(4):
		var wx := jail_x + 35.0 + float(i) * 88.0

		_add_rect(
			Vector2(wx, jail_top + 38),
			Vector2(30, 42),
			Color("#090D18")
		)

		_add_rect(
			Vector2(wx + 13, jail_top + 38),
			Vector2(4, 42),
			Color("#77717A")
		)

	# Prison entrance.
	_add_rect(
		Vector2(jail_x + 145, FLOOR_Y - 95),
		Vector2(95, 95),
		Color("#090A10")
	)

	_add_rect(
		Vector2(jail_x + 153, FLOOR_Y - 88),
		Vector2(79, 88),
		Color("#29232B")
	)

	# Cell bars.
	for i in range(9):
		var bar_x := jail_x + 155.0 + float(i) * 9.0

		_add_rect(
			Vector2(bar_x, FLOOR_Y - 88),
			Vector2(3, 88),
			Color("#92909A")
		)

	_add_rect(
		Vector2(jail_x + 150, FLOOR_Y - 48),
		Vector2(88, 4),
		Color("#77737D")
	)

	_add_rect(
		Vector2(jail_x + 150, FLOOR_Y - 88),
		Vector2(88, 4),
		Color("#77737D")
	)

	# Prison sign.
	_add_rect(
		Vector2(jail_x + 110, jail_top - 43),
		Vector2(165, 28),
		Color("#29212A")
	)

	var sign_label := Label.new()
	sign_label.text = "LONDON PRISON"
	sign_label.position = Vector2(jail_x + 123, jail_top - 40)
	sign_label.add_theme_color_override("font_color", Color("#D5B47A"))
	sign_label.add_theme_font_size_override("font_size", 15)
	add_child(sign_label)

	# Prison lamps.
	for i in range(2):
		var lamp_x := jail_x + 65.0 + float(i) * 245.0

		_add_rect(
			Vector2(lamp_x, jail_top + 75),
			Vector2(4, 25),
			Color("#5D5140")
		)

		_add_rect(
			Vector2(lamp_x - 5, jail_top + 67),
			Vector2(14, 12),
			Color("#E2A650")
		)

	# Prison guard.
	jail_guard = Node2D.new()
	jail_guard.position = Vector2(jail_x + 285, FLOOR_Y)
	add_child(jail_guard)

	_draw_prison_guard()


func _draw_prison_guard() -> void:
	if not is_instance_valid(jail_guard):
		return

	var guard_body := Color("#202B3B")

	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-9, -25),
		Vector2(9, -25),
		Vector2(10, -5),
		Vector2(-10, -5)
	])
	body.color = guard_body
	jail_guard.add_child(body)

	var head := Polygon2D.new()
	head.polygon = PackedVector2Array([
		Vector2(-6, -38),
		Vector2(6, -38),
		Vector2(7, -26),
		Vector2(-7, -26)
	])
	head.color = Color("#B98769")
	jail_guard.add_child(head)

	var hat := Polygon2D.new()
	hat.polygon = PackedVector2Array([
		Vector2(-10, -39),
		Vector2(10, -39),
		Vector2(8, -43),
		Vector2(-8, -43)
	])
	hat.color = Color("#10131C")
	jail_guard.add_child(hat)

	_add_guard_label()


func _add_guard_label() -> void:
	var label := Label.new()
	label.text = "PRISON GUARD"
	label.position = Vector2(-42, -62)
	label.add_theme_font_size_override("font_size", 9)
	label.add_theme_color_override("font_color", Color("#D0B78C"))
	jail_guard.add_child(label)


func _add_rect(pos: Vector2, size: Vector2, color: Color, z_layer: int = 0) -> void:
	if building_interior:
		pos.x += 4000.0
	var polygon := Polygon2D.new()
	polygon.polygon = PackedVector2Array([
		Vector2.ZERO,
		Vector2(size.x, 0),
		size,
		Vector2(0, size.y)
	])
	polygon.position = pos
	polygon.color = color
	polygon.z_index = z_layer
	# Roads and the ground are always beneath characters, regardless of Y-sort position.
	if size.x >= 1000.0 or size.y >= 1000.0:
		polygon.z_index = -10
	add_child(polygon)


func _build_interior() -> void:
	# The interior is offset beyond the expanded exterior districts.
	building_interior = true
	_add_rect(Vector2(2400, 105), Vector2(820, 350), Color("#211D25"))
	_add_rect(Vector2(2400, 105), Vector2(820, 12), Color("#51404A"))
	_add_rect(Vector2(2400, 105), Vector2(12, 350), Color("#51404A"))
	_add_rect(Vector2(3208, 105), Vector2(12, 350), Color("#51404A"))
	_add_rect(Vector2(2400, 445), Vector2(820, 10), Color("#51404A"))
	_add_rect(Vector2(2400, 455), Vector2(820, 90), Color("#302630"))

	# Tall windows and warm interior lighting.
	for wx in [2500.0, 2580.0]:
		_add_rect(Vector2(wx, 165), Vector2(58, 105), Color("#101725"))
		_add_rect(Vector2(wx + 27, 165), Vector2(4, 105), Color("#8B7054"))
		_add_rect(Vector2(wx, 215), Vector2(58, 4), Color("#8B7054"))
		_add_rect(Vector2(wx + 8, 174), Vector2(42, 86), Color("#B77B42", 0.35))

	# Fireplace, bookcase, and table.
	_add_rect(Vector2(2740, 285), Vector2(130, 160), Color("#17141B"))
	_add_rect(Vector2(2755, 305), Vector2(100, 118), Color("#090B12"))
	_add_rect(Vector2(2780, 350), Vector2(50, 73), Color("#A65D32"))
	_add_rect(Vector2(2940, 165), Vector2(145, 175), Color("#3B2928"))
	for shelf_y in [205.0, 250.0, 295.0]:
		_add_rect(Vector2(2940, shelf_y), Vector2(145, 5), Color("#806044"))
	for i in range(12):
		var book_x := 2948.0 + float(i % 6) * 22.0
		var book_y := 176.0 + float(i / 6) * 45.0
		_add_rect(Vector2(book_x, book_y), Vector2(12, 27), [Color("#75413D"), Color("#42515A"), Color("#8B714A")][i % 3])

	_add_rect(Vector2(2600, 350), Vector2(180, 12), Color("#604334"))
	_add_rect(Vector2(2612, 362), Vector2(10, 83), Color("#3B2928"))
	_add_rect(Vector2(2758, 362), Vector2(10, 83), Color("#3B2928"))
	_add_rect(Vector2(2665, 315), Vector2(48, 35), Color("#B18B58"))

	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(6800, FLOOR_Y + 18.0)
	add_child(floor_body)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(820, 48)
	collision.shape = shape
	floor_body.add_child(collision)

	var room_label := Label.new()
	room_label.text = "THE OLD MERCHANT'S HOME"
	room_label.position = Vector2(6630, 125)
	room_label.add_theme_color_override("font_color", Color("#D7B889"))
	room_label.add_theme_font_size_override("font_size", 16)
	add_child(room_label)

	# This named resident also has exactly one persistent instance.
	_spawn_unique_npc("Alistair Crowe", "MERCHANT", WorldLayout.ALISTAIR_CROWE_HOME, "story_alistair_crowe")
	building_interior = false


func _build_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.position = CITY_RETURN_POSITION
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
	camera.limit_bottom = int(WORLD_HEIGHT)
	player.add_child(camera)
	camera.enabled = true
	camera.make_current()
	if is_instance_valid(joystick):
		joystick.direction_changed.connect(player.set_virtual_move)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameHUD"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(286, 164)
	panel.size = Vector2(286, 164)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.045, 0.065, 0.9)
	panel_style.border_color = Color("#8D7657")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	panel.add_child(col)
	var title := Label.new()
	title.text = "VEIL OF LONDON"
	title.add_theme_color_override("font_color", Color("#E6C99A"))
	title.add_theme_font_size_override("font_size", 18)
	col.add_child(title)

	status_label = Label.new()
	status_label.text = "IDENTITY  •  " + status
	status_label.add_theme_color_override("font_color", Color("#E5E0D7"))
	col.add_child(status_label)
	reputation_label = Label.new()
	reputation_label.text = "REPUTATION  0"
	reputation_label.add_theme_color_override("font_color", Color("#B8C9B8"))
	col.add_child(reputation_label)
	wanted_label = Label.new()
	wanted_label.text = "WANTED  •  NOT WANTED"
	wanted_label.add_theme_color_override("font_color", Color("#D8B77F"))
	col.add_child(wanted_label)
	arrest_label = Label.new()
	arrest_label.text = "STATUS  •  FREE"
	arrest_label.add_theme_color_override("font_color", Color("#D5D2CE"))
	col.add_child(arrest_label)
	day_label = Label.new()
	day_label.text = "DAY • 08:00 • LONDON 1888"
	day_label.add_theme_color_override("font_color", Color("#9DA8B7"))
	day_label.add_theme_font_size_override("font_size", 11)
	col.add_child(day_label)
	world_event_label = Label.new()
	world_event_label.text = "CITY EVENT • MARKET GATHERING"
	world_event_label.add_theme_color_override("font_color", Color("#D7B98B"))
	world_event_label.add_theme_font_size_override("font_size", 10)
	col.add_child(world_event_label)
	district_label = Label.new()
	district_label.text = "DISTRICT • OLD MARKET"
	district_label.add_theme_color_override("font_color", Color("#B8C5D8"))
	district_label.add_theme_font_size_override("font_size", 10)
	col.add_child(district_label)

	var notice_panel := PanelContainer.new()
	notice_panel.position = Vector2(320, 18)
	notice_panel.custom_minimum_size = Vector2(320, 54)
	notice_panel.size = Vector2(320, 54)
	var notice_style := StyleBoxFlat.new()
	notice_style.bg_color = Color(0.035, 0.045, 0.065, 0.86)
	notice_style.border_color = Color("#655640")
	notice_style.set_border_width_all(1)
	notice_style.set_corner_radius_all(6)
	notice_style.content_margin_left = 12
	notice_style.content_margin_right = 12
	notice_style.content_margin_top = 7
	notice_style.content_margin_bottom = 7
	notice_panel.add_theme_stylebox_override("panel", notice_style)
	root.add_child(notice_panel)
	hud_label = Label.new()
	hud_label.text = "London, 1888 — a city hiding something beneath the fog."
	hud_label.add_theme_color_override("font_color", Color("#E5D7C2"))
	hud_label.add_theme_font_size_override("font_size", 12)
	hud_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice_panel.add_child(hud_label)

	joystick = VirtualJoystick.new()
	joystick.name = "MovementJoystick"
	# Pin the movement stick to the bottom-left safe area on different screen sizes.
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 28.0
	joystick.offset_top = -214.0
	joystick.offset_right = 212.0
	joystick.offset_bottom = -30.0
	root.add_child(joystick)

	map_button = _make_button(root, "MAP", Vector2(466, 426), Vector2(108, 66))
	world_map = WorldMapPanel.new()
	world_map.name = "WorldMapOverlay"
	world_map.district_data = WorldLayout.DISTRICTS
	world_map.visible = false
	root.add_child(world_map)
	world_map.close_requested.connect(_toggle_world_map)
	map_button.pressed.connect(_toggle_world_map)

	var power := _make_button(root, "POWER", Vector2(826, 426), Vector2(112, 66))
	var form := _make_button(root, "FORM", Vector2(826, 352), Vector2(112, 58))
	var talk := _make_button(root, "TALK", Vector2(706, 426), Vector2(108, 66))
	var help := _make_button(root, "HELP", Vector2(586, 426), Vector2(108, 66))
	var crime := _make_button(root, "CRIME", Vector2(586, 352), Vector2(108, 58))
	jump_button = _make_button(root, "JUMP", Vector2(706, 352), Vector2(108, 58))
	var attack := _make_button(root, "HIT", Vector2(826, 274), Vector2(112, 62))
	interior_button = _make_button(root, "ENTER", Vector2(586, 274), Vector2(108, 58))
	interior_button.visible = false
	interior_button.pressed.connect(_toggle_house_interior)
	escape_button = _make_button(root, "SEARCH", Vector2(586, 274), Vector2(108, 58))
	escape_button.visible = false
	escape_button.pressed.connect(_attempt_prison_escape)

	power.pressed.connect(_player_power)
	form.pressed.connect(_player_form)
	talk.pressed.connect(_talk_to_nearest_npc)
	help.pressed.connect(_player_help)
	crime.pressed.connect(_player_crime)
	jump_button.pressed.connect(_player_jump)
	attack.pressed.connect(_player_attack)



func _input(event: InputEvent) -> void:
	# Handle a second finger on JUMP independently while the first finger holds the joystick.
	if event is InputEventScreenTouch and event.pressed and is_instance_valid(jump_button):
		if jump_button.get_global_rect().has_point(event.position) and not is_arrested:
			_player_jump()
			get_viewport().set_input_as_handled()


func _make_button(parent: Node, label_text: String, pos: Vector2, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = label_text
	# Button offsets are measured from the reference 960x540 viewport but anchored
	# to the bottom-right, keeping the control cluster attached on other displays.
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = pos.x - 960.0
	button.offset_top = pos.y - 540.0
	button.offset_right = pos.x - 960.0 + button_size.x
	button.offset_bottom = pos.y - 540.0 + button_size.y
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("#F0E5D2"))
	var button_style := StyleBoxFlat.new()
	button_style.bg_color = Color(0.075, 0.085, 0.12, 0.94)
	button_style.border_color = Color("#8D7657")
	button_style.set_border_width_all(2)
	button_style.set_corner_radius_all(7)
	button.add_theme_stylebox_override("normal", button_style)
	var hover_style := button_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color("#34303A")
	button.add_theme_stylebox_override("hover", hover_style)
	var pressed_style := button_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color("#574432")
	button.add_theme_stylebox_override("pressed", pressed_style)
	parent.add_child(button)
	return button


func _player_move(direction: int) -> void:
	if not is_arrested:
		player.set_touch_move(direction)


func _player_jump() -> void:
	if not is_arrested:
		player.perform_jump()


func _player_attack() -> void:
	if is_arrested:
		return
	player.perform_attack()
	var nearest_distance := 72.0
	var nearest: Node2D = null
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		var distance := player.global_position.distance_to(npc.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = npc
	if nearest != null:
		nearest.call("react_to_action", "CRIME")
		_show_notice("You struck " + str(nearest.get("npc_name")) + ".")
	else:
		_show_notice("You swung at the empty air.")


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
	player.play_talk()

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



func _on_special_interaction(role: String, message: String) -> void:
	if discovered_clues.has(role):
		_show_notice("You have already learned this character's clue.")
		return

	discovered_clues.append(role)
	_show_notice(message + "  Clues discovered: " + str(discovered_clues.size()) + "/6")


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
		var is_guard: bool = npc.get("occupation") == "GUARD"

		var active_guard_radius := GUARD_RADIUS * (1.35 if world_event_state == "GUARD_PATROL" else 1.0)
		if action == "CRIME" and is_guard and distance <= active_guard_radius:
			npc.call("alert_guard", player)
			guards_alerted += 1

		if npc == nearest_target:
			continue

		var active_witness_radius := WITNESS_RADIUS * (1.3 if world_event_state == "MARKET_GATHERING" else 1.0)
		if distance <= active_witness_radius:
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


func _on_citizen_crime_reported(reporter_name: String) -> void:
	if is_arrested:
		return

	reported_crimes += 1
	_increase_wanted(15)

	_show_notice(reporter_name + " reported your crime to the authorities!")

	var nearest_guard: Node2D = null
	var nearest_distance := GUARD_RADIUS * (1.35 if world_event_state == "GUARD_PATROL" else 1.0)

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
	arrest_timer = JAIL_SENTENCE
	escape_progress = 0
	escape_alert_timer = 0.0
	escape_guard_alert = false
	escape_button.visible = true

	saved_city_position = player.global_position

	player.velocity = Vector2.ZERO
	player.set_touch_move(0)
	player.set_physics_process(false)
	player.set_process(false)

	# Transfer player into prison cell.
	player.global_position = JAIL_CELL_POSITION

	arrest_label.text = "STATUS: IN PRISON"
	_show_notice("YOU HAVE BEEN ARRESTED. Your sentence has begun.")

	print("PLAYER SENT TO PRISON")


func _finish_arrest() -> void:
	is_arrested = false
	arrest_timer = 0.0

	# Return player to the city.
	if saved_city_position == Vector2.ZERO:
		player.global_position = CITY_RETURN_POSITION
	else:
		player.global_position = saved_city_position

	wanted_score = maxi(0, wanted_score - 30)
	_update_wanted_level()

	player.set_process(true)
	player.set_physics_process(true)
	player.velocity = Vector2.ZERO
	player.set_touch_move(0)

	escape_button.visible = false
	arrest_label.text = "STATUS: FREE"
	_show_notice("Your sentence is over. You have been released.")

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


func _toggle_house_interior() -> void:
	if is_arrested:
		return

	if not is_inside_interior:
		saved_exterior_position = player.global_position
		is_inside_interior = true
		player.global_position = INTERIOR_ENTRY_POSITION
		_show_notice("You entered an old merchant's home.")
	else:
		is_inside_interior = false
		player.global_position = saved_exterior_position
		_show_notice("You stepped back into the London streets.")

	player.velocity = Vector2.ZERO
	interior_button.visible = false


func _attempt_prison_escape() -> void:
	if not is_arrested:
		return

	if escape_guard_alert:
		escape_progress = 0
		arrest_timer += 5.0
		_show_notice("The guard noticed the search. Sentence extended.")
		return

	escape_progress += 1
	_show_notice("Searching for a way out... " + str(escape_progress) + "/4")

	if escape_progress >= 4:
		_complete_prison_escape()


func _complete_prison_escape() -> void:
	is_arrested = false
	arrest_timer = 0.0
	escape_button.visible = false
	player.global_position = Vector2(1650, FLOOR_Y)
	player.velocity = Vector2.ZERO
	player.set_process(true)
	player.set_physics_process(true)
	player.set_touch_move(0)
	wanted_score = 100
	_update_wanted_level()
	arrest_label.text = "STATUS: FUGITIVE"
	_show_notice("You escaped London Prison. The authorities are searching for you!")


func _update_prison_guard() -> void:
	if not is_instance_valid(jail_guard):
		return

	var patrol_offset := sin(world_time * 1.7) * 42.0
	jail_guard.position.x = 2055.0 + patrol_offset
	escape_guard_alert = fposmod(world_time, 5.0) >= 3.2
	if jail_guard.get_child_count() > 0 and jail_guard.get_child(0) is Polygon2D:
		var body := jail_guard.get_child(0) as Polygon2D
		body.color = Color("#8A3438") if escape_guard_alert else Color("#202B3B")


func _update_city_activity() -> void:
	# City ambience responds to weather without changing fixed NPC home positions.
	var rain_activity := weather_state == "RAIN" or weather_state == "STORM"
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		if npc.has_method("set_city_activity"):
			npc.call("set_city_activity", rain_activity, world_event_state)


func _toggle_world_map() -> void:
	if not is_instance_valid(world_map):
		return
	world_map.visible = not world_map.visible
	if world_map.visible and is_instance_valid(player):
		world_map.set_player_position(player.global_position)
	map_button.text = "CLOSE" if world_map.visible else "MAP"



func _update_district_location() -> void:
	if not is_instance_valid(player) or not is_instance_valid(district_label):
		return

	var next_district := "OUTSKIRTS"
	for district in WorldLayout.DISTRICTS:
		var bounds: Rect2 = district["bounds"]
		if bounds.has_point(player.global_position):
			next_district = str(district["name"])
			break

	if next_district == current_district_name:
		return

	var previous_district := current_district_name
	current_district_name = next_district
	district_label.text = "DISTRICT • " + current_district_name
	if not previous_district.is_empty():
		_show_notice("You have entered " + current_district_name + ".")


func _update_world_event() -> void:
	var event_elapsed := fposmod(world_time, WORLD_EVENT_CYCLE_SECONDS)
	var event_index := int(floor(event_elapsed / WORLD_EVENT_PHASE_SECONDS))
	var next_state := "MARKET_GATHERING"
	var event_title := "MARKET GATHERING"
	var event_description := "More citizens are gathering in the streets."
	match event_index:
		1:
			next_state = "GUARD_PATROL"
			event_title = "GUARD PATROL"
			event_description = "The city watch is patrolling a wider area."
		2:
			next_state = "FOG_SURGE"
			event_title = "FOG SURGE"
			event_description = "A dense bank of fog rolls through London."
		3:
			next_state = "LANTERN_VIGIL"
			event_title = "LANTERN VIGIL"
			event_description = "Street lanterns burn brighter across the city."
	if next_state == world_event_state:
		return
	world_event_state = next_state
	if is_instance_valid(world_event_label):
		world_event_label.text = "CITY EVENT • " + event_title
	_show_notice("CITY EVENT: " + event_title + ". " + event_description)


func _update_weather() -> void:
	var weather_elapsed := fposmod(world_time, WEATHER_CYCLE_SECONDS)
	if weather_elapsed < 240.0:
		weather_state = "CLEAR"
	elif weather_elapsed < 480.0:
		weather_state = "FOG"
	elif weather_elapsed < 780.0:
		weather_state = "RAIN"
	else:
		weather_state = "STORM"


func _process(delta: float) -> void:
	world_time += delta
	save_timer += delta
	if save_timer >= SAVE_INTERVAL_SECONDS:
		save_timer = 0.0
		_save_game()
	_update_prison_guard()

	if is_inside_interior:
		interior_button.text = "EXIT"
		interior_button.visible = not is_arrested and player.global_position.distance_to(INTERIOR_ENTRY_POSITION) < 95.0
	else:
		interior_button.text = "ENTER"
		interior_button.visible = not is_arrested and player.global_position.distance_to(HOUSE_DOOR_POSITION) < 95.0

	if is_arrested:
		arrest_timer -= delta
		arrest_label.text = "STATUS: IN PRISON (" + str(ceili(arrest_timer)) + "s) • SEARCH " + str(escape_progress) + "/4"

		if arrest_timer <= 0.0:
			_finish_arrest()
	else:
		_check_guard_arrest()

	if notice_time > 0.0:
		notice_time -= delta
	elif not is_arrested:
		hud_label.text = "Explore freely • HELP citizens • TALK to meet people"

	_update_world_event()
	_update_district_location()
	if is_instance_valid(world_map) and world_map.visible and is_instance_valid(player):
		world_map.set_player_position(player.global_position)
	_update_weather()
	for npc in npcs:
		if is_instance_valid(npc):
			npc.call("set_world_weather", weather_state)
	_update_day_night()
	_update_city_activity()

	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, WORLD_WIDTH, WORLD_HEIGHT), Color("#090D19"))

	# Fog density and drift respond to the current world weather.
	var fog_opacity := 0.018
	if weather_state == "FOG":
		fog_opacity = 0.075
	elif weather_state == "RAIN":
		fog_opacity = 0.035
	elif weather_state == "STORM":
		fog_opacity = 0.055
	if world_event_state == "FOG_SURGE":
		fog_opacity += 0.035
	var fog_speed := 7.0 if weather_state == "CLEAR" else 15.0
	if world_event_state == "FOG_SURGE":
		fog_speed += 8.0
	for i in range(24):
		var fog_y := 120.0 + float(i) * 103.0
		var fog_x := fposmod(world_time * (fog_speed + float(i % 4) * 3.0) + float(i) * 510.0, WORLD_WIDTH + 500.0) - 250.0
		draw_rect(
			Rect2(Vector2(fog_x, fog_y + sin(world_time * 0.3 + i) * 12.0), Vector2(420, 30)),
			Color(0.68, 0.74, 0.86, fog_opacity)
		)

	for i in range(lamp_positions.size()):
		var lamp := lamp_positions[i]
		var flicker := 0.85 + sin(world_time * 8.0 + i) * 0.08
		var lantern_event_boost := 1.45 if world_event_state == "LANTERN_VIGIL" else 1.0
		var outer_glow := (0.055 + night_strength * 0.17) * lantern_event_boost
		var inner_glow := (0.08 + night_strength * 0.24) * lantern_event_boost

		draw_circle(
			lamp + Vector2(0, -35),
			31.0 * flicker,
			Color(1.0, 0.65, 0.25, outer_glow)
		)

		draw_circle(
			lamp + Vector2(0, -35),
			15.0 * flicker,
			Color(1.0, 0.72, 0.38, inner_glow)
		)

	# Rain is only drawn during rainy weather, with stronger density in storms.
	var rain_count := 0
	if weather_state == "RAIN":
		rain_count = 160
	elif weather_state == "STORM":
		rain_count = 260
	for i in range(rain_count):
		var rain_speed := 190.0 if weather_state == "RAIN" else 270.0
		var rx := fposmod(float(i * 83) + world_time * rain_speed, WORLD_WIDTH)
		var ry := fposmod(float(i * 47) + world_time * (rain_speed + 90.0), WORLD_HEIGHT)
		draw_line(
			Vector2(rx, ry),
			Vector2(rx - 7, ry + 17),
			Color(0.58, 0.67, 0.82, 0.24 if weather_state == "STORM" else 0.16),
			1.0
		)

	for i in range(13):
		var y := 180.0 + float(i) * 190.0
		var drift := fposmod(world_time * (12.0 + i) + i * 250.0, WORLD_WIDTH)

		draw_rect(
			Rect2(Vector2(drift - 300.0, y + sin(world_time + i) * 5.0), Vector2(340, 15)),
			Color(0.68, 0.74, 0.86, 0.055)
		)
