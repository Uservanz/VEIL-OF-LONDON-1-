
extends Node2D

signal dialogue_requested(npc_name: String, dialogue: String)
signal mood_changed(new_mood: String)
signal crime_reported(reporter_name: String)
signal special_interaction(role: String, message: String)

var npc_name := "London Citizen"
var occupation := "WORKER"
var is_fixed_story_anchor := false
var personality := "NORMAL"

var mood := "CALM"

var trust := 0.0
var fear := 0.0

var help_count := 0
var crime_count := 0
var talk_count := 0

var home_x := 0.0
var home_position := Vector2.ZERO
var work_position := Vector2.ZERO
var wander_direction := Vector2.RIGHT
var walk_clock := 0.0
var routine_clock := 0.0

var movement_speed := 12.0
var routine := "WORKING"
var scheduled_routine := "WORKING"
var current_weather := "CLEAR"
var is_interacting := false
var talk_animation_time := 0.0

var clothes := Color(0.32, 0.25, 0.22)
var character_sprite: AnimatedSprite2D

var escape_direction := Vector2.RIGHT
var escape_time := 0.0

# GUARD SYSTEM
var guard_alerted := false
var guard_target: Node2D = null
var guard_alert_time := 0.0
var guard_speed := 65.0

# CRIME MEMORY AND REPORT SYSTEM
var has_seen_crime := false
var has_reported_crime := false
var report_timer := 0.0
var report_delay := 5.0
var report_cooldown := 0.0


var special_dialogues := {
    "Alistair Crowe": [
        "The city sells more secrets than goods, my friend.",
        "Mind the locked cabinet. Some histories should remain buried.",
        "If you seek the truth, begin with the old records."
    ],
    "Lady Eleanor": [
        "London's finest manners often conceal its darkest intentions.",
        "I have heard whispers beneath the old city. I fear they are true.",
        "Do not mistake a noble title for a noble heart."
    ],
    "The Hollow King": [
        "You walk above a kingdom that has forgotten its own name.",
        "The fog remembers every soul London has abandoned.",
        "Your path will lead you to the place where the city began."
    ],
    "The Red Veil": [
        "Every secret leaves a trace. I merely follow the colour of it.",
        "You should be careful whom you trust after sundown.",
        "The old families are not as powerless as they appear."
    ],
    "The Pale Surgeon": [
        "The body is only the beginning of a much older mystery.",
        "I have studied the strange things that stir beneath London.",
        "Some doors were sealed for reasons that no living person remembers."
    ],
    "The Crimson Oath": [
        "Blood remembers the promises that families try to bury.",
        "The Crimson Core is older than the oldest London house.",
        "A bloodline can be a blessing, or a chain."
    ],
    "The Fallen Noble": [
        "A crown is only a relic until someone dares to claim it.",
        "The Cursed Crown has outlived every family that wore it.",
        "The old aristocracy did not surrender its secrets."
    ],
    "The White Reaper": [
        "Every soul leaves an echo in the streets of this city.",
        "The Hollow Soul is not empty; it is waiting.",
        "Listen closely when the fog falls silent."
    ],
    "The Masked": [
        "A face is a story. Mine was taken by the void.",
        "The Void Fragment opens doors that should not exist.",
        "You cannot recognise what has no fixed shape."
    ],
    "The Mechanist": [
        "Flesh is imperfect. London can be rebuilt.",
        "The Artificial Core powers more than a machine.",
        "Every gear has a purpose, even when its maker is forgotten."
    ],
    "The Fallen Angel": [
        "The heavens cast down what they could not control.",
        "The Fallen Halo still carries a trace of its first light.",
        "Do not mistake a broken wing for a harmless one."
    ]
}


var dialogues := {
    "CALM": [
        "Good evening, stranger.",
        "London has been rather quiet today.",
        "The weather is dreadful, isn't it?"
    ],
    "AFRAID": [
        "Please stay away from me!",
        "I don't want any trouble.",
        "Someone, help!"
    ],
    "CURIOUS": [
        "Who are you, stranger?",
        "You seem rather unusual.",
        "I have never seen someone like you."
    ],
    "FRIENDLY": [
        "Good to see you again!",
        "Welcome back, friend.",
        "It is always good to see a kind soul."
    ],
    "SUSPICIOUS": [
        "I don't trust you.",
        "What do you want from me?",
        "I am keeping an eye on you."
    ]
}


