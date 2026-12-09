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
var keys_at_level_start := 0    # clés possédées en entrant dans le niveau (pour « Recommencer »)
var coins_at_level_start := 0   # pièces possédées en entrant dans le niveau
var magnet_time_left := 0.0
var boost_time_left := 0.0
var checkpoint_coins := 0
var checkpoint_keys := 0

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

# Appelée par le HUD au début de chaque niveau : on note ce que le joueur possède
# et on sauvegarde sur le disque (pour « Continuer » après avoir quitté le jeu).
func begin_level() -> void:
	coins_at_level_start = coins
	keys_at_level_start = keys
	magnet_time_left = 0.0
	boost_time_left = 0.0
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path != "":
		save_progress(scene.scene_file_path)

# « Recommencer » : on rejoue le niveau avec les pièces et les clés qu'on avait en y entrant
func restart_level_state() -> void:
	coins = coins_at_level_start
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
	save_checkpoint()
	
func save_checkpoint() -> void:
	checkpoint_coins = coins
	checkpoint_keys = keys

func restore_checkpoint() -> void:
	coins = checkpoint_coins
	keys = checkpoint_keys
	magnet_time_left = 0.0
	boost_time_left = 0.0
	coins_changed.emit(coins)
	keys_changed.emit(keys)
	
	
# ==============================
# SYSTEME DE SAUVEGARDE
# ==============================

const SAVE_PATH := "user://save_game.json"

var saved_scene := ""


func save_progress(scene_path: String) -> void:
	save_checkpoint()
	saved_scene = scene_path

	var save_data := {
		"saved_scene": saved_scene,
		"coins": coins,
		"keys": keys
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_error("Impossible de sauvegarder la progression.")
		return

	file.store_string(JSON.stringify(save_data))
	file.close()

	print("Progression sauvegardée : ", saved_scene)


func load_progress() -> String:
	if not FileAccess.file_exists(SAVE_PATH):
		return ""

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		return ""

	var content := file.get_as_text()
	file.close()

	var data = JSON.parse_string(content)

	if typeof(data) != TYPE_DICTIONARY:
		return ""

	saved_scene = str(data.get("saved_scene", ""))
	coins = int(data.get("coins", 0))
	keys = int(data.get("keys", 0))
	coins_changed.emit(coins)
	keys_changed.emit(keys)

	save_checkpoint()
	return saved_scene


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(SAVE_PATH)
		)

	saved_scene = ""
	print("Sauvegarde supprimée.")
