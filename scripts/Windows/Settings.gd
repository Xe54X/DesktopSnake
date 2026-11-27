extends CanvasLayer

#============================================================================#
@onready var win_settings: Control = $WinSettings
@onready var button_close_win: Button = $WinSettings/CloseWin

#============================================================================#
func _ready() -> void:
	win_settings.visible = false
	signal_connect()
	_update_mouse_passthrough()

func signal_connect():
	button_close_win.pressed.connect(close_settings)

#============================================================================#
## Открытие/Закрытие окна настроек
func open_settings() -> void:
	win_settings.visible = true
	_update_mouse_passthrough()

func close_settings() -> void:
	win_settings.visible = false
	_update_mouse_passthrough()

#============================================================================#
func _update_mouse_passthrough() -> void:
	if Engine.has_singleton("MousePassthrough"):
		var passthrough = Engine.get_singleton("MousePassthrough")
		passthrough.set_passthrough(
			get_window().get_window_id(),
			not win_settings.visible
		)

#============================================================================#
