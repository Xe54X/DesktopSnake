extends CanvasLayer

#============================================================================#
@onready var win_settings: Control = $WinSettings
@onready var button_close_win: Button = $WinSettings/CloseWin
@onready var button_loc_rus: Button = $WinSettings/Settings/Language/VBoxContainer/Buttons/Rus
@onready var button_loc_eng: Button = $WinSettings/Settings/Language/VBoxContainer/Buttons/Eng
@onready var anim: AnimationPlayer = $Anim

#============================================================================#
func _ready() -> void:
	win_settings.visible = false
	signal_connect()
	_update_mouse_passthrough()
	var saved_locale = Config.load_language()
	_set_language(saved_locale)

func signal_connect():
	button_close_win.pressed.connect(close_settings)
	button_loc_rus.pressed.connect(_on_language_rus_pressed)
	button_loc_eng.pressed.connect(_on_language_eng_pressed)

#============================================================================#
## Открытие/Закрытие окна настроек
func open_settings() -> void:
	win_settings.visible = true
	_update_mouse_passthrough()
	anim.play("WinIn")

func close_settings() -> void:
	anim.play("WinOut")
	await anim.animation_finished
	win_settings.visible = false
	_update_mouse_passthrough()

#============================================================================#
## Локализация
func _on_language_rus_pressed() -> void:
	_set_language("ru")

func _on_language_eng_pressed() -> void:
	_set_language("en")

func _set_language(locale_code: String) -> void:
	TranslationServer.set_locale(locale_code)
	Config.save_language(locale_code)

#============================================================================#
func _update_mouse_passthrough() -> void:
	if Engine.has_singleton("MousePassthrough"):
		var passthrough = Engine.get_singleton("MousePassthrough")
		passthrough.set_passthrough(
			get_window().get_window_id(),
			not win_settings.visible
		)
#============================================================================#
