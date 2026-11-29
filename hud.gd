extends Control

@onready var joystick: Control = $JoystickBase
var _jump_requested := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func get_move_vector() -> Vector2:
	if joystick != null and joystick.has_method("get_output"):
		return joystick.call("get_output")
	return Vector2.ZERO

func consume_jump() -> bool:
	var requested := _jump_requested
	_jump_requested = false
	return requested

func _on_jump_button_pressed() -> void:
	_jump_requested = true
