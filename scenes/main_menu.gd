extends Control

const LEVEL_SCENE := "res://scenes/level_1.tscn"

func _ready() -> void:
	%Play.pressed.connect(_on_play_pressed)
	%Quit.pressed.connect(get_tree().quit)
	%Play.grab_focus()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(LEVEL_SCENE)
