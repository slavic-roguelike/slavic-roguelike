## Временная Шишига: зелёный круг с глазами.
extends ActorVisual


func _draw() -> void:
	var r := Balance.SHISHIGA_RADIUS
	_draw_shadow(r)

	var squash := Vector2.ONE
	if state == &"windup":
		squash = Vector2(1.25, 0.7)
	elif state == &"leap":
		squash = Vector2(0.9, 1.15)

	draw_set_transform(Vector2(0, -r * squash.y - height), 0.0, squash)
	draw_circle(Vector2.ZERO, r + 2.0, Color("14210f"))
	draw_circle(Vector2.ZERO, r, Color("4f8a3c"))
	# Красные глаза в приседе — сигнал, что сейчас прыгнет.
	var eye := Color("ff5236") if state == &"windup" else Color("e9ff6a")
	var look := facing.normalized() * r * 0.45
	var side := facing.normalized().orthogonal() * r * 0.3
	if facing.y > -0.5:
		draw_circle(look + side, 3.0, eye)
		draw_circle(look - side, 3.0, eye)
	draw_set_transform(Vector2.ZERO)
