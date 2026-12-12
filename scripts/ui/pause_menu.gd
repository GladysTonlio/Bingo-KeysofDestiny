extends CanvasLayer
# Menu pause (autoload) : Echap ou P (ou le bouton en haut a droite) pour mettre en pause / reprendre.
# Actif seulement dans les niveaux (res://scenes/levels/).

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const LEVELS_DIR := "res://scenes/levels/"

var _panel: Control
var _pause_btn: Button
var _resume_btn: Button
var _is_paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build()
	_panel.visible = false

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UITheme.create()
	add_child(root)

	# Petit bouton pause en haut a droite
	_pause_btn = Button.new()
	_pause_btn.text = "II  Pause"
	_pause_btn.focus_mode = Control.FOCUS_NONE
	_pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_pause_btn.offset_left = -130
	_pause_btn.offset_right = -16
	_pause_btn.offset_top = 12
	_pause_btn.offset_bottom = 52
	_pause_btn.add_theme_font_size_override("font_size", 20)
	UITheme.style_world_button(_pause_btn, Color(1.0, 0.82, 0.32))
	_pause_btn.pressed.connect(toggle_pause)
	root.add_child(_pause_btn)

	# Ecran de pause
	_panel = Control.new()
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_panel)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.65)
	_panel.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	box.custom_minimum_size = Vector2(320, 0)
	center.add_child(box)

	var title := Label.new()
	title.text = "PAUSE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(1, 0.86, 0.3))
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	title.add_theme_constant_override("outline_size", 10)
	box.add_child(title)

	_resume_btn = Button.new()
	_resume_btn.text = "Reprendre"
	UITheme.style_world_button(_resume_btn, Color(0.4, 0.85, 0.5))
	_resume_btn.pressed.connect(resume)
	box.add_child(_resume_btn)

	var restart_btn := Button.new()
	restart_btn.text = "Recommencer le niveau"
	UITheme.style_world_button(restart_btn, Color(1.0, 0.55, 0.2))
	restart_btn.pressed.connect(_on_restart)
	box.add_child(restart_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Menu principal"
	UITheme.style_world_button(menu_btn, Color(0.55, 0.82, 1.0))
	menu_btn.pressed.connect(_on_menu)
	box.add_child(menu_btn)

	var hint := Label.new()
	hint.text = "Echap ou P pour reprendre"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	box.add_child(hint)

func _in_level() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path.begins_with(LEVELS_DIR)

func _process(_delta: float) -> void:
	# Le bouton n'apparait que dans un niveau, et pas pendant l'ecran de defaite
	_pause_btn.visible = _in_level() and (_is_paused == false) and not get_tree().paused
	if _is_paused and not _in_level():
		_set_paused(false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
			toggle_pause()
			get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if _is_paused:
		resume()
	elif _in_level() and not get_tree().paused:   # pas si un autre ecran (defaite) a deja mis le jeu en pause
		_set_paused(true)

func resume() -> void:
	_set_paused(false)

func _set_paused(value: bool) -> void:
	_is_paused = value
	get_tree().paused = value
	_panel.visible = value
	if value:
		_resume_btn.grab_focus()

func _on_restart() -> void:
	_set_paused(false)
	GameData.restart_level_state()
	get_tree().reload_current_scene()

func _on_menu() -> void:
	_set_paused(false)
	get_tree().change_scene_to_file(MENU_SCENE)
