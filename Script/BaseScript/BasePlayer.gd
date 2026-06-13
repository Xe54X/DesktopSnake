extends CharacterBody2D

#===================================#
@export var speed: float = 100.0
@export var rotation_speed: float = 3.0
@export var rotation_acceleration: float = 5.0
@export var body_segment_count: int = 5
@export var segment_distance: float = 8.0
@export var base_z_index: int = 10

#===================================#
var current_rotation_input: float = 0.0
var position_history: Array = []
var body_segments: Array[CharacterBody2D] = []
var tail_segment: CharacterBody2D = null
var is_head_colliding: bool = false

#===================================#
@onready var segment_scene = preload("res://Tscn/Player/BodyPlayer.tscn")
@onready var tail_scene = preload("res://Tscn/Player/TailPlayer.tscn")

#===================================#
func _ready():
	z_index = base_z_index + body_segment_count + 2
	call_deferred("create_segments")

#===================================#
func create_segments():
	for segment in body_segments:
		if is_instance_valid(segment):
			segment.queue_free()
	body_segments.clear()
	if tail_segment and is_instance_valid(tail_segment):
		tail_segment.queue_free()
	tail_segment = null
	for i in range(body_segment_count):
		var segment = segment_scene.instantiate()
		get_parent().add_child(segment)
		body_segments.append(segment)
		segment.position = position - Vector2(segment_distance * (i + 1), 0)
		segment.rotation = rotation
		segment.z_index = base_z_index + (body_segment_count - 1 - i)
	tail_segment = tail_scene.instantiate()
	get_parent().add_child(tail_segment)
	tail_segment.position = position - Vector2(segment_distance * (body_segment_count + 1), 0)
	tail_segment.rotation = rotation
	tail_segment.z_index = base_z_index - 1
	position_history.clear()

#===================================#
func _physics_process(delta: float) -> void:
	var target_input: float = Input.get_axis("MoveLeft", "MoveRight")
	current_rotation_input = move_toward(current_rotation_input, target_input, rotation_acceleration * delta)
	rotation += current_rotation_input * rotation_speed * delta
	velocity = Vector2.RIGHT.rotated(rotation) * speed
	move_and_slide()
	is_head_colliding = get_slide_collision_count() > 0
	if is_head_colliding:
		velocity = Vector2.ZERO
	if velocity.length() > 1.0:
		position_history.insert(0, {"pos": position, "rot": rotation})
	else:
		if position_history.size() > 0:
			position_history[0] = {"pos": position, "rot": rotation}
		else:
			position_history.insert(0, {"pos": position, "rot": rotation})
	var max_history = 1000
	if position_history.size() > max_history:
		position_history.resize(max_history)
	update_body_segments()
	update_tail()

#===================================#
func update_body_segments():
	for i in range(body_segments.size()):
		if i >= body_segments.size() or not is_instance_valid(body_segments[i]):
			continue
		var distance_back = segment_distance * (i + 1)
		var target_data = get_exact_position_at_distance(distance_back)
		if target_data:
			body_segments[i].position = target_data.pos
			body_segments[i].rotation = target_data.rot

func update_tail():
	if tail_segment and is_instance_valid(tail_segment):
		var distance_back = segment_distance * (body_segment_count + 1)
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
