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
## Сохранение/Загрузка длины змейки
func save_snake_length(new_length: int) -> void:
	config.set_value("player", "snake_length", new_length)
	config.save(CONFIG_PATH)

func load_snake_length() -> int:
	return config.get_value("player", "snake_length", 5)

#============================================================================#
## Сохранение/Загрузка типа зацикленного движения
func save_looping_type(looping_type: String) -> void:
	config.set_value("player", "looping_type", looping_type)
	config.save(CONFIG_PATH)

func load_looping_type() -> String:
	return config.get_value("player", "looping_type", "circle")
#============================================================================#
