## Камера следует за целью с задержкой и не выходит за пределы карты.
extends Camera2D

var target: Node2D
var limits := Rect2()

var _shake_strength := 0.0
var _shake_time := 0.0
var _shake_left := 0.0


## Тряска, затухающая за duration секунд. Слабая не перебивает сильную.
func shake(strength: float, duration: float) -> void:
	if _shake_left > 0.0 and strength < _shake_strength * _shake_left / _shake_time:
		return
	_shake_strength = strength
	_shake_time = duration
	_shake_left = duration


func snap_to_target() -> void:
	global_position = _clamped(target.global_position)
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	# Тряска идёт через offset и не сбивает слежение и границы.
	_shake_left = maxf(_shake_left - delta, 0.0)
	var amplitude := _shake_strength * _shake_left / _shake_time if _shake_left > 0.0 else 0.0
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * amplitude
	if target == null:
		return
	var weight := 1.0 - exp(-Balance.CAMERA_FOLLOW_SPEED * delta)
	# Ограничиваем и цель, и результат: у края камера не «залипает».
	global_position = _clamped(global_position.lerp(_clamped(target.global_position), weight))


func _clamped(point: Vector2) -> Vector2:
	var half := get_viewport_rect().size / zoom * 0.5
	var low := limits.position + half
	var high := limits.end - half
	var center := limits.get_center()
	return Vector2(
		clampf(point.x, low.x, high.x) if low.x <= high.x else center.x,
		clampf(point.y, low.y, high.y) if low.y <= high.y else center.y)
