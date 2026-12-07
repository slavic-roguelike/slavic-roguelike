## Контракт между логикой персонажа и его картинкой.
## Логика знает только эти методы, поэтому фигуру можно заменить на спрайт:
## сделайте скрипт, который наследует ActorVisual и переопределяет _refresh()
## (например, включает нужную анимацию AnimatedSprite2D), и подмените узел Visual.
## Начало координат узла — точка на земле под персонажем.
class_name ActorVisual
extends Node2D

const FLASH_TIME := 0.12

var facing := Vector2.DOWN
## idle, move, attack, dash, windup, leap, recover, hurt, dead
var state := &"idle"
## Высота над землёй (прыжок).
var height := 0.0

var _flash := 0.0


func update_visual(new_state: StringName, new_facing: Vector2, new_height := 0.0) -> void:
	state = new_state
	facing = new_facing
	height = new_height
	_refresh()


func flash() -> void:
	_flash = FLASH_TIME


## Номер направления: 0 вправо, 1 вправо-вниз, 2 вниз, 3 влево-вниз,
## 4 влево, 5 влево-вверх, 6 вверх, 7 вправо-вверх.
## По библии 3, 4 и 5 — зеркало 1, 0 и 7.
func direction_index() -> int:
	return wrapi(roundi(facing.angle() / (PI / 4.0)), 0, 8)


func _process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	self_modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE


func _refresh() -> void:
	queue_redraw()


func _draw_shadow(radius: float) -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
