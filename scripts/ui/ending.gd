extends Control
# Fin du jeu : court-métrage (~11 s) dans un jardin lumineux sous un ciel étoilé, puis écran de victoire
# avec les statistiques. Tout est construit en code ; Espace / Entrée / Échap pour passer le film.

const UITheme = preload("res://scripts/ui/ui_theme.gd")
const BINGO_DIR := "res://assets/characters/bingo/"
const LEVEL_1 := "res://scenes/levels/level_1.tscn"
const MENU := "res://scenes/ui/main_menu.tscn"
const FILM_LENGTH := 11.0

# moments du film (secondes)
const T_DOOR := 0.4
const T_WALK := 1.0
const T_STAND := 3.8
const T_ORBS := 4.0
const T_KEYS := 5.0
const T_MERGE := 7.2
const T_CHEST := 7.4
const T_OPEN := 8.2

var t := 0.0
var stats_shown := false
var _fired := {}
var _count_t := 0.0
var _dot: GradientTexture2D
var _add_mat: CanvasItemMaterial

var _garden_mat: ShaderMaterial
var _stars: CPUParticles2D
var _flies: CPUParticles2D
var _ground: ColorRect
var _ground_top: ColorRect
var _bushes: Array = []
var _door: Sprite2D
var _door_glow: Sprite2D
var _bingo: AnimatedSprite2D
var _orbs: Array = []
var _keys: Array = []
var _chest: Node2D
var _lid: Node2D
var _chest_glow: Sprite2D
var _coins: CPUParticles2D
var _sparks: CPUParticles2D
var _flash: ColorRect
var _caption: Label
var _stats_root: Control
var _stat_rows: Array = []   # [Label, target, kind]

func _ready() -> void:
	theme = UITheme.create()
	MusicPlayer.play_music(preload("res://assets/audio/music/music_forest.wav"))
	_dot = _make_dot()
	_add_mat = CanvasItemMaterial.new()
	_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_build_film()
	MusicPlayer.play_sfx(preload("res://assets/audio/sfx/sfx_door_open.wav"))

# ---------- utilitaires ----------

func _make_dot() -> GradientTexture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.0, 1.0])
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.width = 128
	tx.height = 128
	tx.fill = GradientTexture2D.FILL_RADIAL
	tx.fill_from = Vector2(0.5, 0.5)
	tx.fill_to = Vector2(1.0, 0.5)
	return tx

func _twinkle(color: Color) -> Gradient:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(color.r, color.g, color.b, 0.0), color, Color(color.r, color.g, color.b, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	return g

func _glow_sprite(color: Color, scale_v: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _dot
	s.modulate = color
	s.scale = Vector2(scale_v, scale_v)
	s.material = _add_mat
	return s

func _poly(points: PackedVector2Array, color: Color) -> Polygon2D:
	var p := Polygon2D.new()
	p.polygon = points
	p.color = color
	return p

func _rect_poly(x: float, y: float, w: float, h: float, color: Color) -> Polygon2D:
	return _poly(PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)]), color)

func _sfx(path: String) -> void:
	MusicPlayer.play_sfx(load(path) as AudioStream)

# ---------- construction du film ----------

