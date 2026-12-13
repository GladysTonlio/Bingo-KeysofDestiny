extends Area2D

@export var keys_needed := 3
@export var requires_boss := false   # niveau 3 : le gardien des glaces doit être vaincu
@export var closed_texture: Texture2D
@export var open_texture: Texture2D
@export_file("*.tscn") var next_scene := "res://scenes/ui/main_menu.tscn"

@onready var sprite: Sprite2D = $Sprite2D
@onready var open_sound: AudioStreamPlayer = $OpenSound
@onready var locked_sound: AudioStreamPlayer = $LockedSound

var opened := false
var locked_cooldown := false

func _ready() -> void:
	sprite.texture = closed_texture
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if opened or not body.is_in_group("player"):
		return
	var boss_alive := requires_boss and get_tree().get_nodes_in_group("boss").size() > 0
	if GameData.keys >= keys_needed and not boss_alive:
		opened = true
		sprite.texture = open_texture
		if body.has_method("enter_portal"):
			body.enter_portal(global_position)   # Bingo est aspiré par le portail et disparaît
		open_sound.play()
		await get_tree().create_timer(1.5).timeout
		if next_scene.ends_with("main_menu.tscn") or next_scene.ends_with("ending.tscn"):
			GameData.delete_save()   # fin du jeu : plus rien à continuer
		get_tree().change_scene_to_file(next_scene)
	elif not locked_cooldown:
		locked_cooldown = true
		locked_sound.play()
		await get_tree().create_timer(1.0).timeout
		locked_cooldown = false
