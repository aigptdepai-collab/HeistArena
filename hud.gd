extends Control

@onready var joystick: Control = $JoystickBase

var _jump_requested := false
var move_left := false
var move_right := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func get_move_vector() -> Vector2:
	# دکمه‌های چپ/راست اولویت دارند (روش ساده و قابل اعتماد)
	var x := 0.0
	if move_left:
		x -= 1.0
	if move_right:
		x += 1.0

	if x != 0.0:
		return Vector2(x, 0.0)

	# اگر دکمه فشرده نبود، از جوی‌استیک استفاده کن
	if joystick != null and joystick.has_method("get_output"):
		return joystick.call("get_output")

	return Vector2.ZERO

func consume_jump() -> bool:
	var requested := _jump_requested
	_jump_requested = false
	return requested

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
