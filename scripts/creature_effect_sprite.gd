extends AnimatedSprite2D
## Deterministic four-frame creature and supernatural-effect sprite player.
@export_range(0, 7, 1) var atlas_row: int = 0
@export_range(1.0, 24.0, 0.5) var playback_fps: float = 7.0
@export_range(0, 3, 1) var start_frame: int = 0
@export var play_on_ready: bool = true
const ATLAS_PATH := "res://assets/characters/creature_effect_atlas.svg"
const CELL := 96
func _ready() -> void:
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    centered = true
    var atlas := load(ATLAS_PATH) as Texture2D
    if atlas == null:
        push_error("Missing creature/effect atlas: " + ATLAS_PATH)
        return
    var frames := SpriteFrames.new()
    frames.add_animation("loop")
    frames.set_animation_loop("loop", true)
    frames.set_animation_speed("loop", playback_fps)
    for column in range(4):
        var frame_texture := AtlasTexture.new()
        frame_texture.atlas = atlas
        frame_texture.region = Rect2i(column * CELL, atlas_row * CELL, CELL, CELL)
        frames.add_frame("loop", frame_texture)
    sprite_frames = frames
    frame = start_frame
    if play_on_ready:
        play("loop")
    else:
        stop()
