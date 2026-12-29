extends Sprite2D
## Shared 4x4 environment atlas: one stable row per animated prop.
@export_range(0, 3, 1) var animation_row: int = 0
@export_range(1.0, 12.0, 0.5) var frames_per_second: float = 5.0
var _frame_clock := 0.0

func _ready() -> void:
	texture = load("res://assets/environment/environment_atlas.svg")
	hframes = 4
	vframes = 4
	frame_coords = Vector2i(0, animation_row)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = true
	scale = Vector2(1.35, 1.35)

func _process(delta: float) -> void:
	_frame_clock += delta
	var frame_duration := 1.0 / maxf(frames_per_second, 1.0)
	if _frame_clock >= frame_duration:
		_frame_clock = fposmod(_frame_clock, frame_duration)
		frame_coords = Vector2i((int(frame_coords.x) + 1) % 4, animation_row)
