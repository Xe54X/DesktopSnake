extends Node

# Сигнал, который сообщает главной сцене, что нужно открыть настройки
signal settings_requested

var is_game_hidden: bool = false

func _ready() -> void:
	var icon_image = preload("res://Sptire/Icon/Tray.png").get_image()
	NativeTray.init_tray("Desktop Snake", icon_image)
	
	NativeTray.on_tray_left_clicked.connect(_on_tray_clicked)
	get_window().close_requested.connect(_on_window_close_requested)
	
	NativeTray.add_menu_item(1, "Показать игру", false, false)
	NativeTray.add_menu_item(2, "Настройки", false, false)
	NativeTray.add_menu_separator()
	NativeTray.add_menu_item(3, "Выход", false, false)
	
	NativeTray.on_menu_item_selected.connect(_on_menu_item_selected)

func _on_tray_clicked() -> void:
	is_game_hidden = not is_game_hidden
	if is_game_hidden:
		NativeTray.hide_window()
	else:
		NativeTray.show_window()

func _on_window_close_requested() -> void:
	is_game_hidden = true
	NativeTray.hide_window()

func _on_menu_item_selected(id: int) -> void:
	match id:
		1: # "Показать игру"
			is_game_hidden = false
			NativeTray.show_window()
		2: # "Настройки"
			# Показываем окно игры (чтобы настройки было видно)
			is_game_hidden = false
			NativeTray.show_window()
			# Отправляем сигнал главной сцене
			emit_signal("settings_requested")
		3: # "Выход"
			get_tree().quit()