func _build_film() -> void:
	# ciel étoilé : du bleu nuit en haut vers une lueur turquoise à l'horizon
	var sky_grad := Gradient.new()
	sky_grad.colors = PackedColorArray([Color(0.02, 0.03, 0.14), Color(0.07, 0.17, 0.38), Color(0.32, 0.68, 0.7), Color(0.7, 0.92, 0.7)])
	sky_grad.offsets = PackedFloat32Array([0.0, 0.4, 0.75, 1.0])
	var sky_tex := GradientTexture2D.new()
	sky_tex.gradient = sky_grad
	sky_tex.fill_from = Vector2(0.5, 0.0)
	sky_tex.fill_to = Vector2(0.5, 1.0)
	sky_tex.width = 8
	sky_tex.height = 256
	var sky := TextureRect.new()
	sky.texture = sky_tex
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sky)

	_stars = CPUParticles2D.new()
	_stars.texture = _dot
	_stars.amount = 120
	_stars.lifetime = 3.5
	_stars.preprocess = 3.5
	_stars.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_stars.emission_rect_extents = Vector2(600, 200)
	_stars.gravity = Vector2.ZERO
	_stars.scale_amount_min = 0.03
	_stars.scale_amount_max = 0.1
	_stars.color_ramp = _twinkle(Color(1, 1, 0.9, 1))
	add_child(_stars)

	# jardin lumineux (même décor que le niveau 1)
	var garden := ColorRect.new()
	garden.set_anchors_preset(Control.PRESET_FULL_RECT)
	garden.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garden_mat = ShaderMaterial.new()
	_garden_mat.shader = preload("res://shaders/ending_garden.gdshader")
	_garden_mat.set_shader_parameter("garden_tex", preload("res://assets/backgrounds/BG.png"))
	garden.material = _garden_mat
	add_child(garden)

	_flies = CPUParticles2D.new()
	_flies.texture = _dot
	_flies.amount = 45
	_flies.lifetime = 6.0
	_flies.preprocess = 6.0
	_flies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_flies.emission_rect_extents = Vector2(600, 100)
	_flies.direction = Vector2(0, -1)
	_flies.spread = 180.0
	_flies.initial_velocity_min = 6.0
	_flies.initial_velocity_max = 20.0
	_flies.gravity = Vector2.ZERO
	_flies.scale_amount_min = 0.05
	_flies.scale_amount_max = 0.12
	_flies.color_ramp = _twinkle(Color(0.95, 1.0, 0.45, 1))
	add_child(_flies)

	# sol herbeux
	_ground = ColorRect.new()
	_ground.color = Color(0.2, 0.42, 0.18)
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ground)
	_ground_top = ColorRect.new()
	_ground_top.color = Color(0.5, 0.82, 0.3)
	_ground_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ground_top)

	var bush_paths := ["res://assets/objects/Bush (1).png", "res://assets/objects/Bush (2).png", "res://assets/objects/Bush (3).png", "res://assets/objects/Bush (4).png",
		"res://assets/objects/Grass (1).png", "res://assets/objects/Grass (3).png", "res://assets/objects/Grass (5).png"]
	var ratios := [0.05, 0.22, 0.34, 0.52, 0.78, 0.9, 0.97, 0.63]
	for i in ratios.size():
		var sp := Sprite2D.new()
		sp.texture = load(bush_paths[i % bush_paths.size()]) as Texture2D
		sp.modulate = Color(1.1, 1.15, 1.0)
		add_child(sp)
		_bushes.append([sp, ratios[i]])

	# les trois mondes des clés, dans le ciel
	var worlds := [["La forêt enchantée", Color(0.4, 1.0, 0.5)], ["Les terres volcaniques", Color(1.0, 0.55, 0.2)], ["La montagne glacée", Color(0.55, 0.85, 1.0)]]
	for w in worlds:
		var orb := Node2D.new()
		orb.add_child(_glow_sprite(Color(w[1].r, w[1].g, w[1].b, 0.55), 2.6))
		orb.add_child(_glow_sprite(Color(1, 1, 1, 0.9).lerp(w[1], 0.4), 0.9))
		var lbl := Label.new()
		lbl.text = w[0]
		lbl.custom_minimum_size = Vector2(240, 0)
		lbl.position = Vector2(-120, 62)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.add_theme_color_override("font_color", w[1].lightened(0.5))
		orb.add_child(lbl)
		orb.modulate.a = 0.0
		add_child(orb)
		_orbs.append(orb)

	# portail d'où Bingo sort
	_door_glow = _glow_sprite(Color(1.0, 0.85, 0.4, 0.8), 4.0)
	add_child(_door_glow)
	_door = Sprite2D.new()
	_door.texture = preload("res://assets/objects/Door_open.png")
	add_child(_door)

	# Bingo (animations construites à partir des images du personnage)
	_bingo = AnimatedSprite2D.new()
	_bingo.sprite_frames = _bingo_frames()
	_bingo.play("Idle")
	add_child(_bingo)

	# coffre au trésor dessiné en code
	_build_chest()

	# les 3 clés
	for i in 3:
		var k := Sprite2D.new()
		k.texture = preload("res://assets/objects/Key (1).png")
		k.visible = false
		k.add_child(_glow_sprite(Color(1, 0.9, 0.4, 0.7), 1.6))
		add_child(k)
		_keys.append(k)

	_coins = CPUParticles2D.new()
	_coins.texture = preload("res://assets/objects/Coin (1).png")
	_coins.amount = 70
	_coins.lifetime = 2.4
	_coins.one_shot = true
	_coins.emitting = false
	_coins.explosiveness = 0.75
	_coins.direction = Vector2(0, -1)
	_coins.spread = 55.0
	_coins.initial_velocity_min = 380.0
	_coins.initial_velocity_max = 760.0
	_coins.gravity = Vector2(0, 900)
	_coins.scale_amount_min = 0.35
	_coins.scale_amount_max = 0.7
	_coins.angular_velocity_min = -360.0
	_coins.angular_velocity_max = 360.0
	add_child(_coins)

	_sparks = CPUParticles2D.new()
	_sparks.texture = _dot
	_sparks.material = _add_mat
	_sparks.amount = 40
	_sparks.lifetime = 2.0
	_sparks.emitting = false
	_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_sparks.emission_sphere_radius = 60.0
	_sparks.direction = Vector2(0, -1)
	_sparks.spread = 180.0
	_sparks.initial_velocity_min = 20.0
	_sparks.initial_velocity_max = 90.0
	_sparks.gravity = Vector2(0, -20)
	_sparks.scale_amount_min = 0.05
	_sparks.scale_amount_max = 0.14
	_sparks.color_ramp = _twinkle(Color(1, 0.88, 0.35, 1))
	add_child(_sparks)

	_caption = Label.new()
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_caption.offset_left = -500
	_caption.offset_right = 500
	_caption.offset_top = 24
	_caption.add_theme_font_size_override("font_size", 38)
	_caption.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	_caption.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_caption.add_theme_constant_override("outline_size", 8)
	_caption.modulate.a = 0.0
	add_child(_caption)

	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(1, 1, 1, 1)
	add_child(_flash)