func _ready() -> void:
    home_x = position.x
    home_position = position
    work_position = home_position + _occupation_work_offset()
    # Stable IDs are assigned by main.gd before this node enters the scene tree.
    # Story and villain anchors never use the civilian wandering system.
    is_fixed_story_anchor = name.begins_with("story_") or name.begins_with("villain_")
    if not is_fixed_story_anchor:
        randomize()
    set_personality()
    if is_fixed_story_anchor:
        wander_direction = Vector2.DOWN
        routine = "RESTING"
    else:
        wander_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
        if wander_direction == Vector2.ZERO:
            wander_direction = Vector2.RIGHT
    _create_character_sprite()
    queue_redraw()


func set_personality() -> void:
    # Named story characters keep a consistent personality across sessions.
    match npc_name:
        "Alistair Crowe":
            personality = "SUSPICIOUS"
        "Lady Eleanor":
            personality = "SUSPICIOUS"
        "The Hollow King":
            personality = "SUSPICIOUS"
        "The Red Veil":
            personality = "SUSPICIOUS"
        "The Pale Surgeon":
            personality = "SUSPICIOUS"
        "The Crimson Oath":
            personality = "SUSPICIOUS"
        "The Fallen Noble":
            personality = "SUSPICIOUS"
        "The White Reaper":
            personality = "SUSPICIOUS"
        "The Masked":
            personality = "SUSPICIOUS"
        "The Mechanist":
            personality = "SUSPICIOUS"
        "The Fallen Angel":
            personality = "SUSPICIOUS"
        "Arthur Whitmore":
            personality = "SUSPICIOUS"
        "Edmund Graves":
            personality = "SUSPICIOUS"
        "Isabel Moore":
            personality = "SUSPICIOUS"
        "Henry Doyle":
            personality = "SUSPICIOUS"
        "William Ashford":
            personality = "FRIENDLY"
        "Martha Bell":
            personality = "FRIENDLY"
        "Clara Whitlock":
            personality = "FRIENDLY"
        "Thomas Blackwood":
            personality = "NORMAL"
        "Samuel Finch":
            personality = "NORMAL"
        "Jonas Reed":
            personality = "NORMAL"
        _:
            var personalities := [
                "NORMAL",
                "FRIENDLY",
                "SHY",
                "SUSPICIOUS"
            ]
            personality = personalities.pick_random()


func set_world_weather(new_weather: String) -> void:
    if new_weather in ["CLEAR", "FOG", "RAIN", "STORM"]:
        current_weather = new_weather

func set_city_time(hour: float, is_day: bool) -> void:
    if is_fixed_story_anchor:
        return
    var next_routine := "RESTING"
    match occupation:
        "GUARD":
            next_routine = "RESTING"
        "MERCHANT":
            next_routine = "WORKING" if hour >= 7.0 and hour < 20.0 else "RESTING"
        "DOCTOR":
            next_routine = "WORKING" if hour >= 6.0 and hour < 22.0 else "RESTING"
        "NOBLE":
            next_routine = "RESTING" if hour >= 23.0 or hour < 7.0 else "WALKING"
        _:
            next_routine = "WORKING" if hour >= 7.0 and hour < 19.0 else "RESTING"
    if next_routine != scheduled_routine:
        scheduled_routine = next_routine
        routine_clock = 0.0
        routine = scheduled_routine


func set_city_activity(is_raining: bool, event_state: String) -> void:
    # Fixed story anchors never enter ambient civilian routines.
    if is_fixed_story_anchor:
        return
    if is_raining:
        routine = "SEEKING_SHELTER"
    elif event_state == "MARKET_GATHERING":
        routine = "MARKET_GATHERING"
    elif event_state == "GUARD_PATROL":
        routine = "RESTING" if occupation == "GUARD" else scheduled_routine
    else:
        routine = scheduled_routine


func set_story_anchor_position(new_position: Vector2) -> void:
    if not is_fixed_story_anchor:
        return
    home_position = new_position
    home_x = new_position.x
    position = new_position


func set_occupation(job: String) -> void:
    occupation = job

    match occupation:
        "WORKER":
            clothes = Color(0.32, 0.25, 0.22)
        "MERCHANT":
            clothes = Color(0.25, 0.32, 0.38)
        "GUARD":
            clothes = Color(0.18, 0.22, 0.30)
        "DOCTOR":
            clothes = Color(0.65, 0.65, 0.58)
        "NOBLE":
            clothes = Color(0.35, 0.22, 0.38)

    _refresh_character_frames()
    queue_redraw()


