extends CanvasLayer

@onready var button_play: Button = $Control/Buttons/Play
@onready var button_quit: Button = $Control/Buttons/Quit
@onready var win_menu: Control = $Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	win_menu.visible = false
	_connect_signals()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("PauseMenu"):
		_toggle_pause()

func _connect_signals() -> void:
	button_play.pressed.connect(_on_play_pressed)
	button_quit.pressed.connect(_on_quit_pressed)

func _toggle_pause() -> void:
	get_tree().paused = !win_menu.visible
	win_menu.visible = !win_menu.visible

func _on_play_pressed() -> void:
	get_tree().paused = false
	win_menu.visible = false

func _on_quit_pressed() -> void:
	get_tree().quit()
