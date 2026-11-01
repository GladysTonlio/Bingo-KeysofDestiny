extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sound: AudioStreamPlayer = $CoinSound

var collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("player"):
		return
	collected = true
	GameData.add_coin()
	sprite.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	sound.play()
	await sound.finished
	queue_free()
