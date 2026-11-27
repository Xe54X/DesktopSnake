extends VBoxContainer

#============================================================================#
signal looping_type_changed(new_type: String)

#============================================================================#
@onready var button_circle: Button = $Buttons/Circle
@onready var button_eight: Button = $Buttons/Eight

#============================================================================#
func _ready() -> void:
	signal_connect()

func signal_connect():
	button_circle.pressed.connect(_on_circle_pressed)
	button_eight.pressed.connect(_on_eight_pressed)

#============================================================================#
func _on_circle_pressed() -> void:
	_set_looping_type("circle")

func _on_eight_pressed() -> void:
	_set_looping_type("eight")

#============================================================================#
func _set_looping_type(looping_type: String) -> void:
	Config.save_looping_type(looping_type)
	looping_type_changed.emit(looping_type)

#============================================================================#
