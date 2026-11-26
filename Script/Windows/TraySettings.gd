extends Node2D # или Node, или Control — зависит от типа вашего корневого узла

# Ссылка на узел настроек. 
# Путь взят со скриншота: HeadPlayer -> Windows -> Settings
@onready var settings_node = $"../Settings"

func _ready() -> void:
	# Подписываемся на сигнал из глобального скрипта Tray
	# Убедитесь, что в настройках проекта Autoload называется "Tray"
	Tray.settings_requested.connect(_on_open_settings)

func _on_open_settings() -> void:
	if settings_node:
		# Вызываем метод открытия, который есть в скрипте настроек
		settings_node.open_settings()
	else:
		print("ОШИБКА: Узел Settings не найден по пути $HeadPlayer/Windows/Settings")
