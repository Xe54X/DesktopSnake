extends ScrollContainer

#============================================================================#
@onready var win_language: ScrollContainer = $"../Language"
@onready var win_snake_settings: ScrollContainer = $"../SnakeSettings"
@onready var button_win_language: Button = $HBoxContainer/Language
@onready var button_win_settings_snake: Button = $HBoxContainer/SettingsSnake

#============================================================================#
func _ready() -> void:
	win_language.visible = true
	win_snake_settings.visible = false
	signal_conect()

func signal_conect():
	button_win_language.pressed.connect(_on_language_pressed)
	button_win_settings_snake.pressed.connect(_on_settings_snake_pressed)

#============================================================================#
func _on_language_pressed():
	win_language.visible = true
	win_snake_settings.visible = !win_language.visible

#============================================================================#
func _on_settings_snake_pressed():
	win_snake_settings.visible = true
	win_language.visible = !win_snake_settings.visible

#============================================================================#
