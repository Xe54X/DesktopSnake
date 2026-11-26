extends CanvasLayer

@onready var panel: ColorRect = $ColorRect

func _ready() -> void:
	panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ColorOptions"):
		panel.visible = not panel.visible
		get_viewport().set_input_as_handled()