func _bingo_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for a in [["Idle", 10, 12.0], ["Run", 8, 14.0], ["Jump", 10, 14.0]]:
		sf.add_animation(a[0])
		sf.set_animation_loop(a[0], true)
		sf.set_animation_speed(a[0], a[2])
		for i in range(1, a[1] + 1):
			sf.add_frame(a[0], load("%s%s (%d).png" % [BINGO_DIR, a[0], i]))
	return sf

func _build_chest() -> void:
	_chest = Node2D.new()
	_chest_glow = _glow_sprite(Color(1, 0.85, 0.3, 0.0), 3.2)
	_chest_glow.position = Vector2(0, -45)
	_chest.add_child(_chest_glow)
	# corps (origine = milieu du bas du coffre)
	_chest.add_child(_rect_poly(-60, -50, 120, 50, Color(0.45, 0.24, 0.1)))
	_chest.add_child(_rect_poly(-60, -50, 120, 6, Color(0.95, 0.75, 0.2)))
	_chest.add_child(_rect_poly(-60, -8, 120, 8, Color(0.95, 0.75, 0.2)))
	_chest.add_child(_rect_poly(-9, -50, 18, 50, Color(0.95, 0.75, 0.2)))
	_chest.add_child(_rect_poly(-8, -34, 16, 14, Color(1, 0.92, 0.5)))
	# or visible dans le coffre ouvert
	_chest.add_child(_rect_poly(-54, -54, 108, 6, Color(1, 0.88, 0.3)))
	# couvercle : pivote autour de la charnière arrière (gauche)
	_lid = Node2D.new()
	_lid.position = Vector2(-60, -50)
	_lid.add_child(_poly(PackedVector2Array([Vector2(0, 0), Vector2(120, 0), Vector2(116, -26), Vector2(100, -36), Vector2(20, -36), Vector2(4, -26)]), Color(0.55, 0.3, 0.12)))
	_lid.add_child(_rect_poly(0, -6, 120, 6, Color(0.95, 0.75, 0.2)))
	_lid.add_child(_rect_poly(51, -34, 18, 34, Color(0.95, 0.75, 0.2)))
	_chest.add_child(_lid)
	_chest.visible = false
	add_child(_chest)

# ---------- animation ----------

func _process(delta: float) -> void:
	if stats_shown:
		_update_film(delta)
		_update_counts(delta)
		return
	t += delta
	_update_film(delta)
	if t >= FILM_LENGTH:
		_show_stats()

func _unhandled_input(event: InputEvent) -> void:
	if stats_shown or t < 0.5:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
			t = FILM_LENGTH
			get_viewport().set_input_as_handled()

func _once(key: String) -> bool:
	if _fired.has(key):
		return false
	_fired[key] = true
	return true