func react_to_player(form: String) -> void:
    if form == "THE ABYSS":
        fear = minf(fear + 20.0, 100.0)
    elif form == "THE RADIANT":
        trust = minf(trust + 10.0, 100.0)

    update_mood()


func react_to_action(action: String) -> void:
    match action:
        "HELP":
            help_count += 1
            trust = minf(trust + 20.0, 100.0)
            fear = maxf(fear - 15.0, 0.0)

        "CRIME":
            crime_count += 1
            fear = minf(fear + 25.0, 100.0)
            trust = maxf(trust - 20.0, 0.0)

            has_seen_crime = true

            if occupation != "GUARD" and not has_reported_crime:
                report_timer = report_delay

            # Authored story characters never use civilian flee behavior.
            # A future story sequence must move them explicitly through a dedicated event.
            if not is_fixed_story_anchor:
                escape_direction = (global_position - home_position).normalized()

                if escape_direction == Vector2.ZERO:
                    escape_direction = Vector2.RIGHT

                escape_time = 3.0

        "TALK":
            talk_count += 1
            trust = minf(trust + 2.0, 100.0)

    update_mood()


func update_mood() -> void:
    var old_mood := mood

    if fear >= 40.0:
        mood = "AFRAID"
    elif trust >= 40.0:
        mood = "FRIENDLY"
    elif crime_count > help_count and crime_count > 0:
        mood = "SUSPICIOUS"
    elif personality == "SHY" and trust < 20.0:
        mood = "CURIOUS"
    elif personality == "SUSPICIOUS" and trust < 30.0:
        mood = "SUSPICIOUS"
    else:
        mood = "CALM"

    if old_mood != mood:
        mood_changed.emit(mood)

    queue_redraw()


func interact() -> void:
    is_interacting = true
    talk_animation_time = 1.2

    var available_dialogues: Array
    if special_dialogues.has(npc_name):
        available_dialogues = special_dialogues[npc_name]
    else:
        available_dialogues = dialogues.get(
            mood,
            dialogues["CALM"]
        )

    dialogue_requested.emit(
        npc_name,
        available_dialogues.pick_random()
    )
    _emit_special_role()


func end_interaction() -> void:
    is_interacting = false


func get_memory_summary() -> String:
    return "Helped: %d | Crimes witnessed: %d | Talks: %d" % [
        help_count,
        crime_count,
        talk_count
    ]


# CITIZEN REPORT SYSTEM

func report_crime() -> void:
    if not has_seen_crime:
        return

    if has_reported_crime:
        return

    if occupation == "GUARD":
        return

    has_reported_crime = true
    report_timer = 0.0

    crime_reported.emit(npc_name)


# GUARD SYSTEM

func alert_guard(target: Node2D) -> void:
    if occupation != "GUARD":
        return

    if not is_instance_valid(target):
        return

    guard_target = target
    guard_alerted = true
    guard_alert_time = 15.0

    mood = "SUSPICIOUS"
    mood_changed.emit(mood)

    queue_redraw()


func stop_guard_alert() -> void:
    guard_alerted = false
    guard_target = null
    guard_alert_time = 0.0


func update_guard(delta: float) -> void:
    if not is_instance_valid(guard_target):
        stop_guard_alert()
        return

    guard_alert_time -= delta

    if guard_alert_time <= 0.0:
        stop_guard_alert()
        return

    var distance := global_position.distance_to(
        guard_target.global_position
    )

    if distance > 420.0:
        stop_guard_alert()
        return

    if distance > 38.0:
        var direction := (guard_target.global_position - global_position).normalized()
        wander_direction = direction
        position += direction * guard_speed * delta


