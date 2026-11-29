extends CharacterBody3D

@export_group("Movement")
@export var walk_speed: float = 5.2
@export var sprint_speed: float = 7.4
@export var crouch_speed: float = 2.7
@export var acceleration: float = 16.0
@export var deceleration: float = 20.0
@export var air_acceleration: float = 4.0
@export var air_deceleration: float = 1.5
@export var jump_velocity: float = 5.2
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.14

@export_group("Crouch")
@export var crouch_height: float = 1.2
@export var crouch_camera_offset: float = 0.38

@export_group("Camera")
@export var mouse_sensitivity: float = 0.0025
@export var touch_camera_sensitivity: float = 1.0
@export var camera_smoothing: float = 12.0
@export var camera_bob_frequency: float = 9.0
@export var camera_bob_amplitude: float = 0.035
@export var sprint_fov: float = 81.0

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

@onready var follow_camera: Camera3D = $Camera3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var hud: Node = get_node_or_null("../HUD")

var _pitch: float = 0.0
var _standing_camera_position: Vector3
var _standing_collision_position: Vector3
var _standing_collision_transform: Transform3D
var _standing_capsule: CapsuleShape3D
var _crouched_capsule: CapsuleShape3D
var _is_crouched: bool = false
var _jump_buffer: float = 0.0
var _coyote_timer: float = 0.0
var _bob_time: float = 0.0

func _ready() -> void:
	_standing_camera_position = follow_camera.position
	_standing_collision_position = collision_shape.position
	_standing_collision_transform = collision_shape.transform

	if collision_shape.shape is CapsuleShape3D:
		_standing_capsule = (collision_shape.shape as CapsuleShape3D).duplicate() as CapsuleShape3D
		_crouched_capsule = _standing_capsule.duplicate() as CapsuleShape3D
		_crouched_capsule.height = maxf(crouch_height, _crouched_capsule.radius * 2.0)

	if DisplayServer.is_touchscreen_available() == false:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(-event.relative.x * mouse_sensitivity, -event.relative.y * mouse_sensitivity)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

func _apply_look(yaw: float, pitch_delta: float) -> void:
	rotate_y(yaw)
	_pitch = clampf(_pitch + pitch_delta, deg_to_rad(-80.0), deg_to_rad(80.0))
	follow_camera.rotation.x = _pitch

func _physics_process(delta: float) -> void:
	_update_look()
	_update_crouch()

	var input_dir: Vector2 = Vector2.ZERO
	if hud != null and hud.has_method("get_move_vector"):
		input_dir = hud.call("get_move_vector")

	var keyboard_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if keyboard_dir.length_squared() > input_dir.length_squared():
		input_dir = keyboard_dir

	var forward: Vector3 = -global_transform.basis.z
	var right: Vector3 = global_transform.basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var direction: Vector3 = (right * input_dir.x) + (forward * -input_dir.y)
	direction = direction.normalized()

	var sprint_requested: bool = Input.is_key_pressed(KEY_SHIFT)
	if hud != null and hud.has_method("is_sprinting"):
		sprint_requested = sprint_requested or hud.call("is_sprinting")

	var target_speed: float = walk_speed
	if _is_crouched:
		target_speed = crouch_speed
	elif sprint_requested and direction != Vector3.ZERO:
		target_speed = sprint_speed

	var horizontal_velocity: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var target_velocity: Vector3 = direction * target_speed
	var movement_rate: float = acceleration if direction != Vector3.ZERO else deceleration

	if not is_on_floor():
		movement_rate = air_acceleration if direction != Vector3.ZERO else air_deceleration

	horizontal_velocity = horizontal_velocity.move_toward(target_velocity, movement_rate * delta)
	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

	_update_jump(delta)

	if not is_on_floor():
		velocity.y -= gravity * delta

	move_and_slide()
	_update_camera_motion(delta, direction, sprint_requested)

func _update_look() -> void:
	if hud != null and hud.has_method("consume_look_delta"):
		var look_delta: Vector2 = hud.call("consume_look_delta")
		if look_delta != Vector2.ZERO:
			_apply_look(-look_delta.x * touch_camera_sensitivity, -look_delta.y * touch_camera_sensitivity)

func _update_jump(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	var jump_requested: bool = Input.is_action_just_pressed("ui_accept")
	if hud != null and hud.has_method("consume_jump"):
		jump_requested = jump_requested or hud.call("consume_jump")

	if jump_requested:
		_jump_buffer = jump_buffer_time
	else:
		_jump_buffer = maxf(_jump_buffer - delta, 0.0)

	if _jump_buffer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer = 0.0
		_coyote_timer = 0.0

func _update_crouch() -> void:
	var crouch_requested: bool = Input.is_key_pressed(KEY_CTRL)
	if hud != null and hud.has_method("is_crouching"):
		crouch_requested = crouch_requested or hud.call("is_crouching")

	if crouch_requested:
		_set_crouched(true)
	elif _is_crouched and _can_stand():
		_set_crouched(false)

func _set_crouched(should_crouch: bool) -> void:
	if should_crouch == _is_crouched or _standing_capsule == null:
		return

	_is_crouched = should_crouch
	if _is_crouched:
		collision_shape.shape = _crouched_capsule
		var height_difference: float = _standing_capsule.height - _crouched_capsule.height
		collision_shape.position = _standing_collision_position - Vector3(0.0, height_difference * 0.5, 0.0)
	else:
		collision_shape.shape = _standing_capsule
		collision_shape.position = _standing_collision_position

func _can_stand() -> bool:
	if _standing_capsule == null:
		return true

	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _standing_capsule
	query.transform = global_transform * _standing_collision_transform
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	query.margin = 0.01

	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _update_camera_motion(delta: float, direction: Vector3, sprinting: bool) -> void:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	var target_camera_position: Vector3 = _standing_camera_position

	if _is_crouched:
		target_camera_position.y -= crouch_camera_offset

	if is_on_floor() and horizontal_speed > 0.15:
		_bob_time += delta * camera_bob_frequency * (1.25 if sprinting and not _is_crouched else 1.0)
		var bob_strength: float = camera_bob_amplitude
		if _is_crouched:
			bob_strength *= 0.45
		target_camera_position.y += sin(_bob_time) * bob_strength
	else:
		_bob_time = 0.0

	var blend: float = 1.0 - exp(-camera_smoothing * delta)
	follow_camera.position = follow_camera.position.lerp(target_camera_position, blend)

	var target_fov: float = sprint_fov if sprinting and direction != Vector3.ZERO and not _is_crouched else 75.0
	follow_camera.fov = lerpf(follow_camera.fov, target_fov, blend)
