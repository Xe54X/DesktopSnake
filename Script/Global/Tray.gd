extends Node

var is_game_hidden: bool = false

func _ready() -> void:
	# Попытка скрыть иконку с панели задач (если поддерживается в вашей сборке Godot 4.7)
	# Это не скроет окно, но может убрать иконку.
	# Если метод вызовет ошибку, закомментируйте эти строки.
	if DisplayServer.has_method("window_set_flag"):
		# Флаг SKIP_TASKBAR может отсутствовать в вашей версии.
		# В некоторых сборках он есть как константа.
		pass 

	var icon_image = preload("res://Sptire/Icon/Tray.png").get_image()
	NativeTray.init_tray("SSSnaks", icon_image)
	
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
		1:
			is_game_hidden = false
			NativeTray.show_window()
		2:
			print("Открыть настройки")
		3:
			get_tree().quit()
