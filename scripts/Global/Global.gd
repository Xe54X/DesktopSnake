extends Node

#============================================================================#
signal window_focus_changed(is_focused: bool)

#============================================================================#
func _ready() -> void:
	# Устанавливаем режим окна
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	
	# Устанавливаем размер
	DisplayServer.window_set_size(Vector2i(3840, 1080))
	
	# Устанавливаем позицию
	DisplayServer.window_set_position(Vector2i(0, 0))

	get_window().always_on_top = true

	# Проверка, что мы на Windows и плагин загружен
	if Engine.has_singleton("MousePassthrough"):
		# Включаем сквозной клик для текущего окна
		Engine.get_singleton("MousePassthrough").set_passthrough(
			get_window().get_window_id(), true
		)
	
	# Подключаем сигналы фокуса окна
	get_window().focus_entered.connect(_on_focus_entered)
	get_window().focus_exited.connect(_on_focus_exited)

#============================================================================#
## Вход/Выход фокуса
func _on_focus_entered() -> void:
	window_focus_changed.emit(true)

func _on_focus_exited() -> void:
	window_focus_changed.emit(false)

#============================================================================#
