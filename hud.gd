extends Control

@onready var joystick: Control = $JoystickBase
@onready var look_zone: Control = $LookZone

var _jump_requested := false
var move_left := false
var move_right := false

var _look_delta := Vector2.ZERO
var _look_touch_index := -1
var _mouse_look_active := false
var _last_look_pos := Vector2.ZERO

@export var touch_look_sensitivity: float = 0.004

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if look_zone:
		look_zone.gui_input.connect(_on_look_zone_gui_input)

func get_move_vector() -> Vector2:
	var button_x := 0.0
	if move_left:
		button_x -= 1.0
	if move_right:
		button_x += 1.0

	var joystick_input: Vector2 = Vector2.ZERO
	if joystick != null and joystick.has_method("get_output"):
		joystick_input = joystick.call("get_output")

	# دکمه‌های چپ و راست و جوی‌استیک با هم ترکیب می‌شوند.
	return (joystick_input + Vector2(button_x, 0.0)).limit_length(1.0)

func consume_jump() -> bool:
	var requested := _jump_requested
	_jump_requested = false
	return requested

## بازیکن هر فریم این را صدا می‌زند تا مقدار چرخش لمسی را بگیرد
func consume_look_delta() -> Vector2:
	var d := _look_delta
	_look_delta = Vector2.ZERO
	return d

func _on_look_zone_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _look_touch_index == -1:
			_look_touch_index = touch.index
			_last_look_pos = touch.position
		elif not touch.pressed and touch.index == _look_touch_index:
			_look_touch_index = -1
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _look_touch_index:
			var delta := drag.position - _last_look_pos
			_last_look_pos = drag.position
			_look_delta += delta * touch_look_sensitivity
	# پشتیبانی از موس برای تست در ادیتور
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_mouse_look_active = event.pressed
	elif event is InputEventMouseMotion and _mouse_look_active:
		var mouse_motion := event as InputEventMouseMotion
		var mouse_delta: Vector2 = mouse_motion.relative
		_look_delta += mouse_delta * touch_look_sensitivity

# ——— سیگنال‌های دکمه چپ ———
func _on_btn_left_button_down() -> void:
	move_left = true

func _on_btn_left_button_up() -> void:
	move_left = false

# ——— سیگنال‌های دکمه راست ———
func _on_btn_right_button_down() -> void:
	move_right = true

func _on_btn_right_button_up() -> void:
	move_right = false

# ——— سیگنال پرش ———
func _on_jump_button_pressed() -> void:
	_jump_requested = true

# دویدن و نشستن تا زمان نگه داشتن دکمه فعال می‌مانند.
var _sprint_held: bool = false
var _crouch_held: bool = false

func is_sprinting() -> bool:
	return _sprint_held

func is_crouching() -> bool:
	return _crouch_held

func _on_sprint_button_down() -> void:
	_sprint_held = true

func _on_sprint_button_up() -> void:
	_sprint_held = false

func _on_crouch_button_down() -> void:
	_crouch_held = true

func _on_crouch_button_up() -> void:
	_crouch_held = false
