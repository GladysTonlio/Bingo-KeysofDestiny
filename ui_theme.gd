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
