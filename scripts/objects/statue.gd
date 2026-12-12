extends Area2D

@export var trigger_half_width := 70.0  # distance horizontale qui déclenche la chute
@export var fall_distance := 400.0      # de combien la statue tombe, jusqu'au sol
@export var fall_duration := 0.6
@export var shake_time := 0.3

var triggered := false
var falling := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(_delta: float) -> void:
	if triggered:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var shape: Node2D = player.get_node("CollisionShape2D")
	var below := shape.global_position.y > global_position.y
	if below and absf(shape.global_position.x - global_position.x) < trigger_half_width:
		triggered = true
		_fall()

func _fall() -> void:
	var start := position
	var shake := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in 4:
		shake.tween_property(self, "position:x", start.x + 3.0, shake_time / 8.0)
		shake.tween_property(self, "position:x", start.x - 3.0, shake_time / 8.0)
	shake.tween_property(self, "position:x", start.x, 0.01)
	await shake.finished
	falling = true
	var drop := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	drop.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_property(self, "position:y", start.y + fall_distance, fall_duration)
	await drop.finished
	falling = false

func _on_body_entered(body: Node2D) -> void:
	if falling and body.is_in_group("player") and body.has_method("take_hit"):
		body.take_hit(global_position.x)
