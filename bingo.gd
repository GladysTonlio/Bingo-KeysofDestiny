
extends CharacterBody2D

const SPEED = 250.0
const JUMP_VELOCITY = -700.0
const GRAVITY = 980.0

func _physics_process(delta: float) -> void:
	# Gravité : Bingo tombe lorsqu'il est en l'air
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Saut avec la barre d'espace
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Déplacement gauche / droite
	var direction := Input.get_axis("left", "right")
	velocity.x = direction * SPEED

	# Appliquer le mouvement et les collisions
	move_and_slide()
