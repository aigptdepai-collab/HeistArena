extends CharacterBody3D

@export var speed: float = 6.0
@export var jump_velocity: float = 5.5
@export var acceleration: float = 18.0
@export var deceleration: float = 22.0
@export var mouse_sensitivity: float = 0.0025

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
@onready var follow_camera: Camera3D = $Camera3D
@onready var hud: Node = get_node_or_null("../HUD")

var _pitch := 0.0

func _ready() -> void:
	# فقط روی دسکتاپ موس را قفل می‌کنیم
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
	# چرخش نگاه با لمس (سمت راست صفحه)
	if hud != null and hud.has_method("consume_look_delta"):
		var look := hud.call("consume_look_delta") as Vector2
		if look != Vector2.ZERO:
			_apply_look(-look.x, -look.y)

	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Vector2.ZERO
	if hud != null and hud.has_method("get_move_vector"):
		input_dir = hud.call("get_move_vector")

	var keyboard_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if keyboard_dir.length_squared() > input_dir.length_squared():
		input_dir = keyboard_dir

	if hud != null and hud.has_method("consume_jump") and hud.call("consume_jump"):
		if is_on_floor():
			velocity.y = jump_velocity
	elif Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var direction := (right * input_dir.x) + (forward * -input_dir.y)
	direction = direction.normalized()

	if direction != Vector3.ZERO:
		velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)

	move_and_slide()
