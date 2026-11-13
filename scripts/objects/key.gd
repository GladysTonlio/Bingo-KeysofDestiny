extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var sound: AudioStreamPlayer = $KeySound

var collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# petite lévitation
	var tween := create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -10.0, 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", 0.0, 0.7).set_trans(Tween.TRANS_SINE)

func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("player"):
		return
	collected = true
	GameData.add_key()
	sprite.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	sound.play()
	await sound.finished
	queue_free()
