## След рывка: гаснущие силуэты там, где только что был герой.
extends Node2D

const RADIUS := 14.0
const BODY_HEIGHT := 56.0

var emitting := false

var _ghosts: Array[Dictionary] = []  # {at: точка на карте, life: сколько осталось}
var _until_next := 0.0


func _physics_process(delta: float) -> void:
	var had_ghosts := not _ghosts.is_empty()
	for ghost in _ghosts:
		ghost.life -= delta
	_ghosts = _ghosts.filter(func(ghost: Dictionary) -> bool: return ghost.life > 0.0)

	_until_next -= delta
	if not emitting:
		_until_next = 0.0
	elif _until_next <= 0.0:
		_until_next = Balance.DASH_TRAIL_STEP
		_ghosts.append({"at": global_position, "life": Balance.DASH_TRAIL_LIFE})

	if had_ghosts or not _ghosts.is_empty():
		queue_redraw()


func _draw() -> void:
	for ghost in _ghosts:
		var alpha: float = 0.5 * ghost.life / Balance.DASH_TRAIL_LIFE
		draw_set_transform(to_local(ghost.at))
		draw_colored_polygon(_capsule(), Color(0.75, 0.89, 1.0, alpha))
	draw_set_transform(Vector2.ZERO)


## Контур фигуры героя; начало координат — точка на земле.
func _capsule() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 9:
		points.append(Vector2(0, -BODY_HEIGHT + RADIUS) + Vector2.from_angle(PI + PI * i / 8.0) * RADIUS)
	for i in 9:
		points.append(Vector2(0, -RADIUS) + Vector2.from_angle(PI * i / 8.0) * RADIUS)
	return points
