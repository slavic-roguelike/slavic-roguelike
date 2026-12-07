## Камень возвращения (временная картинка). Подошёл — вылазка закончена.
class_name ReturnStone
extends Node2D

signal reached

var target: Player

## Срабатывает только после того, как герой побывал в стороне: камень,
## появившийся прямо под ногами, не должен сам заканчивать вылазку.
var _armed := false
var _age := 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if target == null or target.is_dead():
		return
	if position.distance_to(target.position) > Balance.RETURN_STONE_RADIUS:
		_armed = true
	elif _armed:
		set_physics_process(false)
		reached.emit()


func _draw() -> void:
	var glow := 0.5 + 0.5 * sin(_age * 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, Balance.RETURN_STONE_RADIUS, Color(0.45, 0.85, 1.0, 0.12 + 0.12 * glow))
	draw_arc(Vector2.ZERO, Balance.RETURN_STONE_RADIUS, 0, TAU, 48, Color(0.6, 0.9, 1.0, 0.8), 2.0)
	draw_set_transform(Vector2.ZERO)

	var body := PackedVector2Array([
		Vector2(-22, 0), Vector2(-26, -44), Vector2(-10, -68),
		Vector2(14, -64), Vector2(26, -38), Vector2(22, 0),
	])
	draw_colored_polygon(body, Color("6d7270"))
	draw_polyline(body + PackedVector2Array([body[0]]), Color("17110c"), 2.0)
	var rune := Color(0.55, 0.9, 1.0, 0.6 + 0.4 * glow)
	draw_line(Vector2(0, -52), Vector2(0, -16), rune, 4.0)
	draw_line(Vector2(0, -40), Vector2(-11, -52), rune, 4.0)
	draw_line(Vector2(0, -40), Vector2(11, -52), rune, 4.0)
