extends ColorRect

@onready var knob: Control = $JoystickKnob
var _touch_index := -1
var _center := Vector2.ZERO
var _radius := 0.0
var _output := Vector2.ZERO

func _ready() -> void:
	_update_geometry()
	knob.position = _center - knob.size / 2.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_geometry()

func _update_geometry() -> void:
	_center = size / 2.0
	_radius = min(size.x, size.y) * 0.5 - 8.0

func get_output() -> Vector2:
	return _output

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			_touch_index = touch.index
			_update_knob(touch.position)
		elif not touch.pressed and touch.index == _touch_index:
			_touch_index = -1
			_output = Vector2.ZERO
			knob.position = _center - knob.size / 2.0
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_knob(event.position)

func _update_knob(local_pos: Vector2) -> void:
	var offset := local_pos - _center
	if offset.length() > _radius:
		offset = offset.normalized() * _radius
	knob.position = _center + offset - knob.size / 2.0
	_output = offset / _radius if _radius > 0.0 else Vector2.ZERO
