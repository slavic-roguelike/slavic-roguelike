## Добыча на земле: временный цветной квадратик. Герой подбирает, проходя рядом.
class_name Loot
extends Node2D

signal collected

const COLORS: Array[Color] = [
	Color("e8c14a"), Color("5fc8e0"), Color("d46ad9"), Color("e8744a"),
]

var target: Player

var _color := Color.WHITE
var _age := 0.0


func _ready() -> void:
	_color = COLORS.pick_random()


func _physics_process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age < Balance.LOOT_PICKUP_DELAY or target == null or target.is_dead():
		return
	if position.distance_to(target.position) <= Balance.LOOT_PICKUP_RADIUS:
		set_physics_process(false)
		collected.emit()
		queue_free()


func _draw() -> void:
	var size := Balance.LOOT_SIZE
	var lift := 4.0 + sin(_age * 4.0) * 2.0  # покачивается, чтобы было заметно
	var square := Rect2(-size * 0.5, -size - lift, size, size)
	draw_rect(Rect2(-size * 0.5, -2, size, 4), Color(0, 0, 0, 0.3))
	draw_rect(square, _color)
	draw_rect(square, Color("17110c"), false, 2.0)
