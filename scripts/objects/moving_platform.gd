extends AnimatableBody2D

@export var distance := 300.0   # distance parcourue, en pixels
@export var duration := 3.0     # durée d'un aller, en secondes
@export var go_up := false      # coché : la plateforme part vers le haut

func _ready() -> void:
	var start_y := position.y
	var target_y := start_y - distance if go_up else start_y + distance
	var tween := create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", target_y, duration)
	tween.tween_property(self, "position:y", start_y, duration)
