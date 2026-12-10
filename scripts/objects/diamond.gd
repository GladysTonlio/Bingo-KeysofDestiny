extends "res://scripts/objects/coin.gd"
# Diamant ramassable (niveau 2). Même logique que la pièce : il ajoute 1 au compteur.
# La couleur (rouge, bleu, mauve) dépend de la position pour varier sans réglage.

const COLORS := [&"red", &"blue", &"purple"]

func _ready() -> void:
	super._ready()
	sprite.play(COLORS[int(global_position.x / 60.0) % COLORS.size()])
	# petit flottement pour attirer l'oeil
	var tween := create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -5.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(sprite, "position:y", 5.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
