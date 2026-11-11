extends Node

signal coins_changed(total: int)
signal keys_changed(total: int)

const TOTAL_KEYS := 3
const MAGNET_DURATION := 10.0   # secondes pendant lesquelles les pièces sont attirées
const MAGNET_RADIUS := 400.0   # distance d'attraction (pixels)
const MAGNET_SPEED := 600.0    # vitesse des pièces attirées

var coins := 0
var keys := 0
var magnet_time_left := 0.0

func _process(delta: float) -> void:
	if magnet_time_left > 0.0:
		magnet_time_left = maxf(magnet_time_left - delta, 0.0)

func add_coin() -> void:
	coins += 1
	coins_changed.emit(coins)

func add_key() -> void:
	keys += 1
	keys_changed.emit(keys)

func activate_magnet() -> void:
	magnet_time_left = MAGNET_DURATION

func is_magnet_active() -> bool:
	return magnet_time_left > 0.0

func reset() -> void:
	coins = 0
	magnet_time_left = 0.0
	coins_changed.emit(coins)

func reset_all() -> void:
	coins = 0
	keys = 0
	magnet_time_left = 0.0
	coins_changed.emit(coins)
	keys_changed.emit(keys)
