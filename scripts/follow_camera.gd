## Камера следует за целью с задержкой и не выходит за пределы карты.
extends Camera2D

var target: Node2D
var limits := Rect2()


func snap_to_target() -> void:
	global_position = _clamped(target.global_position)
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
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