func _process(delta: float) -> void:
    walk_clock += delta
    routine_clock += delta

    if report_cooldown > 0.0:
        report_cooldown -= delta

    if report_timer > 0.0:
        report_timer -= delta

        if report_timer <= 0.0:
            report_crime()

    # Every canonical story/villain anchor is immovable by civilian AI.
    # Only a dedicated scripted story event may change its position.
    if occupation == "GUARD":
        # City guards are stationary sentries; they no longer spin or patrol around their post.
        guard_alerted = false
        guard_target = null
        guard_alert_time = 0.0
        escape_time = 0.0
        routine = "RESTING"
        position = home_position
    elif is_fixed_story_anchor:
        guard_alerted = false
        guard_target = null
        guard_alert_time = 0.0
        escape_time = 0.0
        routine = "RESTING"
        position = home_position
    elif guard_alerted:
        update_guard(delta)

    elif escape_time > 0.0:
        escape_time -= delta

        if not is_interacting:
            wander_direction = escape_direction
            position += escape_direction * movement_speed * 2.0 * delta

    elif not is_interacting:
        update_routine(delta)

    if talk_animation_time > 0.0:
        talk_animation_time = maxf(0.0, talk_animation_time - delta)

    if character_sprite != null:
        var walking := occupation != "GUARD" and (guard_alerted or escape_time > 0.0 or routine == "WALKING")
        var movement_phase := walk_clock * 8.0
        if talk_animation_time > 0.0:
            character_sprite.play("talk")
            character_sprite.position = Vector2(0.0, -8.0 + roundf(sin(walk_clock * 13.0) * 1.0))
            character_sprite.rotation = 0.0
        elif walking:
            character_sprite.play("walk")
            character_sprite.position = Vector2(
                roundf(sin(movement_phase) * 1.0),
                -8.0 + roundf(absf(sin(movement_phase)) * 1.2)
            )
            character_sprite.rotation = 0.0
        else:
            character_sprite.play("idle")
            character_sprite.position = Vector2(0.0, -8.0 + roundf(sin(walk_clock * 2.1) * 0.5))
            character_sprite.rotation = 0.0
        if occupation != "GUARD":
            character_sprite.flip_h = wander_direction.x < 0.0
        if mood == "AFRAID":
            character_sprite.modulate = Color(1.0, 0.78, 0.78)
        elif mood == "FRIENDLY":
            character_sprite.modulate = Color(0.82, 1.0, 0.84)
        else:
            character_sprite.modulate = Color.WHITE

    queue_redraw()


func _occupation_work_offset() -> Vector2:
    match occupation:
        "MERCHANT":
            return Vector2(38.0, -8.0)
        "DOCTOR":
            return Vector2(-30.0, -10.0)
        "GUARD":
            return Vector2(0.0, -34.0)
        "NOBLE":
            return Vector2(22.0, 16.0)
        _:
            return Vector2(28.0, 0.0)


func update_routine(delta: float) -> void:
    if occupation == "GUARD":
        routine = "RESTING"
        position = home_position
        return

    # Named story characters stay at their authored narrative locations.
    if is_fixed_story_anchor:
        routine = "RESTING"
        position = home_position
        return

    # Weather and city events temporarily override the occupation schedule.
    if routine == "SEEKING_SHELTER":
        var shelter_direction := home_position - position
        if shelter_direction.length() > 8.0:
            position += shelter_direction.normalized() * movement_speed * 1.35 * delta
        return
    if routine == "MARKET_GATHERING" or routine == "ALERT_PATROL":
        var activity_radius := 115.0 if routine == "MARKET_GATHERING" else 155.0
        if position.distance_to(home_position) >= activity_radius:
            wander_direction = (home_position - position).normalized()
        elif randf() < delta * 0.45:
            wander_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
        if wander_direction != Vector2.ZERO:
            position += wander_direction * movement_speed * delta
        return

    if routine == "WORKING":
        position = position.move_toward(work_position, movement_speed * delta)
        return
    if routine == "RESTING":
        position = position.move_toward(home_position, movement_speed * delta)
        return

    if routine == "WALKING":
        var weather_speed_multiplier := 1.0
        if current_weather == "FOG":
            weather_speed_multiplier = 0.9
        elif current_weather == "RAIN":
            weather_speed_multiplier = 0.78
        elif current_weather == "STORM":
            weather_speed_multiplier = 0.58
        position += wander_direction * movement_speed * weather_speed_multiplier * delta

        if position.distance_to(home_position) >= 65.0:
            wander_direction = (home_position - position).normalized()
        elif position.distance_to(home_position) < 12.0:
            # Pick a new two-dimensional route while remaining in the home area.
            wander_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
            if wander_direction == Vector2.ZERO:
                wander_direction = Vector2.RIGHT


func _create_character_sprite() -> void:
    character_sprite = AnimatedSprite2D.new()
    character_sprite.name = "CharacterSprite"
    character_sprite.position = Vector2(0, -8)
    character_sprite.scale = Vector2(1.14, 1.14)
    character_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    add_child(character_sprite)
    _refresh_character_frames()


