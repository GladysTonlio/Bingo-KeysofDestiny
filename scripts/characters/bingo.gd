extends CharacterBody2D

const SPEED = 250.0
const JUMP_VELOCITY = -550.0
const GRAVITY = 980.0
const FALL_LIMIT = 800.0   # si Bingo descend plus bas que ça (position Y du monde), il meurt
const RESPAWN_DELAY = 0.8  # durée de l'animation de mort avant l'écran « Recommencer »
const ICE_ACCEL = 650.0     # sur la glace : accélération lente...
const ICE_FRICTION = 260.0  # ...et freinage lent (Bingo glisse)
const HURT_TIME = 0.35      # durée pendant laquelle Bingo est sonné (pas de contrôle)
const INVULN_TIME = 1.3     # invincibilité après un coup (Bingo clignote)
const KNOCKBACK = Vector2(300.0, -320.0)
const GAME_OVER_SCENE = preload("res://scenes/ui/game_over.tscn")
const HURT_SOUND = preload("res://assets/audio/sfx/sfx_door_locked.wav")

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var lose_sound: AudioStreamPlayer = $LoseSound

var is_dead := false
var on_ice := false
var entering := false   # vrai quand Bingo traverse le portail final
var hurt_time := 0.0
var invuln_time := 0.0
var _base_scale := Vector2.ONE

func _ready() -> void:
	_base_scale = animated_sprite.scale

func _physics_process(delta: float) -> void:
	_update_look(delta)
	if is_dead:
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var direction := 0.0
	if hurt_time > 0.0:
		# Bingo est sonné : pas de contrôle, il est repoussé puis ralentit
		hurt_time -= delta
		velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)
	else:
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY * GameData.jump_multiplier()
			jump_sound.play()

		direction = Input.get_axis("left", "right")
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

# Couleur du sprite : vert avec le booster, rouge quand on est touché, clignotement pendant l'invincibilité
func _update_look(delta: float) -> void:
	if invuln_time > 0.0:
		invuln_time = maxf(invuln_time - delta, 0.0)
	if is_dead:
		animated_sprite.modulate = Color.WHITE
		return
	var c := Color(0.7, 1.0, 0.7) if GameData.is_jump_boost_active() else Color.WHITE
	if hurt_time > 0.0:
		c = Color(1.0, 0.35, 0.35)
	elif invuln_time > 0.0:
		c.a = 0.4 if int(invuln_time * 14.0) % 2 == 0 else 1.0
	animated_sprite.modulate = c

# Bingo reçoit un coup (ennemi, boule de feu, stalactite...) : il perd un coeur, il est repoussé
# et clignote un moment. Plus de coeurs : il meurt. from_x = position X de ce qui le frappe.
func take_hit(from_x: float = NAN) -> void:
	if is_dead or entering or invuln_time > 0.0:
		return
	GameData.add_hit()
	if GameData.health <= 0:
		die()
		return
	hurt_time = HURT_TIME
	invuln_time = INVULN_TIME
	var dir := 1.0
	if not is_nan(from_x):
		dir = 1.0 if global_position.x >= from_x else -1.0
	velocity = Vector2(dir * KNOCKBACK.x, KNOCKBACK.y)
	MusicPlayer.play_sfx(HURT_SOUND)
	# petite déformation « aïe »
	var tw := create_tween()
	tw.tween_property(animated_sprite, "scale", _base_scale * Vector2(1.25, 0.75), 0.07)
	tw.tween_property(animated_sprite, "scale", _base_scale, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# Appelée par le portail : Bingo glisse vers le centre du portail, rapetisse et disparaît.
func enter_portal(target: Vector2) -> void:
	if is_dead or entering:
		return
	entering = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	animated_sprite.play("Idle")
	animated_sprite.modulate = Color.WHITE
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "global_position:x", target.x, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(animated_sprite, "scale", _base_scale * 0.15, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(animated_sprite, "modulate:a", 0.0, 0.9).set_delay(0.2)

# À appeler depuis n'importe où : chute, lave... (ex: body.die()). Tue Bingo même s'il est invincible.
func die(delay: float = RESPAWN_DELAY) -> void:
	if is_dead:
		return
	is_dead = true
	GameData.add_death()
	velocity = Vector2.ZERO
	animated_sprite.play("Dead")
	lose_sound.play()
	await get_tree().create_timer(delay).timeout
	get_tree().current_scene.add_child(GAME_OVER_SCENE.instantiate())
