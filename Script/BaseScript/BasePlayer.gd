extends CharacterBody2D
class_name Player

#===================================#
@export_group("Movement")
@export var speed: float = 100.0
@export var rotation_speed: float = 3.0
@export var rotation_acceleration: float = 5.0
@export var auto_rotate_speed: float = 2.0  # Скорость вращения при потере фокуса или включённом Rotate

@export_group("Body")
@export var body_segment_count: int = 5
@export var body_scene: PackedScene
@export var tail_scene: PackedScene
@export var initial_tint: Color = Color.WHITE

@export_group("Input")
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_left: StringName = &""
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var move_right: StringName = &""
@export_custom(PROPERTY_HINT_INPUT_NAME, "") var rotate_action: StringName = &"" # Экшен для переключения вращения

#===================================#
const MAX_HISTORY: int = 1000
const HISTORY_MIN_STEP: float = 0.5
const SEGMENT_LENGTH: float = 8.0

var current_rotation_input: float = 0.0
var base_z_index: int = 10
var position_history: Array[Dictionary] = []
var body_segments: Array[CharacterBody2D] = []
var tail_segment: CharacterBody2D = null
var is_head_colliding: bool = false
var current_tint: Color = Color.WHITE
var is_window_focused: bool = true  # Флаг фокуса окна
var manual_rotate_enabled: bool = false  # Флаг ручного вращения (переключатель)

#===================================#
func _ready():
	z_index = base_z_index + body_segment_count + 2
	call_deferred("create_segments")
	
	if Global:
		Global.window_focus_changed.connect(_on_window_focus_changed)

# Отслеживание фокуса на уровне приложения (надёжнее для borderless)
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_IN:
			is_window_focused = true
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			is_window_focused = false

func _on_window_focus_changed(focused: bool) -> void:
	is_window_focused = focused

#===================================#
func _input(event: InputEvent) -> void:
	# Переключаем ручное вращение при нажатии кнопки Rotate
	if event.is_action_pressed(rotate_action):
		manual_rotate_enabled = not manual_rotate_enabled

#===================================#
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
		body_segments.append(segment)
		
		segment.position = position + dir_back * (SEGMENT_LENGTH * (i + 1))
		segment.rotation = rotation
		segment.z_index = base_z_index + (body_segment_count - 1 - i)
	
	tail_segment = tail_scene.instantiate()
	get_parent().add_child(tail_segment)
	tail_segment.position = position + dir_back * (SEGMENT_LENGTH * (body_segment_count + 1))
	tail_segment.rotation = rotation
	tail_segment.z_index = base_z_index - 1
	
	update_body_segments()
	update_tail()


func _physics_process(delta: float) -> void:
	# --- ЛОГИКА УПРАВЛЕНИЯ И ВРАЩЕНИЯ ---
	
	# Вращаемся, если окно не в фокусе ИЛИ включён ручной режим
	var force_rotate: bool = not is_window_focused or manual_rotate_enabled
	
	if force_rotate:
		# Принудительное вращение по часовой стрелке (ввод игнорируется)
		current_rotation_input = 0.0
		rotation += auto_rotate_speed * delta
	else:
		# Обычное управление
		var target_input: float = Input.get_axis(move_left, move_right)
		current_rotation_input = move_toward(current_rotation_input, target_input, rotation_acceleration * delta)
		rotation += current_rotation_input * rotation_speed * delta
	
	# --- ДВИЖЕНИЕ ---
	velocity = Vector2.RIGHT.rotated(rotation) * speed
	move_and_slide()
	
	is_head_colliding = get_slide_collision_count() > 0
	if is_head_colliding:
		velocity = Vector2.ZERO

	# --- ИСТОРИЯ ПОЗИЦИЙ ---
	if velocity.length() > 1.0:
		position_history.insert(0, {"pos": position, "rot": rotation})
		if position_history.size() > MAX_HISTORY:
			position_history.resize(MAX_HISTORY)
	else:
		if position_history.size() > 0:
			position_history[0] = {"pos": position, "rot": rotation}

	update_body_segments()
	update_tail()

#===================================#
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

#===================================#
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
