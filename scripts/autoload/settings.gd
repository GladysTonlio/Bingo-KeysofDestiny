extends Node
# Reglages du jeu (autoload "Settings") : volume general, plein ecran, effets visuels.
# Sauvegardes dans user://settings.cfg et rechargees a chaque lancement.

const PATH := "user://settings.cfg"

var master_volume := 1.0
var fullscreen := false
var visual_fx := true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	_load()
	set_master_volume(master_volume)
	set_fullscreen(fullscreen)
	get_tree().node_added.connect(_on_node_added)
	set_visual_fx(visual_fx)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()
		get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		set_fullscreen(not fullscreen)
		save()

# --- Volume general ---
func set_master_volume(v: float) -> void:
	master_volume = clampf(v, 0.0, 1.0)
	var i := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(i, master_volume <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(master_volume, 0.001)))

# --- Plein ecran ---
func set_fullscreen(on: bool) -> void:
	fullscreen = on
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

# --- Effets visuels (particules : neige, fumee, etincelles, lucioles...) ---
func set_visual_fx(on: bool) -> void:
	visual_fx = on
	_apply_fx_to_tree(get_tree().root)

func _apply_fx_to_tree(node: Node) -> void:
	_apply_fx(node)
	for c in node.get_children():
		_apply_fx_to_tree(c)

func _on_node_added(node: Node) -> void:
	_apply_fx(node)

func _apply_fx(node: Node) -> void:
	if not (node is CPUParticles2D or node is GPUParticles2D):
		return
	if not visual_fx:
		if not node.has_meta("fx_pm"):
			node.set_meta("fx_pm", node.process_mode)
		node.process_mode = Node.PROCESS_MODE_DISABLED
		node.visible = false
	elif node.has_meta("fx_pm"):
		node.process_mode = node.get_meta("fx_pm")
		node.remove_meta("fx_pm")
		node.visible = true

# --- Sauvegarde ---
func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", MusicPlayer.music_volume)
	cfg.set_value("audio", "sfx", MusicPlayer.sfx_volume)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("video", "visual_fx", visual_fx)
	cfg.save(PATH)

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	master_volume = cfg.get_value("audio", "master", master_volume)
	MusicPlayer.set_music_volume(cfg.get_value("audio", "music", MusicPlayer.music_volume))
	MusicPlayer.set_sfx_volume(cfg.get_value("audio", "sfx", MusicPlayer.sfx_volume))
	fullscreen = cfg.get_value("video", "fullscreen", fullscreen)
	visual_fx = cfg.get_value("video", "visual_fx", visual_fx)
