extends CharacterBody2D

const SPEED = 250.0
const JUMP_VELOCITY = -550.0
const GRAVITY = 980.0
const FALL_LIMIT = 800.0   # si Bingo descend plus bas que ça (position Y du monde), il meurt
const RESPAWN_DELAY = 0.8  # durée de l'animation de mort avant l'écran « Recommencer »
const ICE_ACCEL = 650.0     # sur la glace : accélération lente...
const ICE_FRICTION = 260.0  # ...et freinage lent (Bingo glisse)
const GAME_OVER_SCENE = preload("res://scenes/ui/game_over.tscn")

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var lose_sound: AudioStreamPlayer = $LoseSound

var is_dead := false
var on_ice := false

func _physics_process(delta: float) -> void:
	animated_sprite.modulate = Color(0.7, 1.0, 0.7) if GameData.is_jump_boost_active() else Color.WHITE
	if is_dead:
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY * GameData.jump_multiplier()
		jump_sound.play()

	var direction := Input.get_axis("left", "right")
	if on_ice and is_on_floor():
		var rate := ICE_ACCEL if direction != 0 else ICE_FRICTION
		velocity.x = move_toward(velocity.x, direction * SPEED, rate * delta)
	else:
		velocity.x = direction * SPEED

	move_and_slide()

	on_ice = false

	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
		if collider and collider.is_in_group("ice") and collision.get_normal().y < -0.7:
			on_ice = true
		if collider and collider.has_method("on_player_stepped") and collision.get_normal().y < -0.7:
			collider.on_player_stepped()

	if not is_on_floor():
		animated_sprite.play("Jump")
	elif direction != 0:
		animated_sprite.play("Run")
	else:
		animated_sprite.play("Idle")

	if direction != 0:
		animated_sprite.flip_h = direction < 0

	if global_position.y > FALL_LIMIT:
		die()

# À appeler depuis n'importe où : chute, lave, ennemi...  (ex: body.die())
func die(delay: float = RESPAWN_DELAY) -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	animated_sprite.play("Dead")
	lose_sound.play()
	await get_tree().create_timer(delay).timeout
	get_tree().current_scene.add_child(GAME_OVER_SCENE.instantiate())