func _update_film(_delta: float) -> void:
	var W := size.x
	var H := size.y
	var gy := H * 0.8

	_stars.position = Vector2(W * 0.5, H * 0.24)
	_stars.emission_rect_extents = Vector2(W * 0.5, H * 0.24)
	_flies.position = Vector2(W * 0.5, gy - H * 0.14)
	_flies.emission_rect_extents = Vector2(W * 0.5, H * 0.14)
	_ground.position = Vector2(0, gy)
	_ground.size = Vector2(W, H - gy)
	_ground_top.position = Vector2(0, gy)
	_ground_top.size = Vector2(W, maxf(6.0, H * 0.012))
	_garden_mat.set_shader_parameter("reveal", clampf((t - 0.3) / 2.0, 0.0, 1.0))
	_garden_mat.set_shader_parameter("time_s", t)

	for b in _bushes:
		var sp: Sprite2D = b[0]
		var sc := H * 0.16 / maxf(sp.texture.get_size().y, 1.0)
		sp.scale = Vector2(sc, sc)
		sp.position = Vector2(W * float(b[1]), gy - sp.texture.get_size().y * sc * 0.5 + H * 0.012)

	# portail d'où Bingo sort
	var door_x := W * 0.13
	var dsc := H * 0.36 / 340.0
	_door.scale = Vector2(dsc, dsc)
	_door.position = Vector2(door_x, gy - 340.0 * dsc * 0.5 + H * 0.01)
	var door_a := clampf((t - T_DOOR) / 0.5, 0.0, 1.0) * (1.0 - clampf((t - 4.8) / 1.0, 0.0, 1.0))
	_door.modulate.a = door_a
	_door_glow.position = _door.position
	_door_glow.modulate.a = 0.8 * door_a * (0.8 + 0.2 * sin(t * 5.0))

	# Bingo
	var bs := H * 0.22 / 542.0
	_bingo.scale = Vector2(bs, bs)
	var base_y := gy - 271.0 * bs * 0.95
	var bx := door_x
	var anim := "Idle"
	if t >= T_WALK and t < T_STAND:
		bx = lerpf(door_x, W * 0.42, smoothstep(0.0, 1.0, (t - T_WALK) / (T_STAND - T_WALK)))
		anim = "Run"
	elif t >= T_STAND:
		bx = W * 0.42
	var by := base_y
	if t >= 8.4 and t < 10.6:
		by -= absf(sin((t - 8.4) * PI * 1.4)) * H * 0.09
		anim = "Jump"
	_bingo.position = Vector2(bx, by)
	_bingo.modulate.a = clampf((t - (T_WALK - 0.1)) / 0.3, 0.0, 1.0)
	if _bingo.animation != anim:
		_bingo.play(anim)

	# mondes et clés
	var head := Vector2(bx, by - H * 0.26)
	for i in 3:
		var orb: Node2D = _orbs[i]
		var op := Vector2(W * (0.28 + 0.22 * i), H * 0.2 + sin(t * 1.3 + i * 1.7) * 7.0)
		orb.position = op
		var orb_a := clampf((t - (T_ORBS + i * 0.35)) / 0.6, 0.0, 1.0)
		orb.modulate.a = orb_a * (0.5 + 0.5 * (1.0 - clampf((t - (T_KEYS + 1.4)) / 1.0, 0.0, 1.0)))
		var k: Sprite2D = _keys[i]
		var start := T_KEYS + i * 0.45
		var ks := H * 0.09 / 91.0
		k.scale = Vector2(ks, ks)
		k.visible = t >= T_ORBS + i * 0.35 and t < T_MERGE + 0.3
		if t < start:
			k.position = op
		else:
			var goal := head + Vector2((i - 1) * H * 0.1, 0.0) + Vector2(cos(t * 3.0 + i * 2.09), sin(t * 3.0 + i * 2.09)) * H * 0.03
			var p := smoothstep(0.0, 1.0, (t - start) / 1.3)
			k.position = op.lerp(goal, p)
			if t >= T_MERGE:
				k.position = k.position.lerp(head, smoothstep(0.0, 1.0, (t - T_MERGE) / 0.3))
			if _once("key%d" % i):
				_sfx("res://assets/audio/sfx/sfx_key.wav")

	# fusion des clés, apparition et ouverture du coffre
	var chest_pos := Vector2(W * 0.66, gy + H * 0.01)
	var csc := H * 0.0015
	_chest.position = chest_pos
	if t >= T_CHEST:
		_chest.visible = true
		var pop := clampf((t - T_CHEST) / 0.5, 0.0, 1.0)
		var overshoot := 1.0 + 0.12 * sin(pop * PI)
		_chest.scale = Vector2(csc, csc) * pop * overshoot
	var open := smoothstep(0.0, 1.0, (t - T_OPEN) / 0.7)
	_lid.rotation_degrees = -78.0 * open
	_chest_glow.modulate.a = 0.85 * open
	if t >= T_OPEN and _once("open"):
		_coins.emitting = true
		_sparks.emitting = true
		_sfx("res://assets/audio/sfx/sfx_win.wav")
	_coins.position = chest_pos + Vector2(0, -H * 0.09)
	_sparks.position = chest_pos + Vector2(0, -H * 0.1)

	# flash blanc au début, flash doré à la fusion des clés
	var fa := clampf(1.0 - t / 1.2, 0.0, 1.0)
	fa = maxf(fa, clampf(1.0 - absf(t - T_MERGE - 0.15) / 0.5, 0.0, 1.0) * 0.9)
	_flash.color = Color(1.0, 0.97 - 0.1 * float(t > 2.0), 0.88 - 0.35 * float(t > 2.0), fa)

	# légendes
	var cap := ""
	var span := Vector2.ZERO
	if t >= 1.2 and t < 3.9:
		cap = "Bingo traverse le portail…"
		span = Vector2(1.2, 3.9)
	elif t >= 4.0 and t < 7.2:
		cap = "Les trois clés s'illuminent…"
		span = Vector2(4.0, 7.2)
	elif t >= 7.6 and t < 11.0:
		cap = "Un trésor l'attend de l'autre côté !"
		span = Vector2(7.6, 11.0)
	if cap != "":
		_caption.text = cap
		_caption.modulate.a = minf(clampf((t - span.x) / 0.5, 0.0, 1.0), clampf((span.y - t) / 0.5, 0.0, 1.0))
	else:
		_caption.modulate.a = 0.0

