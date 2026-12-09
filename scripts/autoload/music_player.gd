
extends AudioStreamPlayer

var music_volume := 0.7
var sfx_volume := 0.9
var _default_stream: AudioStream   # musique du menu / niveau 1, rétablie à la sortie d'un niveau spécial

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")

	bus = "Music"
	finished.connect(play)
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)
	_default_stream = stream
	if stream and not playing:
		play()

	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is AudioStreamPlayer and node != self and node.bus == &"Master":
		node.bus = &"SFX"


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	_apply("Music", music_volume)


func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	_apply("SFX", sfx_volume)


func _apply(bus_name: String, linear: float) -> void:
	var i := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(i, linear <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(linear, 0.001)))


# Changer la musique entre les niveaux
func play_music(new_music: AudioStream) -> void:
	if new_music == null:
		push_warning("Aucune musique assignée.")
		return

	if stream == new_music and playing:
		return

	stop()
	stream = new_music
	play()


func play_sfx(sound: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = sound
	p.bus = "SFX"
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

# Change la musique (ex. niveau de glace). Ne relance pas la piste si c'est déjà celle-ci.
func change_music(new_stream: AudioStream) -> void:
	if new_stream == null or stream == new_stream:
		return
	var wav := new_stream as AudioStreamWAV
	if wav:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = wav.data.size() >> 1   # 16 bits mono : 2 octets par échantillon
	stream = new_stream
	play()

func restore_default_music() -> void:
	if _default_stream != null and stream != _default_stream:
		stream = _default_stream
		play()
