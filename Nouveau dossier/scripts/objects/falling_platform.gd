extends AnimatableBody2D

@export var fall_delay := 0.5      # temps de tremblement avant la chute
@export var fall_distance := 800.0
@export var fall_duration := 1.0

var triggered := false

# appelée par Bingo quand il marche dessus
func on_player_stepped() -> void:
	if triggered:
		return
	triggered = true
	_fall()

func _fall() -> void:
	var start := position
	var shake := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in 4:
		shake.tween_property(self, "position:x", start.x + 3.0, fall_delay / 8.0)
		shake.tween_property(self, "position:x", start.x - 3.0, fall_delay / 8.0)
	shake.tween_property(self, "position:x", start.x, 0.01)
	await shake.finished
	var fall := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	fall.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(self, "position:y", start.y + fall_distance, fall_duration)
	await fall.finished
	queue_free()
