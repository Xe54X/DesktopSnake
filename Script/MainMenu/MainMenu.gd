extends Control

@export_file("*.tscn") var level: String

@onready var button_play: Button = $Buttons/Play
@onready var button_quit: Button = $Buttons/Quit

func _ready() -> void:
	signal_connect()

func signal_connect():
	button_play.pressed.connect(_on_play_pressed)
	button_quit.pressed.connect(_on_quit_pressed)

func _on_play_pressed():
	get_tree().change_scene_to_file(level)

func _on_quit_pressed():
	get_tree().quit()
