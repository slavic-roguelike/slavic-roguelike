## Здоровье, заряды рывка, счётчики арены и добычи, итоги вылазки.
extends CanvasLayer

signal restart_pressed

const TOUCH_CONTROLS := preload("res://scripts/ui/touch_controls.gd")

var _player: Player
var _health_bar: ProgressBar
var _health_label: Label
var _enemies_label: Label
var _loot_label: Label
var _banner: Label
var _banner_tween: Tween
var _end_shade: ColorRect
var _end_panel: Control
var _end_title: Label
var _end_details: Label
var _arena_text := ""
var _pips: Array[ProgressBar] = []


func setup(player: Player) -> void:
	_player = player
	_build()
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health, Balance.HERO_HEALTH)
	set_backpack(0)


func set_arena(number: int, total: int) -> void:
	_arena_text = "Арена %d из %d" % [number, total]


func set_enemies(alive: int) -> void:
	_enemies_label.text = "%s · Шишиг: %d" % [_arena_text, alive]


func set_backpack(count: int) -> void:
	_loot_label.text = "Добыча в рюкзаке: %d" % count


## Короткая надпись, которая сама гаснет и не мешает играть.
func show_banner(text: String) -> void:
	_banner.text = text
	_banner.modulate.a = 1.0
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(2.0)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.5)


func show_death(lost: int) -> void:
	_show_end("Вы погибли", "Добыча из рюкзака пропала: %d" % lost)


func show_victory(carried: int, stored: int) -> void:
	_show_end("Вылазка закончена", "Вынесено: %d · Всего сохранено: %d" % [carried, stored])


func _process(_delta: float) -> void:
	if _player == null:
		return
	# Полоски: готовые заряды полные, остальные заполняются по мере восстановления.
	var cooldowns := _player.dash_cooldowns.duplicate()
	cooldowns.sort()
	for i in _pips.size():
		_pips[i].value = 1.0 - cooldowns[i] / Balance.DASH_RECHARGE


func _on_health_changed(health: int, max_health: int) -> void:
	_health_bar.max_value = max_health
	_health_bar.value = health
	_health_label.text = "%d / %d" % [health, max_health]


func _show_end(title: String, details: String) -> void:
	_banner.visible = false
	_end_title.text = title
	_end_details.text = details
	_end_shade.visible = true
	_end_panel.visible = true


func _build() -> void:
	var touch: Control = TOUCH_CONTROLS.new()
	touch.player = _player
	add_child(touch)

	_health_bar = _bar(Vector2(16, 16), Vector2(220, 22), Color("a5382c"))
	_health_label = _label(Vector2(16, 17), Vector2(220, 20), 14)
	_health_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in Balance.DASH_CHARGES:
		var pip := _bar(Vector2(16 + i * 52, 44), Vector2(46, 10), Color("7fc4ee"))
		pip.max_value = 1.0
		pip.step = 0.0
		_pips.append(pip)
	_enemies_label = _label(Vector2(16, 60), Vector2(220, 24), 16)
	_loot_label = _label(Vector2(16, 82), Vector2(220, 24), 16)

	_banner = _label(Vector2.ZERO, Vector2.ZERO, 24)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_banner.offset_left = 0
	_banner.offset_right = 0
	_banner.offset_top = 112
	_banner.offset_bottom = 148
	_banner.modulate.a = 0.0

	var hint := _label(Vector2.ZERO, Vector2.ZERO, 13)
	hint.text = "WASD — ход · J — удар · Пробел — рывок · R — заново · T — стик"
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 10)
	hint.visible = not DisplayServer.is_touchscreen_available()

	var restart := _button("Заново")
	add_child(restart)
	restart.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	restart.offset_left = -112
	restart.offset_right = -16
	restart.offset_top = 16
	restart.offset_bottom = 56

	_end_shade = ColorRect.new()
	_end_shade.color = Color(0, 0, 0, 0.6)
	_end_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_end_shade.visible = false
	add_child(_end_shade)
	_end_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_end_panel = CenterContainer.new()
	_end_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_end_panel.visible = false
	add_child(_end_panel)
	_end_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	_end_panel.add_child(column)
	_end_title = Label.new()
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_title.add_theme_font_size_override(&"font_size", 40)
	_end_title.add_theme_constant_override(&"outline_size", 8)
	_end_title.add_theme_color_override(&"font_outline_color", Color.BLACK)
	column.add_child(_end_title)
	_end_details = Label.new()
	_end_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_details.add_theme_font_size_override(&"font_size", 20)
	column.add_child(_end_details)
	var again := _button("Новая вылазка")
	again.custom_minimum_size = Vector2(260, 56)
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(again)


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE  # чтобы Пробел не нажимал кнопку
	button.custom_minimum_size = Vector2(96, 40)
	button.pressed.connect(restart_pressed.emit)
	return button


func _bar(at: Vector2, bar_size: Vector2, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.6)
	bar.add_theme_stylebox_override(&"fill", fill)
	bar.add_theme_stylebox_override(&"background", back)
	bar.position = at
	bar.size = bar_size
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	return bar


func _label(at: Vector2, label_size: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_constant_override(&"outline_size", 4)
	label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	label.position = at
	label.size = label_size
	add_child(label)
	return label
