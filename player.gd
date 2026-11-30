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

@export_group("Character")
@export var character_scene_path: String = "res://assets/characters/Ty.fbx"
@export var character_scale: float = 1.0
@export var character_y_offset: float = -0.9
@export var show_character_body: bool = true
@export var auto_load_animations: bool = false # Enable only after FBX clips are retargeted to Ty skeleton.

@export_group("Animation")
@export_range(0.0, 0.6, 0.01) var animation_blend_time: float = 0.18
@export_range(0.5, 1.5, 0.05) var animation_speed_min: float = 0.8
@export_range(0.5, 1.5, 0.05) var animation_speed_max: float = 1.2

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

@onready var follow_camera: Camera3D = $Camera3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var hud: Node = get_node_or_null("../HUD")
@onready var character_slot: Node3D = get_node_or_null("CharacterSlot")

var character_root: Node3D = null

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

var _anim_player: AnimationPlayer
var _current_anim: String = ""
var _anim_map: Dictionary = {}
var _was_on_floor: bool = true
const LIB_NAME: String = "loco"

const ANIM_FILES: Dictionary = {
	"res://assets/animations/Idle.fbx": "idle",
	"res://assets/animations/Rifle Idle.fbx": "idle",
	"res://assets/animations/Walking.fbx": "walk",
	"res://assets/animations/Run Forward.fbx": "run",
	"res://assets/animations/Walking Backwards.fbx": "walk_back",
	"res://assets/animations/Strafe Left.fbx": "strafe_left",
	"res://assets/animations/Strafe Right.fbx": "strafe_right",
	"res://assets/animations/Idle Crouching Aiming.fbx": "crouch_idle",
	"res://assets/animations/Crouch Walking.fbx": "crouch_walk",
	"res://assets/animations/Rifle Jump.fbx": "jump",
	"res://assets/animations/Death.fbx": "death",
	"res://assets/animations/Hit Reaction.fbx": "hit",
	"res://assets/animations/Firing Rifle standing.fbx": "fire",
	"res://assets/animations/Firing Rifle running.fbx": "fire_run",
	"res://assets/animations/Reloading.fbx": "reload",
	"res://assets/animations/Rifle Aiming Idle.fbx": "aim",
}

const ANIM_CANDIDATES: Dictionary = {
	"idle": ["idle", "Idle", "Rifle Idle", "mixamo"],
	"walk": ["walk", "Walking", "Walk"],
	"run": ["run", "Run Forward", "Running", "Run"],
	"walk_back": ["walk_back", "Walking Backwards"],
	"strafe_left": ["strafe_left", "Strafe Left"],
	"strafe_right": ["strafe_right", "Strafe Right"],
	"crouch_idle": ["crouch_idle", "Idle Crouching"],
	"crouch_walk": ["crouch_walk", "Crouch Walking"],
	"jump": ["jump", "Rifle Jump", "Jump"],
	"death": ["death", "Death"],
	"hit": ["hit", "Hit Reaction"],
	"fire": ["fire", "Firing"],
	"aim": ["aim", "Aiming"],
	"reload": ["reload", "Reload"],
}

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

	call_deferred("_setup_character")

func _setup_character() -> void:
	_load_character_model()

	if character_root == null:
		push_warning("Player: character model not loaded. Movement still works without it.")
		return

	character_root.scale = Vector3.ONE * character_scale
	character_root.position = Vector3(0.0, character_y_offset, 0.0)
	character_root.visible = show_character_body

	_anim_player = character_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim_player == null:
		_anim_player = AnimationPlayer.new()
		_anim_player.name = "AnimationPlayer"
		character_root.add_child(_anim_player)
		print("Player: created AnimationPlayer on character")

	if auto_load_animations:
		_auto_load_animation_fbx()

	_build_anim_map()
	_play_anim("idle", true)

func _load_character_model() -> void:
	if character_slot == null:
		character_slot = Node3D.new()
		character_slot.name = "CharacterSlot"
		add_child(character_slot)

	# پاک کردن مدل قبلی
	for child in character_slot.get_children():
		child.queue_free()

	if character_scene_path.is_empty() or not ResourceLoader.exists(character_scene_path):
		push_warning("Character path missing: " + character_scene_path)
		return

	var packed: Resource = load(character_scene_path)
	if packed == null or not (packed is PackedScene):
		push_warning("Could not load character as PackedScene: " + character_scene_path)
		return

	var inst: Node = (packed as PackedScene).instantiate()
	if inst == null:
		return

	character_slot.add_child(inst)
	if inst is Node3D:
		character_root = inst as Node3D
	else:
		character_root = character_slot

	print("Player: character loaded -> ", character_scene_path)

