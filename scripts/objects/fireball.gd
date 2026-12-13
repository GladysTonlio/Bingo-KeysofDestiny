extends Area2D

@export var jump_height := 300.0   # hauteur de l'arc en pixels
@export var arc_width := 250.0     # distance horizontale ; négatif = vers la gauche
@export var rise_time := 0.6       # durée de la montée (la descente dure pareil)
@export var interval := 4.0        # pause entre deux sauts, en secondes
@export var start_delay := 0.0     # décalage au démarrage

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var start_pos := Vector2.ZERO
var last_pos := Vector2.ZERO
var flying := false

func _ready() -> void:
	start_pos = position
	body_entered.connect(_on_body_entered)
	_hide_in_lava()
	_loop()

func _loop() -> void:
	await get_tree().create_timer(start_delay).timeout
	while true:
		await get_tree().create_timer(interval).timeout
		await _jump()

func _jump() -> void:
	position = start_pos
	last_pos = position
	flying = true
	show()
	set_deferred("monitoring", true)

	var tw := create_tween().set_parallel(true)
	# horizontal : vitesse constante pendant tout le saut
	tw.tween_property(self, "position:x", start_pos.x + arc_width, rise_time * 2.0)
	# vertical : monte (ralentit en haut), puis redescend (accélère)
	tw.tween_property(self, "position:y", start_pos.y - jump_height, rise_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", start_pos.y, rise_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN).set_delay(rise_time)
	await tw.finished

	flying = false
	_hide_in_lava()

func _process(_delta: float) -> void:
	if not flying:
		return
	# oriente la boule selon sa direction : tête devant, traînée derrière
	var v := position - last_pos
	last_pos = position
	if v.length() > 0.01:
		sprite.rotation = v.angle() + PI / 2.0

func _hide_in_lava() -> void:
	hide()
	set_deferred("monitoring", false)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_hit"):
		body.take_hit(global_position.x)
