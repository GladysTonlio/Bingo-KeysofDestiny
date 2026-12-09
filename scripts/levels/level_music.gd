extends Node2D
## Change la musique du niveau (et rétablit la musique par défaut en le quittant).

@export var music: AudioStream

func _ready() -> void:
	MusicPlayer.change_music(music)

func _exit_tree() -> void:
	MusicPlayer.restore_default_music()
