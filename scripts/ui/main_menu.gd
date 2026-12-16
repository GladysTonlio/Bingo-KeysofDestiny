extends Control

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const LEVEL_SCENE := "res://scenes/levels/level_1.tscn"

var _loading := false

func _ready() -> void:
	resized.connect(_fit_background)
	_fit_background()
	MusicPlayer.play_music(preload("res://assets/audio/music/music_forest.wav"))
	theme = UITheme.create()
	# un bouton par monde : forêt, volcan, glace, et l'or des séparations pour Quit
	UITheme.style_world_button(%PlayButton2, Color(0.4, 0.85, 0.5))
	UITheme.style_world_button(%PlayButton, Color(1.0, 0.55, 0.2))
	UITheme.style_world_button(%OptionsButton, Color(0.55, 0.82, 1.0))
	UITheme.style_world_button(%QuitButton, Color(1.0, 0.82, 0.32))
	ResourceLoader.load_threaded_request(LEVEL_SCENE)   # préchargement pendant le menu
	%OptionsPanel.visible = false
	%MusicSlider.value = MusicPlayer.music_volume
	%SfxSlider.value = MusicPlayer.sfx_volume
	%PlayButton.pressed.connect(_on_play_pressed)
	%OptionsButton.pressed.connect(_on_options_pressed)
	%QuitButton.pressed.connect(get_tree().quit)
	%BackButton.pressed.connect(_on_back_pressed)
	%MusicSlider.value_changed.connect(MusicPlayer.set_music_volume)
	%SfxSlider.value_changed.connect(_on_sfx_changed)
	_build_extra_options()
	%PlayButton.grab_focus()
	%PlayButton2.pressed.connect(_on_continue_pressed)
	%PlayButton2.disabled = not GameData.has_save()

func _on_play_pressed() -> void:
	if not GameData.has_save():
		_start_new_game()
		return
	# une partie sauvegardée existe : on demande avant de l'effacer
	var d := ConfirmationDialog.new()
	d.title = "Nouvelle partie"
	d.dialog_text = "Une partie sauvegardée existe.\nCommencer une nouvelle partie l'effacera.\nContinuer ?"
	d.ok_button_text = "Nouvelle partie"
	d.cancel_button_text = "Annuler"
	d.confirmed.connect(_start_new_game)
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
	add_child(d)
	d.popup_centered()

func _start_new_game() -> void:
	GameData.reset_all()
	%PlayButton.disabled = true
	%PlayButton.text = "Chargement..."
	_loading = true

func _process(_delta: float) -> void:
	if not _loading:
		return
	var status := ResourceLoader.load_threaded_get_status(LEVEL_SCENE)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_loading = false
		get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(LEVEL_SCENE))
	elif status == ResourceLoader.THREAD_LOAD_FAILED:
		_loading = false
		%PlayButton.disabled = false
		%PlayButton.text = "Play"
		push_error("Impossible de charger " + LEVEL_SCENE)

func _on_sfx_changed(v: float) -> void:
	MusicPlayer.set_sfx_volume(v)
	MusicPlayer.play_sfx(preload("res://assets/audio/sfx/sfx_click.wav"))

func _on_options_pressed() -> void:
	%MenuBox.visible = false
	%OptionsPanel.visible = true
	%BackButton.grab_focus()

func _on_back_pressed() -> void:
	Settings.save()
	%OptionsPanel.visible = false
	%MenuBox.visible = true
	%OptionsButton.grab_focus()
	
func _on_continue_pressed() -> void:
	var saved_scene := GameData.load_progress()

	if saved_scene != "" and ResourceLoader.exists(saved_scene):
		get_tree().change_scene_to_file(saved_scene)
	else:
		push_warning("Aucune sauvegarde valide trouvée.")	
	

# Fond des trois mondes : le shader et les particules suivent la taille de la fenêtre.
func _fit_background() -> void:
	var s := size
	if s.x <= 0.0 or s.y <= 0.0:
		return
	(%Background.material as ShaderMaterial).set_shader_parameter("screen_size", s)
	%FxForest.position = Vector2(s.x * 0.17, s.y * 0.55)
	%FxForest.emission_rect_extents = Vector2(s.x * 0.17, s.y * 0.4)
	%FxEmbers.position = Vector2(s.x * 0.5, s.y + 12.0)
	%FxEmbers.emission_rect_extents = Vector2(s.x * 0.17, 4.0)
	%FxSnow.position = Vector2(s.x * 0.83, -12.0)
	%FxSnow.emission_rect_extents = Vector2(s.x * 0.2, 1.0)


# Options ajoutees par code : volume general, plein ecran, effets visuels.
func _build_extra_options() -> void:
	var box: VBoxContainer = %OptionsBox
	var back: Control = %BackButton

	var row := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = "Général"
	lbl.custom_minimum_size = Vector2(130, 0)
	row.add_child(lbl)
	var sl := HSlider.new()
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = Settings.master_volume
	sl.value_changed.connect(Settings.set_master_volume)
	row.add_child(sl)
	box.add_child(row)
	box.move_child(row, 1)   # juste sous le titre

	var fs := CheckButton.new()
	fs.text = "Plein écran (F11)"
	fs.button_pressed = Settings.fullscreen
	fs.toggled.connect(func(on: bool): Settings.set_fullscreen(on); Settings.save())
	box.add_child(fs)

	var fx := CheckButton.new()
	fx.text = "Effets visuels (particules)"
	fx.button_pressed = Settings.visual_fx
	fx.toggled.connect(func(on: bool): Settings.set_visual_fx(on); Settings.save())
	box.add_child(fx)

	box.move_child(back, box.get_child_count() - 1)