func _refresh_character_frames() -> void:
    if character_sprite == null:
        return
    var frames := SpriteFrames.new()
    var special_row := -1
    match npc_name:
        "Alistair Crowe":
            special_row = 0
        "Lady Eleanor":
            special_row = 1
        "The Hollow King":
            special_row = 2
        "The Red Veil":
            special_row = 3
        "The Pale Surgeon":
            special_row = 4
        "The Crimson Oath":
            special_row = 5
        "The Fallen Noble":
            special_row = 6
        "The White Reaper":
            special_row = 7
        "The Masked":
            special_row = 8
        "The Mechanist":
            special_row = 9
        "The Fallen Angel":
            special_row = 10
        "Arthur Whitmore":
            special_row = 11
        "Edmund Graves":
            special_row = 12
        "Isabel Moore":
            special_row = 13
        "Henry Doyle":
            special_row = 14
        "William Ashford":
            special_row = 15
        "Martha Bell":
            special_row = 16
        "Clara Whitlock":
            special_row = 17
        "Thomas Blackwood":
            special_row = 18
        "Samuel Finch":
            special_row = 19
        "Jonas Reed":
            special_row = 20

    var atlas: Texture2D
    var row := 0
    if special_row >= 0:
        atlas = load("res://assets/characters/special_atlas.svg") as Texture2D
        row = special_row
    else:
        atlas = load("res://assets/characters/npc_gothic_atlas.svg") as Texture2D
        match occupation:
            "MERCHANT", "NOBLE":
                row = 1
            "GUARD":
                row = 2
            "DOCTOR":
                row = 3
            _:
                row = 0
    frames.add_animation("idle")
    frames.set_animation_loop("idle", true)
    frames.set_animation_speed("idle", 3.5)
    frames.add_frame("idle", _npc_atlas_frame(atlas, 0, row))
    frames.add_frame("idle", _npc_atlas_frame(atlas, 0, row))
    frames.add_animation("walk")
    frames.set_animation_loop("walk", true)
    frames.set_animation_speed("walk", 8.0)
    for frame_index in range(1, 6):
        frames.add_frame("walk", _npc_atlas_frame(atlas, frame_index, row))

    frames.add_animation("talk")
    frames.set_animation_loop("talk", true)
    frames.set_animation_speed("talk", 4.0)
    for frame_index in [0, 1, 0, 1]:
        frames.add_frame("talk", _npc_atlas_frame(atlas, frame_index, row))

    character_sprite.sprite_frames = frames
    character_sprite.play("idle")


func _npc_atlas_frame(atlas: Texture2D, column: int, row: int) -> AtlasTexture:
    var frame := AtlasTexture.new()
    frame.atlas = atlas
    frame.region = Rect2(column * 96, row * 96, 96, 96)
    return frame



func _emit_special_role() -> void:
    match npc_name:
        "Alistair Crowe":
            special_interaction.emit(
                "ARCHIVE_CLUE",
                "Alistair has revealed a lead about the old London records."
            )
        "Lady Eleanor":
            special_interaction.emit(
                "NOBLE_WARNING",
                "Lady Eleanor has warned you about the old families."
            )
        "The Hollow King":
            special_interaction.emit(
                "ORIGIN_HINT",
                "The Hollow King has hinted at the forgotten origins beneath London."
            )
        "The Red Veil":
            special_interaction.emit(
                "FAMILY_SECRET",
                "The Red Veil has exposed a secret tied to London's noble families."
            )
        "The Pale Surgeon":
            special_interaction.emit(
                "UNDERCITY_HINT",
                "The Pale Surgeon has shared a clue about the sealed places below the city."
            )
        "The Crimson Oath":
            special_interaction.emit("BLOODLINE_ORIGIN", "The Crimson Oath has revealed a trace of the Crimson Core.")
        "The Fallen Noble":
            special_interaction.emit("RELIC_ORIGIN", "The Fallen Noble has revealed a clue about the Cursed Crown.")
        "The White Reaper":
            special_interaction.emit("SOUL_ORIGIN", "The White Reaper has revealed a clue about the Hollow Soul.")
        "The Masked":
            special_interaction.emit("VOID_ORIGIN", "The Masked has revealed a clue about the Void Fragment.")
        "The Mechanist":
            special_interaction.emit("TECHNOLOGY_ORIGIN", "The Mechanist has revealed a clue about the Artificial Core.")
        "The Fallen Angel":
            special_interaction.emit("CELESTIAL_ORIGIN", "The Fallen Angel has revealed a clue about the Fallen Halo.")
