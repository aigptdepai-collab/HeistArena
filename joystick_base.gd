extends Control

@export var knob_path: NodePath = NodePath("JoystickKnob")
@export_range(0.1, 0.9, 0.05) var dead_zone: float = 0.12

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _mouse_active := false
var _knob: Control

func _ready() -> void:
	_knob = get_node_or_null(knob_path) as Control
	mouse_filter = Control.MOUSE_FILTER_STOP
	_update_knob()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			_touch_index = touch.index
			_update_from_position(touch.position)
		elif not touch.pressed and touch.index == _touch_index:
			_reset_stick()
		accept_event()

	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index:
			_update_from_position(drag.position)
			accept_event()

	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and _touch_index == -1:
			_mouse_active = true
			_update_from_position(event.position)
		elif not event.pressed and _mouse_active:
			_reset_stick()
		accept_event()

	elif event is InputEventMouseMotion and _mouse_active:
		_update_from_position(event.position)
		accept_event()

func _update_from_position(local_position: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.38
	var offset: Vector2 = local_position - center
	output = (offset / maxf(radius, 1.0)).limit_length(1.0)

	if output.length() < dead_zone:
		output = Vector2.ZERO

	_update_knob()

func _reset_stick() -> void:
	_touch_index = -1
	_mouse_active = false
	output = Vector2.ZERO
	_update_knob()

func _update_knob() -> void:
	if not is_instance_valid(_knob):
		return

	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.38
	_knob.position = center + output * radius - (_knob.size * 0.5)

func get_output() -> Vector2:
	return output
