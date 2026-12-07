## Временная дуга удара: серп, пробегающий по области хитбокса.
extends Node2D

const SEGMENTS := 16
const HALF_ANGLE := 0.56     # дуга по ширине совпадает с хитбоксом
const THICKNESS := 22.0

var _progress := 0.0


## 0 — начало взмаха, 1 — конец.
func set_progress(value: float) -> void:
	_progress = clampf(value, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	# Центр дуги — герой, он позади хитбокса на ATTACK_REACH.
	var center := Vector2(-Balance.ATTACK_REACH, 0)
	var radius := Balance.ATTACK_REACH + Balance.ATTACK_HITBOX.x * 0.5
	# Кончик быстро проходит всю дугу, хвост догоняет.
	var lead := lerpf(-HALF_ANGLE, HALF_ANGLE, minf(0.4 + _progress, 1.0))
	var tail := lerpf(-HALF_ANGLE, HALF_ANGLE, maxf(_progress - 0.5, 0.0))
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in SEGMENTS + 1:
		var part := float(i) / SEGMENTS
		var direction := Vector2.from_angle(lerpf(tail, lead, part))
		outer.append(center + direction * radius)
		# Серп: тонкий у хвоста, широкий у кончика.
		inner.append(center + direction * (radius - lerpf(2.0, THICKNESS, part)))
	inner.reverse()
	draw_colored_polygon(outer + inner, Color(1, 0.95, 0.7, 0.55))
	draw_polyline(outer, Color(1, 1, 0.9, 0.95), 3.0)
