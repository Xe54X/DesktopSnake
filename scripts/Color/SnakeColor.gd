extends VBoxContainer

#============================================================================#
@onready var color_picker: ColorPicker = $ColorPicker

#============================================================================#
func _ready() -> void:
	color_picker.color_changed.connect(_on_color_picker_changed)
	color_picker.color = Config.load_snake_color()

#============================================================================#
func _on_color_picker_changed(new_color: Color) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("set_snake_color"):
		player.set_snake_color(new_color)
	Config.save_snake_color(new_color)

#============================================================================#
