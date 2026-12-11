extends RefCounted

static func _box(bg: Color, border: Color, width := 3, radius := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

static func create() -> Theme:
	var t := Theme.new()
	t.default_font_size = 24
	var green := Color(0.55, 0.9, 0.5)
	t.set_stylebox("normal", "Button", _box(Color(0.08, 0.2, 0.17, 0.92), green * 0.8))
	t.set_stylebox("hover", "Button", _box(Color(0.14, 0.34, 0.26, 0.95), Color(1, 0.85, 0.3)))
	t.set_stylebox("pressed", "Button", _box(Color(0.05, 0.12, 0.1, 0.95), Color(1, 0.85, 0.3)))
	t.set_stylebox("focus", "Button", _box(Color(0.14, 0.34, 0.26, 0.95), Color(1, 0.85, 0.3), 4))
	t.set_color("font_color", "Button", Color(0.95, 1.0, 0.92))
	t.set_color("font_hover_color", "Button", Color(1, 0.92, 0.5))
	t.set_color("font_focus_color", "Button", Color(1, 0.92, 0.5))
	t.set_font_size("font_size", "Button", 28)
	t.set_stylebox("panel", "PanelContainer", _box(Color(0.04, 0.1, 0.12, 0.88), green * 0.8, 3, 16))
	t.set_color("font_color", "Label", Color(1, 1, 1))
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.85))
	t.set_constant("outline_size", "Label", 5)
	return t

# Bouton du menu principal teinté aux couleurs d'un des mondes du fond (verre sombre + bordure colorée).
static func style_world_button(btn: Button, accent: Color) -> void:
	var gold := Color(1, 0.85, 0.3)
	var normal := _glass(accent.darkened(0.78), 0.78, accent.lightened(0.05), 3)
	var hover := _glass(accent.darkened(0.55), 0.88, gold, 3)
	var pressed := _glass(accent.darkened(0.85), 0.92, gold, 3)
	var focus := _glass(accent.darkened(0.55), 0.88, gold, 4)
	var disabled := _glass(Color(0.1, 0.12, 0.14), 0.7, Color(0.4, 0.45, 0.5, 0.7), 2)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_color_override("font_color", accent.lightened(0.75))
	btn.add_theme_color_override("font_hover_color", Color(1, 0.95, 0.65))
	btn.add_theme_color_override("font_focus_color", Color(1, 0.95, 0.65))
	btn.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.65))
	btn.add_theme_color_override("font_disabled_color", Color(0.6, 0.65, 0.7, 0.8))
	btn.add_theme_color_override("font_outline_color", Color(0, 0.03, 0.06, 0.9))
	btn.add_theme_constant_override("outline_size", 4)

static func _glass(bg: Color, alpha: float, border: Color, width: int) -> StyleBoxFlat:
	var s := _box(Color(bg.r, bg.g, bg.b, alpha), border, width, 14)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s
