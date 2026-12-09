extends CanvasLayer

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	%Root.theme = UITheme.create()
	%RetryButton.pressed.connect(_on_retry_pressed)
	%MainMenuButton.pressed.connect(_on_menu_pressed)
	%RetryButton.grab_focus()

func _on_retry_pressed() -> void:
	get_tree().paused = false
	GameData.restart_level_state()


	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)
