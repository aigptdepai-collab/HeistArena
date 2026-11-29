extends Control

@export var knob_path: NodePath = NodePath("JoystickKnob")
@export_range(0.1, 0.9, 0.05) var dead_zone: float = 0.12

var output: Vector2 = Vector2.ZERO
var _active := false
var _knob: Control

func _ready() -> void:
	_knob = get_node_or_null(knob_path) as Control
	mouse_filter = Control.MOUSE_FILTER_STOP
	_update_knob()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_active = event.pressed
		if _active:
			_update_from_position(event.position)
		else:
			_reset_stick()
		accept_event()
	elif event is InputEventScreenDrag and _active:
		_update_from_position(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_active = event.pressed
		if _active:
			_update_from_position(event.position)
		else:
			_reset_stick()
		accept_event()
	elif event is InputEventMouseMotion and _active:
		_update_from_position(event.position)
		accept_event()

func _update_from_position(local_position: Vector2) -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.38
	var offset := local_position - center
	output = (offset / maxf(radius, 1.0)).limit_length(1.0)
	if output.length() < dead_zone:
		output = Vector2.ZERO
	_update_knob()

func _reset_stick() -> void:
	_active = false
	output = Vector2.ZERO
	_update_knob()

func _update_knob() -> void:
	if not is_instance_valid(_knob):
		return
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.38
	_knob.position = center + output * radius - (_knob.size * 0.5)

func get_output() -> Vector2:
	return output
