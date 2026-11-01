extends Node

signal coins_changed(total: int)
signal keys_changed(total: int)

const TOTAL_KEYS := 3

var coins := 0
var keys := 0

func add_coin() -> void:
	coins += 1
	coins_changed.emit(coins)

func add_key() -> void:
	keys += 1
	keys_changed.emit(keys)

func reset() -> void:      # remet les pièces à zéro (début de niveau)
	coins = 0
	coins_changed.emit(coins)

func reset_all() -> void:  # nouvelle partie : pièces et clés à zéro
	coins = 0
	keys = 0
	coins_changed.emit(coins)
	keys_changed.emit(keys)
