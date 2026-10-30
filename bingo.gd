extends CharacterBody2D

const SPEED = 250.0
const JUMP_VELOCITY = -500.0
const GRAVITY = 980.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("left", "right")
	velocity.x = direction * SPEED

	move_and_slide()

	if not is_on_floor():
		if velocity.y < 0:
			animated_sprite.play("Jump")
		else:
			animated_sprite.play("Jump")
	elif direction != 0:
		animated_sprite.play("Run")
		animated_sprite.flip_h = direction < 0
	else:
		animated_sprite.play("Idle")
