## Прямоугольное препятствие в проекции 3/4.
## Начало координат — середина НИЖНЕЙ кромки основания (для y-сортировки).
## Размер и высоту можно менять в инспекторе. Для спрайта: уберите рисование
## из _draw() и добавьте дочерний Sprite2D.
@tool
class_name Obstacle
extends StaticBody2D

## Основание на земле: именно с ним сталкиваются персонажи.
@export var footprint := Vector2(96, 56):
	set(value):
		footprint = value
		_rebuild()
@export var height := 32.0:
	set(value):
		height = value
		queue_redraw()
@export var color := Color("5b4a36"):
	set(value):
		color = value
		queue_redraw()

var _shape: CollisionShape2D


func _ready() -> void:
	_rebuild()


## Основание в координатах родителя.
func footprint_rect() -> Rect2:
	return Rect2(position - Vector2(footprint.x * 0.5, footprint.y), footprint)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = CollisionShape2D.new()
		_shape.shape = RectangleShape2D.new()
		add_child(_shape)
	(_shape.shape as RectangleShape2D).size = footprint
	_shape.position = Vector2(0, -footprint.y * 0.5)
	queue_redraw()


func _draw() -> void:
	var left := -footprint.x * 0.5
	var top := Rect2(left, -footprint.y - height, footprint.x, footprint.y)
	var front := Rect2(left, -height, footprint.x, height)
	draw_rect(front, color.darkened(0.4))
	draw_rect(top, color)
	draw_rect(Rect2(top.position, Vector2(top.size.x, 3)), color.lightened(0.25))
	draw_rect(top.merge(front), Color("17110c"), false, 2.0)
