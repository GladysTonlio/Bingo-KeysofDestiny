extends AudioStreamPlayer

var music_volume := 0.7
var sfx_volume := 0.9

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
	bus = "Music"
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)
	if stream and not playing:
		play()
	# Les sons de saut, pièce, clé... passent automatiquement par le réglage « Effets »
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

func play_sfx(sound: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = sound
	p.bus = "SFX"
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
