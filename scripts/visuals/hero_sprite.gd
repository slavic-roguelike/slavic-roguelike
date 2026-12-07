## Герой из спрайтов: 5 нарисованных направлений, 3 левых — зеркалом.
## Спрайты смотрят вправо, ноги — у нижнего края картинки.
extends ActorVisual

const DOWN := preload("res://art/hero/hero_0_k_kamere.png")
const DOWN_SIDE := preload("res://art/hero/hero_45_diag_k_kamere.png")
const SIDE := preload("res://art/hero/hero_90_vbok.png")
const UP_SIDE := preload("res://art/hero/hero_135_diag_ot_kamery.png")
const UP := preload("res://art/hero/hero_180_ot_kamery.png")

## По номеру из direction_index(): [спрайт, зеркально ли].
const FRAMES := [
	[SIDE, false],       # вправо
	[DOWN_SIDE, false],  # вправо-вниз
	[DOWN, false],       # вниз
	[DOWN_SIDE, true],   # влево-вниз
	[SIDE, true],        # влево
	[UP_SIDE, true],     # влево-вверх
	[UP, false],         # вверх
	[UP_SIDE, false],    # вправо-вверх
]
## Насколько низ картинки ниже точки на земле, чтобы ступни стояли на тени.
const FEET_OFFSET := 4.0


func _draw() -> void:
	_draw_shadow(20.0)
	var direction := direction_index()
	if state == &"dead":
		# Пока нет своего кадра смерти: лежащий потемневший герой.
		var texture: Texture2D = FRAMES[direction][0]
		var size := texture.get_size() * Balance.HERO_SPRITE_SCALE
		draw_set_transform(Vector2(-size.y * 0.5, -size.x * 0.5), PI * 0.5)
		draw_texture_rect(texture, Rect2(Vector2(-size.x * 0.5, -size.y), size), false,
			Color(0.5, 0.45, 0.4))
		draw_set_transform(Vector2.ZERO)
		return
	var tint := Color(1.15, 1.35, 1.75) if state == &"dash" else Color.WHITE
	draw_figure(self, Vector2.ZERO, direction, tint)


## Рисует героя на любом холсте (им же пользуется след рывка).
func draw_figure(canvas: CanvasItem, at: Vector2, direction: int, tint: Color) -> void:
	var texture: Texture2D = FRAMES[direction][0]
	var mirror := -1.0 if FRAMES[direction][1] else 1.0
	var scale_by := Balance.HERO_SPRITE_SCALE
	canvas.draw_set_transform(at + Vector2(0, FEET_OFFSET), 0.0, Vector2(mirror * scale_by, scale_by))
	canvas.draw_texture(texture, Vector2(-texture.get_width() * 0.5, -texture.get_height()), tint)
	canvas.draw_set_transform(Vector2.ZERO)
