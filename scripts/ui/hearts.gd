extends Control
# Coeurs de vie de Bingo (dessinés en code). Se met à jour avec GameData.health_changed.

const HEART_SIZE := 34.0
const GAP := 8.0

var _pts := PackedVector2Array()
var _shown := GameData.MAX_HEALTH

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(GameData.MAX_HEALTH * (HEART_SIZE + GAP), HEART_SIZE + 6.0)
	size = custom_minimum_size
	# courbe classique du coeur, mise à l'échelle
	for i in 40:
		var a := TAU * float(i) / 40.0
		var x := 16.0 * pow(sin(a), 3.0)
		var y := -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
		_pts.append(Vector2(x, y) * (HEART_SIZE / 34.0))
	_shown = GameData.health
	GameData.health_changed.connect(_on_health_changed)
	queue_redraw()

func _on_health_changed(value: int) -> void:
	_shown = value
	queue_redraw()

func _draw() -> void:
	for i in GameData.MAX_HEALTH:
		var center := Vector2(i * (HEART_SIZE + GAP) + HEART_SIZE * 0.5 + 2.0, HEART_SIZE * 0.5 + 3.0)
		var poly := PackedVector2Array()
		for p in _pts:
			poly.append(p + center)
		var full := i < _shown
		draw_colored_polygon(poly, Color(0.9, 0.12, 0.2) if full else Color(0.1, 0.1, 0.14, 0.55))
		var line := poly.duplicate()
		line.append(poly[0])
		draw_polyline(line, Color(1, 1, 1, 0.9) if full else Color(0.6, 0.2, 0.25, 0.8), 2.5, true)
