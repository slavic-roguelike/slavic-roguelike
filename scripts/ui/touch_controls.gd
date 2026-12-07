## Экранное управление: стик слева, кнопки удара и рывка справа.
## Нажимает те же действия, что и клавиатура. Поддерживает несколько пальцев.
## Видно на сенсорных экранах; на ПК включается клавишей T (мышь = палец).
extends Control

const STICK_RADIUS := 64.0
const STICK_DEADZONE := 0.25
const ATTACK_RADIUS := 52.0
const DASH_RADIUS := 38.0
const MOUSE_FINGER := -2

var player: Player

var _stick_finger := -1
var _stick_center := Vector2.ZERO
var _stick_offset := Vector2.ZERO
var _button_fingers := {}  # палец -> действие


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = DisplayServer.is_touchscreen_available()


func _exit_tree() -> void:
	_release_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_release_all()


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_touch"):
		visible = not visible
		_release_all()
		return
	if not visible:
		return
	if event is InputEventScreenTouch:
		_touch(event.index, _local(event.position), event.pressed)
	elif event is InputEventScreenDrag:
		_drag(event.index, _local(event.position))
	elif event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_touch(MOUSE_FINGER, _local(event.position), event.pressed)
		elif event is InputEventMouseMotion:
			_drag(MOUSE_FINGER, _local(event.position))


func _local(point: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * point


func _attack_center() -> Vector2:
	return size - Vector2(100, 100)


func _dash_center() -> Vector2:
	return size - Vector2(222, 70)


func _touch(finger: int, point: Vector2, pressed: bool) -> void:
	if pressed:
		if point.distance_to(_attack_center()) <= ATTACK_RADIUS * 1.2:
			_press(finger, &"attack")
		elif point.distance_to(_dash_center()) <= DASH_RADIUS * 1.3:
			_press(finger, &"dash")
		elif point.x < size.x * 0.5 and point.y > size.y * 0.25 and _stick_finger == -1:
			# Стик появляется там, где коснулся палец.
			_stick_finger = finger
			_stick_center = point
			_stick_offset = Vector2.ZERO
	elif finger == _stick_finger:
		_release_stick()
	elif _button_fingers.has(finger):
		Input.action_release(_button_fingers[finger])
		_button_fingers.erase(finger)


func _press(finger: int, action: StringName) -> void:
	_button_fingers[finger] = action
	Input.action_press(action)


func _drag(finger: int, point: Vector2) -> void:
	if finger != _stick_finger:
		return
	_stick_offset = (point - _stick_center).limit_length(STICK_RADIUS)
	var value := _stick_offset / STICK_RADIUS
	value = Vector2.ZERO if value.length() < STICK_DEADZONE else value.normalized()
	_set_axis(&"move_left", -value.x)
	_set_axis(&"move_right", value.x)
	_set_axis(&"move_up", -value.y)
	_set_axis(&"move_down", value.y)


func _set_axis(action: StringName, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _release_stick() -> void:
	_stick_finger = -1
	_stick_offset = Vector2.ZERO
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		Input.action_release(action)


func _release_all() -> void:
	if _stick_finger != -1:
		_release_stick()
	for action: StringName in _button_fingers.values():
		Input.action_release(action)
	_button_fingers.clear()


func _draw() -> void:
	var center := _stick_center if _stick_finger != -1 else Vector2(120, size.y - 120)
	draw_circle(center, STICK_RADIUS, Color(1, 1, 1, 0.12))
	draw_arc(center, STICK_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.4), 2.0)
	draw_circle(center + _stick_offset, 26.0, Color(1, 1, 1, 0.35))
	_draw_button(_attack_center(), ATTACK_RADIUS, "УДАР", &"attack", true)
	var dashes := player.ready_dashes() if player else 0
	_draw_button(_dash_center(), DASH_RADIUS, "РЫВОК", &"dash", dashes > 0)


func _draw_button(center: Vector2, radius: float, text: String, action: StringName, enabled: bool) -> void:
	var alpha := 0.35 if Input.is_action_pressed(action) else 0.16
	draw_circle(center, radius, Color(1, 1, 1, alpha if enabled else 0.05))
	draw_arc(center, radius, 0, TAU, 48, Color(1, 1, 1, 0.5 if enabled else 0.2), 2.0)
	var font := get_theme_default_font()
	draw_string(font, center + Vector2(-radius, 5), text, HORIZONTAL_ALIGNMENT_CENTER, radius * 2, 14)
