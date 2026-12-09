extends Node

signal coins_changed(total: int)
signal keys_changed(total: int)

const TOTAL_KEYS := 3
const MAGNET_DURATION := 8.0   # secondes pendant lesquelles les pièces sont attirées
const MAGNET_RADIUS := 250.0   # distance d'attraction (pixels)
const MAGNET_SPEED := 600.0    # vitesse des pièces attirées
const BOOST_DURATION := 8.0    # secondes pendant lesquelles le saut est boosté
const BOOST_MULTIPLIER := 1.3  # force du saut : 1.3 donne environ 1,7x plus haut

var coins := 0
var keys := 0
var keys_at_level_start := 0   # clés possédées en entrant dans le niveau (pour « Recommencer »)
var magnet_time_left := 0.0
var boost_time_left := 0.0

func _process(delta: float) -> void:
	if magnet_time_left > 0.0:
		magnet_time_left = maxf(magnet_time_left - delta, 0.0)
	if boost_time_left > 0.0:
		boost_time_left = maxf(boost_time_left - delta, 0.0)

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

func activate_jump_boost() -> void:
	boost_time_left = BOOST_DURATION   # un 2e booster remet le chrono à zéro (pas de cumul)

func is_jump_boost_active() -> bool:
	return boost_time_left > 0.0

func jump_multiplier() -> float:
	return BOOST_MULTIPLIER if boost_time_left > 0.0 else 1.0

func reset() -> void:
	coins = 0
	magnet_time_left = 0.0
	boost_time_left = 0.0
	keys_at_level_start = keys
	coins_changed.emit(coins)

# « Recommencer » : on rejoue le niveau avec les clés déjà gagnées dans les niveaux précédents
func restart_level_state() -> void:
	coins = 0
	keys = keys_at_level_start
	magnet_time_left = 0.0
	boost_time_left = 0.0
	coins_changed.emit(coins)
	keys_changed.emit(keys)

func reset_all() -> void:
	coins = 0
	keys = 0
	magnet_time_left = 0.0
	boost_time_left = 0.0
	coins_changed.emit(coins)
	keys_changed.emit(keys)
