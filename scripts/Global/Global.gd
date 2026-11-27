extends Node

#============================================================================#
signal window_focus_changed(is_focused: bool)

#============================================================================#
var _last_screen_bounds: Rect2i = Rect2i()
var _check_timer: Timer

#============================================================================#
func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	_update_window_to_all_screens()
	get_window().always_on_top = true
	if Engine.has_singleton("MousePassthrough"):
		Engine.get_singleton("MousePassthrough").set_passthrough(get_window().get_window_id(), true)
	get_window().focus_entered.connect(_on_focus_entered)
	get_window().focus_exited.connect(_on_focus_exited)
	_check_timer = Timer.new()
	_check_timer.wait_time = 1.0
	_check_timer.timeout.connect(_on_check_screens_timeout)
	add_child(_check_timer)
	_check_timer.start()

#============================================================================#
## Основная функция обновления окна
func _update_window_to_all_screens() -> void:
	var total_rect = _get_all_screens_bounds()
	_last_screen_bounds = total_rect
	DisplayServer.window_set_size(total_rect.size)
	DisplayServer.window_set_position(total_rect.position)

#============================================================================#
## Проверка: изменилось ли расположение/количество мониторов
func _on_check_screens_timeout() -> void:
	var current_rect = _get_all_screens_bounds()
	if current_rect != _last_screen_bounds:
		print("Обнаружено изменение конфигурации мониторов. Обновляем окно...")
		_update_window_to_all_screens()

#============================================================================#
## Вычисляет общий прямоугольник (позицию и размер), покрывающий все мониторы
func _get_all_screens_bounds() -> Rect2i:
	var screen_count = DisplayServer.get_screen_count()
	if screen_count == 0:
		return Rect2i(0, 0, 1920, 1080)
		
	var min_x = 999999
	var min_y = 999999
	var max_x = -999999
	var max_y = -999999
	
	for i in range(screen_count):
		var pos = DisplayServer.screen_get_position(i)
		var size = DisplayServer.screen_get_size(i)
		
		min_x = min(min_x, pos.x)
		min_y = min(min_y, pos.y)
		max_x = max(max_x, pos.x + size.x)
		max_y = max(max_y, pos.y + size.y)
		
	return Rect2i(Vector2i(min_x, min_y), Vector2i(max_x - min_x, max_y - min_y))

#============================================================================#
## Вход/Выход фокуса
func _on_focus_entered() -> void:
	window_focus_changed.emit(true)

func _on_focus_exited() -> void:
	window_focus_changed.emit(false)

#============================================================================#