func _auto_load_animation_fbx() -> void:
	if _anim_player == null:
		return

	var lib: AnimationLibrary = AnimationLibrary.new()
	var loaded_count: int = 0

	for path_variant in ANIM_FILES.keys():
		var path: String = str(path_variant)
		var logical: String = str(ANIM_FILES[path_variant])
		if not ResourceLoader.exists(path):
			continue

		var packed: Resource = load(path)
		if packed == null:
			continue

		if packed is Animation:
			lib.add_animation(logical, packed as Animation)
			loaded_count += 1
			continue

		if not (packed is PackedScene):
			continue

		var inst: Node = (packed as PackedScene).instantiate()
		var src_player: AnimationPlayer = inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if src_player == null:
			inst.queue_free()
			continue

		var anim_list: PackedStringArray = src_player.get_animation_list()
		var best_anim: Animation = null
		for anim_name in anim_list:
			var a: Animation = src_player.get_animation(anim_name)
			if a != null and a.get_track_count() > 0:
				if best_anim == null or a.length > best_anim.length:
					best_anim = a

		if best_anim != null:
			var copied: Animation = best_anim.duplicate(true) as Animation
			if logical in ["idle", "walk", "run", "walk_back", "strafe_left", "strafe_right", "crouch_idle", "crouch_walk", "aim"]:
				copied.loop_mode = Animation.LOOP_LINEAR
			lib.add_animation(logical, copied)
			loaded_count += 1
			print("Loaded animation '", logical, "' from ", path.get_file())

		inst.queue_free()

	if loaded_count > 0:
		if _anim_player.has_animation_library(LIB_NAME):
			_anim_player.remove_animation_library(LIB_NAME)
		_anim_player.add_animation_library(LIB_NAME, lib)
		print("Auto-loaded ", loaded_count, " animations into library '", LIB_NAME, "'")
	else:
		push_warning("No animations auto-loaded. Reimport FBX files in Godot, then run again.")

func _build_anim_map() -> void:
	_anim_map.clear()
	if _anim_player == null:
		return

	var available: PackedStringArray = _anim_player.get_animation_list()
	for logical_variant in ANIM_CANDIDATES.keys():
		var logical_name: String = str(logical_variant)
		var lib_path: String = LIB_NAME + "/" + logical_name
		if _anim_player.has_animation(lib_path):
			_anim_map[logical_name] = lib_path
			continue

		var candidates: Array = ANIM_CANDIDATES[logical_variant]
		for candidate_variant in candidates:
			var candidate: String = str(candidate_variant)
			for anim_name in available:
				var anim_str: String = str(anim_name)
				if anim_str == candidate or anim_str.get_file() == candidate \
					or anim_str.to_lower().contains(candidate.to_lower()):
					_anim_map[logical_name] = anim_str
					break
			if _anim_map.has(logical_name):
				break

	print("Player animations mapped: ", _anim_map)
	if _anim_map.is_empty():
		print("Available animations: ", available)

func _get_animation_speed(logical_name: String) -> float:
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	var reference_speed: float = walk_speed

	if logical_name == "run":
		reference_speed = sprint_speed
	elif logical_name == "crouch_walk":
		reference_speed = crouch_speed
	elif logical_name not in ["walk", "walk_back", "strafe_left", "strafe_right"]:
		return 1.0

	if reference_speed <= 0.01:
		return 1.0

	return clampf(horizontal_speed / reference_speed, animation_speed_min, animation_speed_max)

func _play_anim(logical_name: String, force: bool = false) -> void:
	if _anim_player == null or not _anim_map.has(logical_name):
		return

	var target: String = str(_anim_map[logical_name])
	if not _anim_player.has_animation(target):
		return

	var playback_speed: float = _get_animation_speed(logical_name)
	if not force and _current_anim == target and _anim_player.is_playing():
		_anim_player.speed_scale = playback_speed
		return

	_current_anim = target
	_anim_player.play(target, animation_blend_time, playback_speed)

func _update_animation(direction: Vector3, sprinting: bool) -> void:
	if _anim_player == null:
		return

	var on_floor: bool = is_on_floor()
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()

	if not on_floor:
		_play_anim("jump")
		_was_on_floor = false
		return

	_was_on_floor = on_floor

	if horizontal_speed < 0.15 or direction == Vector3.ZERO:
		if _is_crouched:
			_play_anim("crouch_idle")
		else:
			_play_anim("idle")
		return

	var local_dir: Vector3 = global_transform.basis.inverse() * direction
	var forward_amount: float = -local_dir.z
	var right_amount: float = local_dir.x

	if _is_crouched:
		_play_anim("crouch_walk")
		return

	if forward_amount < -0.45:
		_play_anim("walk_back")
		return

	if absf(right_amount) > absf(forward_amount) and absf(right_amount) > 0.4:
		if right_amount > 0.0:
			_play_anim("strafe_right")
		else:
			_play_anim("strafe_left")
		return

	if sprinting:
		_play_anim("run")
	else:
		_play_anim("walk")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
		_apply_look(-mouse_motion.relative.x * mouse_sensitivity, -mouse_motion.relative.y * mouse_sensitivity)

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
	_update_animation(direction, sprint_requested)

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
