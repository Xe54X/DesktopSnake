extends VBoxContainer

#============================================================================#
signal snake_length_changed(new_length: int)

#============================================================================#
@onready var edit: LineEdit = $HBoxContainer/Edit
@onready var button_apply: Button = $HBoxContainer/Apply

#============================================================================#
func _ready() -> void:
	signal_connect()
	edit.text = str(Config.load_snake_length())

func signal_connect():
	button_apply.pressed.connect(_on_apply_pressed)
	edit.text_submitted.connect(_on_apply_pressed)

#============================================================================#
func _on_apply_pressed(_text: String = "") -> void:
	var input_text = edit.text.strip_edges()
	if input_text.is_valid_int():
		var new_length = input_text.to_int()
		new_length = clamp(new_length, 3, 100)
		Config.save_snake_length(new_length)
		edit.text = str(new_length)
		snake_length_changed.emit(new_length)
	else:
		edit.text = str(Config.load_snake_length())
		
#============================================================================#
