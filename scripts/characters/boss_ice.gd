extends CharacterBody2D
# Gardien des glaces : boss facultatif du GDD, devant le portail du niveau 3.
# Il patrouille dans son arène et fait des sauts vers Bingo. Il faut lui sauter dessus
# plusieurs fois (il devient plus rapide) ; le portail reste fermé tant qu'il est là.

signal defeated

const GRAVITY := 900.0
const BOUNCE := -480.0
const WIN_SOUND = preload("res://assets/audio/sfx/sfx_win.wav")

@export var max_hp := 3
@export var min_x := 8420.0      # limites de l'arène (position X du monde)
@export var max_x := 9080.0
@export var walk_speed := 55.0
@export var coin_reward := 10

var hp := 5
var direction := -1
var dead := false
var invuln := 0.0
var jump_timer := 2.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $HitBox
@onready var stomp_sound: AudioStreamPlayer = $StompSound

var _bar_layer: CanvasLayer
var _bar: ProgressBar
var _title: Label
var _base_modulate := Color.WHITE

func _ready() -> void:
	add_to_group("boss")
	hp = max_hp
	_base_modulate = sprite.modulate
	sprite.play()
	_build_bar()

func _build_bar() -> void:
	_bar_layer = CanvasLayer.new()
	_bar_layer.layer = 5
	add_child(_bar_layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_layer.add_child(root)

	_title = Label.new()
	_title.text = "Gardien des glaces"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_title.offset_left = -200
	_title.offset_right = 200
	_title.offset_top = 8
	_title.add_theme_font_size_override("font_size", 24)
	_title.add_theme_color_override("font_color", Color(0.75, 0.92, 1.0))
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_title.add_theme_constant_override("outline_size", 6)
	root.add_child(_title)

	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.max_value = max_hp
	_bar.value = hp
	_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_bar.offset_left = -200
	_bar.offset_right = 200
	_bar.offset_top = 42
	_bar.offset_bottom = 62
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.08, 0.14, 0.85)
	bg.set_border_width_all(2)
	bg.border_color = Color(0.75, 0.92, 1.0)
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.9, 0.2, 0.25)
	fill.set_corner_radius_all(5)
	_bar.add_theme_stylebox_override("background", bg)
	_bar.add_theme_stylebox_override("fill", fill)
	root.add_child(_bar)

	_bar_layer.visible = false

func _process(_delta: float) -> void:
	# la barre de vie n'apparaît que quand Bingo s'approche
	if dead or _bar_layer == null:
		return
	var player := get_tree().get_first_node_in_group("player")
	_bar_layer.visible = player != null and absf(player.global_position.x - global_position.x) < 900.0

func _physics_process(delta: float) -> void:
	if dead:
		return
	if invuln > 0.0:
		invuln = maxf(invuln - delta, 0.0)
		sprite.modulate = _base_modulate if int(invuln * 14.0) % 2 == 0 else Color(1.6, 1.6, 1.6)
	else:
		sprite.modulate = _base_modulate

	var rage := float(max_hp - hp)   # plus il est blessé, plus il est rapide
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.x = direction * (walk_speed + rage * 12.0)
		jump_timer -= delta
		if jump_timer <= 0.0:
			_hop_toward_player()
			jump_timer = maxf(randf_range(2.6, 3.8) - rage * 0.3, 1.6)

	move_and_slide()

	# limites de l'arène
	if global_position.x < min_x:
		global_position.x = min_x
		direction = 1
		velocity.x = absf(velocity.x)
	elif global_position.x > max_x:
		global_position.x = max_x
		direction = -1
		velocity.x = -absf(velocity.x)
	sprite.flip_h = direction > 0

	_check_player_contact()

func _hop_toward_player() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		direction = 1 if player.global_position.x > global_position.x else -1
	velocity.y = -430.0
	velocity.x = direction * 170.0

func _check_player_contact() -> void:
	for body in hitbox.get_overlapping_bodies():
		if not body.is_in_group("player") or body.is_dead:
			continue
		var shape: CollisionShape2D = body.get_node("CollisionShape2D")
		var feet: float = shape.global_position.y + (shape.shape as CapsuleShape2D).height / 2.0
		# « Sur la tête » = les pieds de Bingo sont au-dessus du centre du boss (même s'il est posé
		# dessus et ne tombe plus), sauf s'il monte très vite.
		var from_above: bool = feet < $CollisionShape2D.global_position.y - 6.0 and body.velocity.y > -150.0
		if from_above:
			body.velocity.y = BOUNCE
			body.invuln_time = maxf(body.invuln_time, 0.6)   # pas de coup pendant le rebond
			if invuln <= 0.0:
				_take_damage()
		else:
			body.take_hit(global_position.x)

func _take_damage() -> void:
	hp -= 1
	invuln = 1.2
	_bar.value = hp
	stomp_sound.play()
	if hp <= 0:
		_die()
		return
	# petit « aïe » du boss
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2(1.3, 0.75), 0.08)
	tw.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _die() -> void:
	dead = true
	remove_from_group("boss")          # le portail peut s'ouvrir
	GameData.add_kill()
	for i in coin_reward:
		GameData.add_coin()
	MusicPlayer.play_sfx(WIN_SOUND)
	$CollisionShape2D.set_deferred("disabled", true)
	hitbox.set_deferred("monitoring", false)
	_bar_layer.visible = false
	defeated.emit()
	sprite.modulate = _base_modulate
	var tw := create_tween().set_parallel(true)
	tw.tween_property(sprite, "scale", Vector2(1.6, 0.15), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.9)
	await tw.finished
	queue_free()
