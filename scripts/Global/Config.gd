extends Node

#============================================================================#
const CONFIG_PATH = "user://Config.cfg"
var config = ConfigFile.new()

#============================================================================#
func _ready() -> void:
	config.load(CONFIG_PATH)

#============================================================================#
## Сохранение/Загрузка цвета змейки
func save_snake_color(new_color: Color) -> void:
	config.set_value("player", "color", new_color)
	config.save(CONFIG_PATH)

func load_snake_color() -> Color:
	return config.get_value("player", "color", Color.WHITE)

#============================================================================#
## Сохранение/Загрузка языка
func save_language(locale: String) -> void:
	config.set_value("settings", "language", locale)
	config.save(CONFIG_PATH)

func load_language() -> String:
	return config.get_value("settings", "language", "en")
#============================================================================#
