
extends CanvasLayer

@onready var label: Label = $Counter/CoinLabel
@onready var key_label: Label = $Counter/KeyLabel
@onready var banner: Label = $Banner

func _ready() -> void:
	var hearts := Control.new()
	hearts.set_script(preload("res://scripts/ui/hearts.gd"))
	hearts.position = Vector2(8, 52)
	add_child(hearts)
	GameData.coins_changed.connect(_on_coins_changed)
	GameData.keys_changed.connect(_on_keys_changed)

	# Afficher les totaux déjà conservés dans GameData
	label.text = "x %d" % GameData.coins
	key_label.text = "%d/%d" % [GameData.keys, GameData.TOTAL_KEYS]

	GameData.begin_level.call_deferred()   # note les pièces/clés du début de niveau + sauvegarde
	_show_banner()

func _show_banner() -> void:
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_theme_font_size_override("font_size", 56)
	banner.add_theme_color_override("font_color", Color(1, 0.86, 0.3))
	banner.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	banner.add_theme_constant_override("outline_size", 10)
	banner.modulate.a = 0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      

	var tw := create_tween()
	tw.tween_property(banner, "modulate:a", 1.0, 0.5)
	tw.tween_interval(2.0)
	tw.tween_property(banner, "modulate:a", 0.0, 0.5)
	tw.tween_callback(banner.hide)

func _on_coins_changed(total: int) -> void:
	label.text = "x %d" % total

func _on_keys_changed(total: int) -> void:
	key_label.text = "%d/%d" % [total, GameData.TOTAL_KEYS]
