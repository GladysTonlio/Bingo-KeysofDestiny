extends Area2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var sound: AudioStreamPlayer = get_node_or_null("PickupSound")

var collected := false
var _t := 0.0
var _base_y := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_base_y = sprite.position.y

func _process(delta: float) -> void:
	if collected:
		return
	_t += delta
	sprite.position.y = _base_y + sin(_t * 3.0) * 5.0   # petit flottement

func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("player"):
		return
	collected = true
	GameData.activate_jump_boost()
	sprite.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	if sound:
		sound.play()
		await sound.finished
	queue_free()  
