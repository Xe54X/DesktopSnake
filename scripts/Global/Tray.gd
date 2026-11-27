extends Node

#============================================================================#
signal settings_requested

#============================================================================#
var is_game_hidden: bool = false

#============================================================================#
func _ready() -> void:
	var icon_image = preload("res://sprites/Icon/Tray.png").get_image()
	NativeTray.init_tray("Desktop Snake", icon_image)
	NativeTray.on_tray_left_clicked.connect(_on_tray_clicked)
	get_window().close_requested.connect(_on_window_close_requested)
	tray_menu()
	NativeTray.on_menu_item_selected.connect(_on_menu_item_selected)

#============================================================================#
func tray_menu():
	NativeTray.add_menu_item(1, tr("loc_tray_Expand"),    false, false)
	NativeTray.add_menu_item(2, tr("loc_tray_Settings"),  false, false)
	NativeTray.add_menu_separator()
	NativeTray.add_menu_item(3, tr("loc_tray_Close"),     false, false)

#============================================================================#
func _on_tray_clicked() -> void:
	is_game_hidden = not is_game_hidden
	if is_game_hidden:
		NativeTray.hide_window()
	else:
		NativeTray.show_window()

#============================================================================#
func _on_window_close_requested() -> void:
	is_game_hidden = true
	NativeTray.hide_window()

#============================================================================#
func _on_menu_item_selected(id: int) -> void:
	match id:
		1:                                                                       ## Развернуть программу
			is_game_hidden = false
			NativeTray.show_window()
		2:                                                                       ## Настройки
			is_game_hidden = false
			NativeTray.show_window()
			emit_signal("settings_requested")
		3:                                                                       ## Закрыть программу
			get_tree().quit()

#============================================================================#