# ---------- écran de victoire ----------

func _show_stats() -> void:
	stats_shown = true
	_caption.modulate.a = 0.0

	_stats_root = Control.new()
	_stats_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_stats_root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.02, 0.1, 0.62)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stats_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stats_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 26)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)

	var title := Label.new()
	title.text = "Félicitations, Bingo !"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color(1, 0.86, 0.3))
	box.add_child(title)

	var sub := Label.new()
	sub.text = "Les trois clés ont ouvert la porte du destin."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 24)
	box.add_child(sub)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 40)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)

	var rows := [
		["Pièces récoltées", GameData.coins, "int"],
		["Clés magiques", GameData.keys, "keys"],
		["Ennemis vaincus", GameData.enemies_killed, "int"],
		["Coups reçus", GameData.hits_taken, "int"],
		["Morts", GameData.deaths, "int"],
		["Temps de jeu", GameData.play_time, "time"],
	]
	for r in rows:
		var name_l := Label.new()
		name_l.text = r[0]
		name_l.custom_minimum_size = Vector2(300, 0)
		name_l.add_theme_font_size_override("font_size", 28)
		grid.add_child(name_l)
		var val_l := Label.new()
		val_l.text = "0"
		val_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		val_l.add_theme_font_size_override("font_size", 28)
		val_l.add_theme_color_override("font_color", Color(1, 0.92, 0.5))
		grid.add_child(val_l)
		_stat_rows.append([val_l, r[1], r[2]])

	var reward := Label.new()
	reward.text = "Récompense : le Trésor du Destin\nTitre : %s" % _rank_title()
	reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward.add_theme_font_size_override("font_size", 26)
	reward.add_theme_color_override("font_color", Color(0.6, 1.0, 0.7))
	box.add_child(reward)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 14)
	box.add_child(buttons)
	var b_replay := _make_button("Rejouer", Color(0.4, 0.85, 0.5), _on_replay)
	var b_menu := _make_button("Menu principal", Color(0.55, 0.82, 1.0), _on_menu)
	var b_quit := _make_button("Quitter", Color(1.0, 0.82, 0.32), get_tree().quit)
	buttons.add_child(b_replay)
	buttons.add_child(b_menu)
	buttons.add_child(b_quit)
	b_replay.grab_focus()

	_stats_root.modulate.a = 0.0
	create_tween().tween_property(_stats_root, "modulate:a", 1.0, 0.8)

func _make_button(text: String, accent: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(180, 52)
	UITheme.style_world_button(b, accent)
	b.pressed.connect(cb)
	return b

func _rank_title() -> String:
	if GameData.deaths == 0:
		return "Légende intouchable"
	if GameData.deaths <= 3:
		return "Maître des clés"
	return "Aventurier tenace"

func _update_counts(delta: float) -> void:
	_count_t += delta
	var i := 0
	for r in _stat_rows:
		var lbl: Label = r[0]
		var k := clampf((_count_t - 0.6 - i * 0.25) / 1.0, 0.0, 1.0)
		match r[2]:
			"int":
				lbl.text = str(roundi(float(r[1]) * k))
			"keys":
				lbl.text = "%d / %d" % [roundi(float(r[1]) * k), GameData.TOTAL_KEYS]
			"time":
				lbl.text = GameData.format_time(float(r[1]) * k)
		i += 1

func _on_replay() -> void:
	GameData.reset_all()
	get_tree().change_scene_to_file(LEVEL_1)

func _on_menu() -> void:
	get_tree().change_scene_to_file(MENU)
