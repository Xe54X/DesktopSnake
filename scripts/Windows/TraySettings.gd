extends Node2D

#============================================================================#
@onready var settings_node = $"../Settings"

#============================================================================#
func _ready() -> void:
	Tray.settings_requested.connect(_on_open_settings)

#============================================================================#
## Открытие настроек через трей
func _on_open_settings() -> void:
	if settings_node:
		settings_node.open_settings()
	else:
		print("ОШИБКА: Узел Settings не найден")

#============================================================================#
