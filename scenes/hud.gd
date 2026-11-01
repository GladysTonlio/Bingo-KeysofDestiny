extends CanvasLayer

@onready var label: Label = $Counter/CoinLabel
@onready var key_label: Label = $Counter/KeyLabel

func _ready() -> void:
	GameData.coins_changed.connect(_on_coins_changed)
	GameData.keys_changed.connect(_on_keys_changed)
	GameData.reset()
	key_label.text = "%d/%d" % [GameData.keys, GameData.TOTAL_KEYS]

func _on_coins_changed(total: int) -> void:
	label.text = "x %d" % total

func _on_keys_changed(total: int) -> void:
	key_label.text = "%d/%d" % [total, GameData.TOTAL_KEYS]
