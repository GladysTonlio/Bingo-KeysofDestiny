extends Node

signal coins_changed(total: int)
signal keys_changed(total: int)
signal health_changed(value: int)

const TOTAL_KEYS := 3
const MAX_HEALTH := 3          # coeurs de Bingo
const LEVELS_DIR := "res://scenes/levels/"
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
var health := MAX_HEALTH
# Statistiques de la partie (écran de victoire)
var enemies_killed := 0
var deaths := 0
var hits_taken := 0
var play_time := 0.0

func _process(delta: float) -> void:
	var sc := get_tree().current_scene
	if sc != null and sc.scene_file_path.begins_with(LEVELS_DIR):
		play_time += delta
	if magnet_time_left > 0.0:
		magnet_time_left = maxf(magnet_time_left - delta, 0.0)
	if boost_time_left > 0.0:
		boost_time_left = maxf(boost_time_left - delta, 0.0)

func heal_full() -> void:
	health = MAX_HEALTH
	health_changed.emit(health)

# Appelée quand Bingo reçoit un coup (ennemi, boule de feu, stalactite...)
func add_hit() -> void:
	hits_taken += 1
	health = maxi(health - 1, 0)
	health_changed.emit(health)

func add_kill() -> void:
	enemies_killed += 1

func add_death() -> void:
	deaths += 1

func reset_stats() -> void:
	enemies_killed = 0
	deaths = 0
	hits_taken = 0
	play_time = 0.0

func format_time(seconds: float) -> String:
	var total := int(seconds)
	return "%02d:%02d" % [floori(total / 60.0), total % 60]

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
	heal_full()
	magnet_time_left = 0.0
	boost_time_left = 0.0
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path != "":
		var n := level_number(scene.scene_file_path)
		if n > 0 and keys < n - 1:
			# Niveau lancé « hors ordre » (ex. test depuis l'éditeur) : on ne touche pas à la vraie sauvegarde
			push_warning("Niveau %d lancé avec %d clé(s) : sauvegarde non modifiée." % [n, keys])
			return
		save_progress(scene.scene_file_path)

# « Recommencer » : on rejoue le niveau avec les pièces et les clés qu'on avait en y entrant
func restart_level_state() -> void:
	heal_full()
	coins = coins_at_level_start
	keys = keys_at_level_start
	magnet_time_left = 0.0
	boost_time_left = 0.0
	coins_changed.emit(coins)
	keys_changed.emit(keys)

func reset_all() -> void:
	reset_stats()
	heal_full()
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
	heal_full()
	coins = checkpoint_coins
	keys = checkpoint_keys
	magnet_time_left = 0.0
	boost_time_left = 0.0
	coins_changed.emit(coins)
	keys_changed.emit(keys)
	
	
# ==============================
# SYSTEME DE SAUVEGARDE
# ==============================
# Un seul fichier JSON. Il est écrit au début de chaque niveau (voir begin_level) et effacé à la fin du jeu.
# - L'éditeur Godot et le jeu exporté utilisent chacun leur fichier, pour ne pas s'écraser.
# - Une sauvegarde incohérente (niveau inconnu, clés qui ne correspondent pas au niveau) est ignorée.
# - L'écriture passe par un fichier temporaire, pour ne jamais laisser un fichier à moitié écrit.

const SAVE_VERSION := 2
const SAVE_PATH_GAME := "user://save_game.json"
const SAVE_PATH_EDITOR := "user://save_game_editor.json"

var saved_scene := ""
var _save_path := SAVE_PATH_EDITOR if OS.has_feature("editor") else SAVE_PATH_GAME

# « res://scenes/levels/level_2.tscn » -> 2   (0 si ce n'est pas un niveau)
func level_number(path: String) -> int:
	if not path.begins_with(LEVELS_DIR):
		return 0
	var rx := RegEx.new()
	rx.compile("level_(\\d+)\\.tscn$")
	var m := rx.search(path)
	return int(m.get_string(1)) if m else 0

func save_progress(scene_path: String) -> void:
	save_checkpoint()
	saved_scene = scene_path

	var save_data := {
		"version": SAVE_VERSION,
		"saved_scene": saved_scene,
		"coins": coins,
		"keys": keys,
		"enemies_killed": enemies_killed,
		"deaths": deaths,
		"hits_taken": hits_taken,
		"play_time": play_time
	}

	if _write_save(save_data):
		print("Progression sauvegardée : ", saved_scene)

func _write_save(data: Dictionary) -> bool:
	var tmp_path := _save_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("Impossible de sauvegarder la progression.")
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	# on remplace l'ancien fichier d'un coup ; si le renommage échoue, on écrit directement
	if DirAccess.rename_absolute(tmp_path, _save_path) != OK:
		var direct := FileAccess.open(_save_path, FileAccess.WRITE)
		if direct == null:
			push_error("Impossible de sauvegarder la progression.")
			return false
		direct.store_string(JSON.stringify(data))
		direct.close()
		DirAccess.remove_absolute(tmp_path)
	return true

# Lit et vérifie la sauvegarde. Retourne {} si elle n'existe pas ou n'est pas valide.
func _read_save() -> Dictionary:
	if not FileAccess.file_exists(_save_path):
		return {}
	var file := FileAccess.open(_save_path, FileAccess.READ)
	if file == null:
		return {}
	var content := file.get_as_text()
	file.close()

	var data = JSON.parse_string(content)
	if typeof(data) != TYPE_DICTIONARY:
		return {}

	var path := str(data.get("saved_scene", ""))
	var n := level_number(path)
	if n <= 0 or not ResourceLoader.exists(path):
		return {}
	var k := clampi(int(data.get("keys", 0)), 0, TOTAL_KEYS)
	if k < n - 1:
		return {}   # incohérent : au niveau n, on doit déjà avoir n-1 clés

	return {
		"saved_scene": path,
		"coins": maxi(int(data.get("coins", 0)), 0),
		"keys": k,
		"enemies_killed": maxi(int(data.get("enemies_killed", 0)), 0),
		"deaths": maxi(int(data.get("deaths", 0)), 0),
		"hits_taken": maxi(int(data.get("hits_taken", 0)), 0),
		"play_time": maxf(float(data.get("play_time", 0.0)), 0.0),
	}

# Charge la sauvegarde dans GameData. Retourne la scène du niveau à lancer, ou "" s'il n'y a rien de valide.
func load_progress() -> String:
	var data := _read_save()
	if data.is_empty():
		return ""

	saved_scene = data["saved_scene"]
	coins = data["coins"]
	keys = data["keys"]
	enemies_killed = data["enemies_killed"]
	deaths = data["deaths"]
	hits_taken = data["hits_taken"]
	play_time = data["play_time"]
	coins_changed.emit(coins)
	keys_changed.emit(keys)

	save_checkpoint()
	return saved_scene

func has_save() -> bool:
	return not _read_save().is_empty()

func delete_save() -> void:
	for path in [_save_path, _save_path + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	saved_scene = ""
	print("Sauvegarde supprimée.")
