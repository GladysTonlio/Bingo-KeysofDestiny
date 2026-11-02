extends CharacterBody2D

const SPEED := 60.0
const GRAVITY := 980.0
const BOUNCE := -350.0

var direction := -1
var dead := false
var turn_cooldown := 0.0

@onready var sprite: AnimatedSprite2D = $Walk
@onready var floor_check: RayCast2D = $FloorCheck
@onready var hitbox: Area2D = $HitBox
@onready var stomp_sound: AudioStreamPlayer = $StompSound

func _ready() -> void:
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	_update_direction()

func _physics_process(delta: float) -> void:
	if dead:
		return
	if turn_cooldown > 0.0:
		turn_cooldown -= delta
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif turn_cooldown <= 0.0 and (is_on_wall() or not floor_check.is_colliding()):
		direction *= -1
		turn_cooldown = 0.3
		_update_direction()
	velocity.x = direction * SPEED
	move_and_slide()

func _update_direction() -> void:
	sprite.flip_h = direction > 0   # inverse cette ligne si ton ennemi regarde du mauvais côté
	floor_check.position.x = abs(floor_check.position.x) * direction
	floor_check.force_raycast_update()

func _on_hitbox_body_entered(body: Node2D) -> void:
	print("HitBox touchée par : ", body.name)
	if dead or not body.is_in_group("player"):
		return
	var bingo_shape: CollisionShape2D = body.get_node("CollisionShape2D")
	var bingo_feet: float = bingo_shape.global_position.y + bingo_shape.shape.height / 2.0
	var from_above: bool = body.velocity.y > 0 and bingo_feet < $CollisionShape2D.global_position.y
	if from_above:
		_get_stomped(body)
	else:
		body.die()

func _get_stomped(body: Node2D) -> void:
	dead = true
	body.velocity.y = BOUNCE
	sprite.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	hitbox.set_deferred("monitoring", false)
	stomp_sound.play()
	await stomp_sound.finished
	queue_free()
