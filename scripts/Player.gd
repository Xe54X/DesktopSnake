extends CharacterBody2D
class_name Player

#============================================================================#
@export_group("Movement")
@export var speed: float = 100.0
@export var rotation_speed: float = 3.0
@export var rotation_acceleration: float = 5.0
@export var auto_rotate_speed: float = 2.0

@export_group("Body")
@export var body_segment_count: int = 5
@export var body_scene: PackedScene
@export var tail_scene: PackedScene
@export var initial_tint: Color = Color.WHITE

@export_group("Input")
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_left: StringName = &""
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_right: StringName = &""
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var rotate_action: StringName = &""
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var reset_action: StringName = &"Reset"

#============================================================================#
const MAX_HISTORY: int = 1000
const HISTORY_MIN_STEP: float = 0.5
const SEGMENT_LENGTH: float = 8.0

#============================================================================#
var current_rotation_input: float = 0.0
var base_z_index: int = 10
var position_history: Array[Dictionary] = []
var body_segments: Array[CharacterBody2D] = []
var tail_segment: CharacterBody2D = null
var is_head_colliding: bool = false
var current_tint: Color = Color.WHITE
var is_window_focused: bool = true
var manual_rotate_enabled: bool = false
var looping_type: String = "circle"
var time_elapsed: float = 0.0

#============================================================================#
@onready var snake_length_ui = $Windows/Settings/WinSettings/Settings/SnakeSettings/VBoxContainer/SnakeLength
@onready var looping_type_ui = $Windows/Settings/WinSettings/Settings/SnakeSettings/VBoxContainer/LoopingType

#============================================================================#
func _ready():
	add_to_group("player")
	add_to_group("snake")
	body_segment_count = Config.load_snake_length()
	looping_type = Config.load_looping_type()
	z_index = base_z_index + body_segment_count + 2
	if snake_length_ui:
		snake_length_ui.snake_length_changed.connect(_on_snake_length_changed)
	if looping_type_ui:
		looping_type_ui.looping_type_changed.connect(_on_looping_type_changed)
	call_deferred("create_segments")
	if Global:
		Global.window_focus_changed.connect(_on_window_focus_changed)
	await get_tree().process_frame
	if Config:
		set_snake_color(Config.load_snake_color())

#============================================================================#
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_IN:
			is_window_focused = true
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			is_window_focused = false

func _on_window_focus_changed(focused: bool) -> void:
	is_window_focused = focused

#============================================================================#
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(rotate_action):
		manual_rotate_enabled = not manual_rotate_enabled
	if event.is_action_pressed(reset_action):
		reset_position()

#============================================================================#
## Сброс змейки в центр экрана
func reset_position() -> void:
	var screen_size = get_viewport().get_visible_rect().size
	var center_pos = screen_size / 2.0
	position = center_pos
	rotation = 0.0
	velocity = Vector2.ZERO
	time_elapsed = 0.0
	current_rotation_input = 0.0
	create_segments()

#============================================================================#
func create_segments():
	for segment in body_segments:
		if is_instance_valid(segment):
			segment.queue_free()
	body_segments.clear()
	if tail_segment and is_instance_valid(tail_segment):
		tail_segment.queue_free()
	tail_segment = null
	position_history.clear()
	var dir_back = -Vector2.RIGHT.rotated(rotation)
	var total_len = SEGMENT_LENGTH * (body_segment_count + 1) + SEGMENT_LENGTH
	var steps = max(2, int(total_len / HISTORY_MIN_STEP))
	for i in steps:
		var t = float(i) / float(steps - 1)
		position_history.append({
			"pos": position + dir_back * (total_len * t),
			"rot": rotation
		})
	position_history.reverse()
	for i in range(body_segment_count):
		var segment = body_scene.instantiate()
		get_parent().add_child(segment)
		segment.add_to_group("snake")
		body_segments.append(segment)
		segment.position = position + dir_back * (SEGMENT_LENGTH * (i + 1))
		segment.rotation = rotation
		segment.z_index = base_z_index + (body_segment_count - 1 - i)
	tail_segment = tail_scene.instantiate()
	get_parent().add_child(tail_segment)
	tail_segment.add_to_group("snake")
	tail_segment.position = position + dir_back * (SEGMENT_LENGTH * (body_segment_count + 1))
	tail_segment.rotation = rotation
	tail_segment.z_index = base_z_index - 1
	update_body_segments()
	update_tail()
	set_snake_color(current_tint)

