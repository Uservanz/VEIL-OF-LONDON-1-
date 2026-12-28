extends Node2D

var mood := "CALM"
var reaction_time := 0.0
var wander_direction := 1
var home_x := 0.0
var walk_clock := 0.0

func _ready() -> void:
	home_x = position.x
	queue_redraw()

func react_to_player(form: String) -> void:
	reaction_time = 2.5
	if form == "THE ABYSS":
		mood = "AFRAID"
	elif form == "THE RADIANT":
		mood = "CURIOUS"
	else:
		mood = "CALM"
	queue_redraw()

func _process(delta: float) -> void:
	walk_clock += delta
	if reaction_time > 0:
		reaction_time -= delta
	else:
		position.x += sin(walk_clock*0.7)*5.0*delta
	queue_redraw()

func _draw() -> void:
	var clothes := Color(0.32,0.25,0.22)
	if mood == "AFRAID":
		clothes = Color(0.28,0.16,0.20)
	elif mood == "CURIOUS":
		clothes = Color(0.38,0.36,0.20)
	draw_rect(Rect2(-7,-36,14,13),Color(0.68,0.49,0.36))
	draw_rect(Rect2(-9,-23,18,19),clothes)
	draw_rect(Rect2(-10,-40,20,5),Color(0.08,0.07,0.08))
	draw_rect(Rect2(-7,-46,14,7),Color(0.08,0.07,0.08))
	draw_rect(Rect2(-8,-4,6,4),Color(0.12,0.10,0.10))
	draw_rect(Rect2(2,-4,6,4),Color(0.12,0.10,0.10))
	if mood == "AFRAID":
		draw_circle(Vector2(0,-53),3,Color(0.9,0.25,0.2))
	elif mood == "CURIOUS":
		draw_circle(Vector2(0,-53),3,Color(0.95,0.82,0.35))
