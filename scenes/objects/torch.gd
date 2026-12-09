extends AnimatedSprite2D

func _ready() -> void:
	frame = randi() % sprite_frames.get_frame_count("default")
	frame_progress = randf()
	play()