#============================================================================#
func _physics_process(delta: float) -> void:
	var force_rotate: bool = not is_window_focused or manual_rotate_enabled
	if force_rotate:
		current_rotation_input = 0.0
		if looping_type == "circle":
			rotation += auto_rotate_speed * delta
		elif looping_type == "eight":
			time_elapsed += delta * auto_rotate_speed * 0.444
			var t = time_elapsed
			var sin_t = sin(t)
			var cos_t = cos(t)
			var sin2_t = sin_t * sin_t
			var denominator = 1.0 + sin2_t
			var dx_dt = (-sin_t * denominator - cos_t * 2.0 * sin_t * cos_t) / (denominator * denominator)
			var dy_dt = ((cos_t * cos_t - sin2_t) * denominator - sin_t * cos_t * 2.0 * sin_t * cos_t) / (denominator * denominator)
			var target_angle = atan2(dy_dt, dx_dt)
			var angle_diff = wrapf(target_angle - rotation, -PI, PI)
			var max_rotation_step = auto_rotate_speed * delta
			rotation += clamp(angle_diff, -max_rotation_step, max_rotation_step)
	else:
		var target_input: float = Input.get_axis(move_left, move_right)
		current_rotation_input = move_toward(current_rotation_input, target_input, rotation_acceleration * delta)
		rotation += current_rotation_input * rotation_speed * delta
	velocity = Vector2.RIGHT.rotated(rotation) * speed
	move_and_slide()
	is_head_colliding = get_slide_collision_count() > 0
	if is_head_colliding:
		velocity = Vector2.ZERO
	if velocity.length() > 1.0:
		position_history.insert(0, {"pos": position, "rot": rotation})
		if position_history.size() > MAX_HISTORY:
			position_history.resize(MAX_HISTORY)
	else:
		if position_history.size() > 0:
			position_history[0] = {"pos": position, "rot": rotation}
	update_body_segments()
	update_tail()

#============================================================================#
func update_body_segments():
	for i in range(body_segments.size()):
		if i >= body_segments.size() or not is_instance_valid(body_segments[i]):
			continue
		var distance_back = SEGMENT_LENGTH * (i + 1)
		var target_data = get_exact_position_at_distance(distance_back)
		if target_data:
			body_segments[i].position = target_data.pos
			body_segments[i].rotation = target_data.rot

func update_tail():
	if tail_segment and is_instance_valid(tail_segment):
		var distance_back = SEGMENT_LENGTH * (body_segment_count + 1)
		var target_data = get_exact_position_at_distance(distance_back)
		if target_data:
			tail_segment.position = target_data.pos
			tail_segment.rotation = target_data.rot

#============================================================================#
func get_exact_position_at_distance(distance: float) -> Dictionary:
	if position_history.size() < 2:
		return {"pos": position, "rot": rotation}
	var traveled = 0.0
	for i in range(position_history.size() - 1):
		var point_a = position_history[i]
		var point_b = position_history[i + 1]
		var segment_length = point_a.pos.distance_to(point_b.pos)
		if traveled + segment_length >= distance:
			if segment_length < 0.001:
				return {"pos": point_a.pos, "rot": point_a.rot}
			var t = (distance - traveled) / segment_length
			var interpolated_position = point_a.pos.lerp(point_b.pos, t)
			var interpolated_rotation = lerp_angle(point_a.rot, point_b.rot, t)
			return {"pos": interpolated_position, "rot": interpolated_rotation}
		traveled += segment_length
	var last = position_history[-1]
	return {"pos": last.pos, "rot": last.rot}

#============================================================================#
func set_snake_color(new_color: Color) -> void:
	current_tint = new_color
	for part in get_tree().get_nodes_in_group("snake"):
		for child in part.get_children():
			if child is Sprite2D and child.name != "Eye":
				child.modulate = new_color

#============================================================================#
func set_snake_length(new_length: int) -> void:
	body_segment_count = new_length
	z_index = base_z_index + body_segment_count + 2
	create_segments()

func get_snake_length() -> int:
	return body_segment_count

func _on_snake_length_changed(new_length: int) -> void:
	set_snake_length(new_length)

#============================================================================#
func _on_looping_type_changed(new_type: String) -> void:
	looping_type = new_type
	time_elapsed = 0.0
	
#============================================================================#
