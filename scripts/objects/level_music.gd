extends Node

@export var music: AudioStream

func _ready() -> void:
	MusicPlayer.play_music(music)
