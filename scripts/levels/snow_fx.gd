extends CanvasLayer
# Particules de la forêt glaciale (niveau 3) : neige qui tombe + éclats de glace qui scintillent.
# Les particules sont dessinées sur l'écran (CanvasLayer), donc elles suivent la caméra
# et couvrent toute la fenêtre, quelle que soit sa taille.

@onready var snow: CPUParticles2D = $Snow
@onready var glints: CPUParticles2D = $IceGlints

func _ready() -> void:
	get_viewport().size_changed.connect(_fit_to_screen)
	_fit_to_screen()

func _fit_to_screen() -> void:
	var size := get_viewport().get_visible_rect().size
	snow.position = Vector2(size.x * 0.5, -20.0)
	snow.emission_rect_extents = Vector2(size.x * 0.65, 1.0)
	glints.position = size * 0.5
	glints.emission_rect_extents = size * 0.5
