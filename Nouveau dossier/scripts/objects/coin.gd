extends Area2D

const COLLECT_DISTANCE := 25.0   # distance à partir de laquelle la pièce attirée est collectée

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sound: AudioStreamPlayer = $CoinSound

var collected := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if collected or not GameData.is_magnet_active():
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	# On vise le centre du corps de Bingo (sa zone de collision), pas l'origine du nœud
	var shape := player.get_node("CollisionShape2D") as Node2D
	var to_player := shape.global_position - global_position
	var dist := to_player.length()
	if dist > GameData.MAGNET_RADIUS:
		return
	if dist <= COLLECT_DISTANCE:
		_collect()
	else:
		global_position += to_player.normalized() * minf(GameData.MAGNET_SPEED * delta, dist)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_collect()

func _collect() -> void:
	if collected:
		return
	collected = true
	GameData.add_coin()
	sprite.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	sound.play()
	await sound.finished
	queue_free()
