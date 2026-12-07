## Шишига из спрайтов: 5 нарисованных направлений, 3 левых — зеркалом.
## Спрайты смотрят вправо, ноги — у нижнего края картинки.
extends ActorVisual

const DOWN := preload("res://art/shishiga/shishiga_0_k_kamere.png")
const DOWN_SIDE := preload("res://art/shishiga/shishiga_45_diag_k_kamere.png")
const SIDE := preload("res://art/shishiga/shishiga_90_vbok.png")
const UP_SIDE := preload("res://art/shishiga/shishiga_135_diag_ot_kamery.png")
const UP := preload("res://art/shishiga/shishiga_180_ot_kamery.png")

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
## Насколько низ картинки ниже точки на земле, чтобы лапы стояли на тени.
const FEET_OFFSET := 4.0


func _draw() -> void:
	_draw_shadow(Balance.SHISHIGA_RADIUS)

	var squash := Vector2.ONE
	var tint := Color.WHITE
	if state == &"windup":
		squash = Vector2(1.25, 0.7)
		tint = Color(1.5, 0.8, 0.7)  # краснеет — сигнал, что сейчас прыгнет
	elif state == &"leap":
		squash = Vector2(0.9, 1.15)

	var direction := direction_index()
	var texture: Texture2D = FRAMES[direction][0]
	var mirror := -1.0 if FRAMES[direction][1] else 1.0
	var scale_by := squash * Balance.SHISHIGA_SPRITE_SCALE
	draw_set_transform(Vector2(0, FEET_OFFSET - height), 0.0, Vector2(mirror * scale_by.x, scale_by.y))
	draw_texture(texture, Vector2(-texture.get_width() * 0.5, -texture.get_height()), tint)
	draw_set_transform(Vector2.ZERO)
