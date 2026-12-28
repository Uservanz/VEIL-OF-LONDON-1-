
extends Node2D

signal dialogue_requested(npc_name: String, dialogue: String)
signal mood_changed(new_mood: String)

var npc_name := "London Citizen"
var occupation := "WORKER"
var personality := "NORMAL"

var mood := "CALM"
var reaction_time := 0.0

var trust := 0.0
var fear := 0.0

var help_count := 0
var crime_count := 0
var talk_count := 0

var home_x := 0.0
var wander_direction := 1.0
var walk_clock := 0.0
var routine_clock := 0.0

var movement_speed := 12.0
var routine := "WORKING"
var is_interacting := false

var clothes := Color(0.32, 0.25, 0.22)

var escape_direction := 1.0
var escape_time := 0.0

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
    randomize()
    set_personality()
    queue_redraw()


func set_personality() -> void:
    var personalities = [
        "NORMAL",
        "FRIENDLY",
        "SHY",
        "SUSPICIOUS"
    ]

    personality = personalities.pick_random()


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

    queue_redraw()


func react_to_player(form: String) -> void:
    reaction_time = 3.0

    if form == "THE ABYSS":
        fear = minf(fear + 20.0, 100.0)
        mood = "AFRAID"

    elif form == "THE RADIANT":
        trust = minf(trust + 10.0, 100.0)
        mood = "CURIOUS"

    else:
        update_mood()

    mood_changed.emit(mood)
    queue_redraw()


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

            escape_direction = signf(position.x - home_x)
            if escape_direction == 0.0:
                escape_direction = 1.0
            escape_time = 3.0

        "TALK":
            talk_count += 1
            trust = minf(trust + 2.0, 100.0)

    reaction_time = 3.0
    update_mood()


func update_mood() -> void:
    var old_mood = mood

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
    reaction_time = 4.0

    update_mood()

    var available_dialogues = dialogues.get(mood, dialogues["CALM"])
    var selected_dialogue = available_dialogues.pick_random()

    dialogue_requested.emit(npc_name, selected_dialogue)


func end_interaction() -> void:
    is_interacting = false


func get_memory_summary() -> String:
    return "Helped: %d | Crimes witnessed: %d | Talks: %d" % [
        help_count,
        crime_count,
        talk_count
    ]


func _process(delta: float) -> void:
    walk_clock += delta
    routine_clock += delta

    if reaction_time > 0.0:
        reaction_time = maxf(reaction_time - delta, 0.0)

    if escape_time > 0.0:
        escape_time -= delta

        if not is_interacting:
            position.x += escape_direction * movement_speed * 2.0 * delta

    elif reaction_time <= 0.0 and not is_interacting:
        update_routine(delta)

    queue_redraw()


func update_routine(delta: float) -> void:
    if routine_clock >= 20.0:
        routine_clock = 0.0

        match routine:
            "WORKING":
                routine = "RESTING"
            "RESTING":
                routine = "WALKING"
            "WALKING":
                routine = "WORKING"

    match routine:
        "WORKING":
            pass

        "RESTING":
            pass

        "WALKING":
            position.x += wander_direction * movement_speed * delta

            if absf(position.x - home_x) >= 65.0:
                wander_direction *= -1.0


func _draw() -> void:
    var body_color = clothes

    if mood == "AFRAID":
        body_color = Color(0.28, 0.16, 0.20)
    elif mood == "CURIOUS":
        body_color = Color(0.38, 0.36, 0.20)
    elif mood == "FRIENDLY":
        body_color = Color(0.25, 0.38, 0.28)
    elif mood == "SUSPICIOUS":
        body_color = Color(0.30, 0.24, 0.16)

    # Head
    draw_rect(
        Rect2(-7, -36, 14, 13),
        Color(0.68, 0.49, 0.36)
    )

    # Body
    draw_rect(
        Rect2(-9, -23, 18, 19),
        body_color
    )

    # Hat
    draw_rect(
        Rect2(-10, -40, 20, 5),
        Color(0.08, 0.07, 0.08)
    )

    draw_rect(
        Rect2(-7, -46, 14, 7),
        Color(0.08, 0.07, 0.08)
    )

    # Legs
    draw_rect(
        Rect2(-8, -4, 6, 4),
        Color(0.12, 0.10, 0.10)
    )

    draw_rect(
        Rect2(2, -4, 6, 4),
        Color(0.12, 0.10, 0.10)
    )

    # Mood indicator
    if mood == "AFRAID":
        draw_circle(Vector2(0, -53), 3, Color(0.9, 0.25, 0.2))
    elif mood == "CURIOUS":
        draw_circle(Vector2(0, -53), 3, Color(0.95, 0.82, 0.35))
    elif mood == "FRIENDLY":
        draw_circle(Vector2(0, -53), 3, Color(0.3, 0.9, 0.4))
    elif mood == "SUSPICIOUS":
        draw_circle(Vector2(0, -53), 3, Color(0.9, 0.55, 0.2))
