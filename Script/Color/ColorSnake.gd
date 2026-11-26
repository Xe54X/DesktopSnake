extends Sprite2D

@export var custom_tint: Color = Color.WHITE

func _ready() -> void:
	add_to_group("snake")
	modulate = custom_tint
