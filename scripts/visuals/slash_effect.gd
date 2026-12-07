## Временный след удара. Показывает ровно область хитбокса.
extends Node2D


func _draw() -> void:
	var size := Balance.ATTACK_HITBOX
	var rect := Rect2(-size * 0.5, size)
	draw_rect(rect, Color(1, 0.95, 0.7, 0.3))
	draw_line(Vector2(rect.end.x, rect.position.y), rect.end, Color(1, 1, 0.85, 0.9), 3.0)
