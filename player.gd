extends CharacterBody3D

@export var speed: float = 8.0
@export var jump_velocity: float = 6.5
@export var acceleration: float = 18.0
@export var deceleration: float = 22.0

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
@onready var follow_camera: Camera3D = $Camera3D
@onready var hud: Node = get_node_or_null("../HUD")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Vector2.ZERO
	if hud != null and hud.has_method("get_move_vector"):
		input_dir = hud.call("get_move_vector")

	# Keyboard controls remain available for testing in the editor.
	var keyboard_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if keyboard_dir.length_squared() > input_dir.length_squared():
		input_dir = keyboard_dir

	if hud != null and hud.has_method("consume_jump") and hud.call("consume_jump"):
		if is_on_floor():
			velocity.y = jump_velocity
	elif Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var camera_basis := follow_camera.global_transform.basis
	var forward := -camera_basis.z
	var right := camera_basis.x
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
