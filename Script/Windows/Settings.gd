extends CanvasLayer

@onready var button_close: Button = $Control/Buttons/Close
@onready var win_menu: Control = $Control

func _ready() -> void:
	win_menu.visible = false
	signal_connect()

func signal_connect():
	button_close.pressed.connect(_close_window)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Settings"):
		_on_window()
		get_viewport().set_input_as_handled()

func _on_window():
	win_menu.visible = !win_menu.visible
	_update_mouse_passthrough()

func _close_window():
	win_menu.visible = false
	_update_mouse_passthrough()

func _update_mouse_passthrough():
	# Если меню открыто — отключаем сквозные клики, чтобы можно было нажимать кнопки
	if Engine.has_singleton("MousePassthrough"):
		var passthrough = Engine.get_singleton("MousePassthrough")
		# set_passthrough(window_id, enabled)
		# enabled = false → клики НЕ проходят сквозь окно (можно нажимать кнопки)
		passthrough.set_passthrough(
			get_window().get_window_id(),
			not win_menu.visible
		)
