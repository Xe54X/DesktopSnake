extends ColorPicker
class_name SColor

func _ready() -> void:
	color_changed.connect(_on_color_changed)

func _on_color_changed(new_color: Color) -> void:
	# Красим всех, кто в группе "snake" — где бы они ни были в дереве
	for segment in get_tree().get_nodes_in_group("snake"):
		segment.modulate = new_color
