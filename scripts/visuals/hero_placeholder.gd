## Временный герой: капсула и стрелка направления.
extends ActorVisual

const WIDTH := 28.0
const BODY_HEIGHT := 56.0


func _draw() -> void:
	_draw_shadow(18.0)
	var color := Color("c9a66b")
	if state == &"dash":
		color = Color("bfe3ff")

	if state == &"dead":
		_capsule(Vector2(0, -WIDTH * 0.5), Vector2.RIGHT, Color("5a5048"))
		return

	# Стрелка лежит на земле: за телом при взгляде вверх, перед ним — вниз.
	if facing.y < 0.0:
		_arrow()
	_capsule(Vector2(0, -BODY_HEIGHT * 0.5), Vector2.DOWN, color)
	if facing.y >= 0.0:
		_arrow()


func _capsule(center: Vector2, axis: Vector2, color: Color) -> void:
	var half := axis * (BODY_HEIGHT - WIDTH) * 0.5
	var radius := WIDTH * 0.5
	for layer: Array in [[radius + 2.0, Color("241a12")], [radius, color]]:
		var r: float = layer[0]
		var c: Color = layer[1]
		draw_circle(center - half, r, c)
		draw_circle(center + half, r, c)
		draw_line(center - half, center + half, c, r * 2.0)


func _arrow() -> void:
	var dir := facing.normalized()
	var base := Vector2(0, -6) + dir * 22.0
	var side := dir.orthogonal() * 8.0
	draw_colored_polygon(PackedVector2Array([
		base + dir * 14.0, base + side, base - side]), Color("ffe27a"))
