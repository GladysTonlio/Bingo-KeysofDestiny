extends Control

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const LEVEL_SCENE := "res://scenes/levels/level_1.tscn"

var _loading := false

func _ready() -> void:
	MusicPlayer.play_music(preload("res://assets/audio/music/music_forest.wav"))
	theme = UITheme.create()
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
	%PlayButton.grab_focus()
	%PlayButton2.pressed.connect(_on_continue_pressed)
	%PlayButton2.disabled = not GameData.has_save()

func _on_play_pressed() -> void:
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
	%OptionsPanel.visible = false
	%MenuBox.visible = true
	%OptionsButton.grab_focus()
	
func _on_continue_pressed() -> void:
	var saved_scene := GameData.load_progress()

	if saved_scene != "" and ResourceLoader.exists(saved_scene):
		get_tree().change_scene_to_file(saved_scene)
	else:
		push_warning("Aucune sauvegarde valide trouvée.")	
	
