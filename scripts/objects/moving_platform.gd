extends AnimatableBody2D

@export var distance := 300.0   # distance parcourue vers la droite, en pixels
@export var duration := 3.0     # durée d'un aller, en secondes

func _ready() -> void:
	var start_x := position.x
	var tween := create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:x", start_x + distance, duration)
	tween.tween_property(self, "position:x", start_x, duration)
