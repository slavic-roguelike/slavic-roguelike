## Арена: земля, непроходимая лесная кромка, поиск пути, расстановка Шишиг,
## добыча, проход на следующую арену и камень возвращения.
## Укрытия и точки появления расставляются в arena.tscn.
class_name Arena
extends Node2D

signal enemies_changed(alive: int)
## Погибла последняя Шишига, а герой жив.
signal cleared
signal loot_collected
## Герой ушёл по открытому проходу.
signal exit_reached
## Герой дошёл до камня возвращения.
signal return_reached

const SHISHIGA_SCENE := preload("res://scenes/shishiga.tscn")
const CELL := 24.0
## Слой преград, которые останавливают только героя.
const HERO_ONLY_LAYER := 8
## Сколько колонок верхней кромки убирается под проход (нечётное — по центру).
const EXIT_COLUMNS := 3
const RETURN_STONE_POSITION := Vector2(960, 620)

var enemies_alive := 0

var _grid := AStarGrid2D.new()
var _hero_start := Vector2.ZERO
var _exit_walls: Array[Obstacle] = []
var _exit_rect := Rect2()
var _exit_open := false

@onready var player: Player = $World/Player
@onready var _world: Node2D = $World
@onready var _covers: Node2D = $World/Covers
@onready var _spawns: Node2D = $SpawnPoints


func _ready() -> void:
	_build_border()
	_build_side_stoppers()
	_build_grid()
	_hero_start = player.position


## Готовит арену заново: закрывает проход, убирает добычу и выпускает Шишиг.
func start(enemy_count: int) -> void:
	_set_exit_open(false)
	for node in _world.get_children():
		if node is Loot or node is ReturnStone:
			# Убираем сразу, чтобы старая добыча не подобралась в этом же кадре.
			_world.remove_child(node)
			node.queue_free()
	player.teleport(_hero_start)
	_spawn_enemies(enemy_count)


func open_exit() -> void:
	_set_exit_open(true)


func show_return_stone() -> void:
	var stone := ReturnStone.new()
	stone.position = RETURN_STONE_POSITION
	stone.target = player
	stone.reached.connect(return_reached.emit)
	_world.add_child(stone)


func bounds() -> Rect2:
	return Rect2(Vector2.ZERO, Balance.ARENA_SIZE)


func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var path := _grid.get_point_path(_free_cell(from), _free_cell(to), true)
	if path.size() > 1:
		path.remove_at(0)
	return path


func _physics_process(_delta: float) -> void:
	if _exit_open and not player.is_dead() and _exit_rect.has_point(player.position):
		_exit_open = false
		exit_reached.emit()


func _set_exit_open(open: bool) -> void:
	_exit_open = open
	for wall in _exit_walls:
		wall.visible = not open
		wall.collision_layer = 0 if open else 1
	queue_redraw()


func _draw() -> void:
	# Запас за краем карты: тряска камеры не должна открывать пустоту.
	draw_rect(bounds().grow(Balance.SHAKE_HURT * 2.0), Color("172819"))
	draw_rect(bounds(), Color("2f3a28"))
	# Пятна травы, чтобы было видно движение камеры.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 700:
		var point := Vector2(rng.randf() * Balance.ARENA_SIZE.x, rng.randf() * Balance.ARENA_SIZE.y)
		var shade := Color("3b4a30") if i % 3 else Color("27301f")
		draw_rect(Rect2(point, Vector2(rng.randi_range(4, 12), 4)), shade)
	if _exit_open:
		_draw_exit_path()


## Светлая тропа и стрелки в открытом проходе.
func _draw_exit_path() -> void:
	draw_rect(Rect2(_exit_rect.position.x, 0, _exit_rect.size.x, Balance.BORDER_TOP + 24.0),
		Color("6b5a3a"))
	var x := _exit_rect.get_center().x
	for y: float in [70.0, 110.0, 150.0]:
		draw_polyline(PackedVector2Array([Vector2(x - 22, y + 14), Vector2(x, y), Vector2(x + 22, y + 14)]),
			Color("ffe08a"), 5.0)


func _build_border() -> void:
	var size := Balance.ARENA_SIZE
	var t := Balance.BORDER_THICKNESS
	var top := Balance.BORDER_TOP
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var columns := ceili(size.x / t)
	var column_width := size.x / columns
	var exit_first := (columns - EXIT_COLUMNS) / 2
	_exit_rect = Rect2(exit_first * column_width, 0, EXIT_COLUMNS * column_width, Balance.EXIT_TRIGGER_Y)
	for i in columns:
		var x := (i + 0.5) * column_width
		var upper := _add_wall(Vector2(x, top), Vector2(column_width, top), rng.randf_range(36, 60))
		if i >= exit_first and i < exit_first + EXIT_COLUMNS:
			_exit_walls.append(upper)
		# Нижняя стена низкая, чтобы не закрывать героя.
		_add_wall(Vector2(x, size.y), Vector2(column_width, t), rng.randf_range(8, 18))
	var rows := ceili((size.y - top - t) / t)
	var row_height := (size.y - top - t) / rows
	for i in rows:
		var y := top + (i + 1) * row_height
		_add_wall(Vector2(t * 0.5, y), Vector2(t, row_height), rng.randf_range(24, 44))
		_add_wall(Vector2(size.x - t * 0.5, y), Vector2(t, row_height), rng.randf_range(24, 44))


## Спрайт героя шире его тела. Невидимые полосы у боковых стен не дают
## кромке срезать картинку; Шишигам они не мешают.
func _build_side_stoppers() -> void:
	var size := Balance.ARENA_SIZE
	var width := Balance.HERO_SIDE_MARGIN
	for x: float in [Balance.BORDER_THICKNESS + width * 0.5,
			size.x - Balance.BORDER_THICKNESS - width * 0.5]:
		var body := StaticBody2D.new()
		body.position = Vector2(x, size.y * 0.5)
		body.collision_layer = HERO_ONLY_LAYER
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		(shape.shape as RectangleShape2D).size = Vector2(width, size.y)
		body.add_child(shape)
		add_child(body)


func _add_wall(at: Vector2, footprint: Vector2, height: float) -> Obstacle:
	var wall := Obstacle.new()
	wall.position = at
	wall.footprint = footprint
	wall.height = height
	wall.color = Color("26412a")
	_world.add_child(wall)
	return wall


func _build_grid() -> void:
	_grid.region = Rect2i(Vector2i.ZERO, Vector2i((Balance.ARENA_SIZE / CELL).ceil()))
	_grid.cell_size = Vector2(CELL, CELL)
	_grid.offset = Vector2(CELL, CELL) * 0.5
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	var margin := Balance.SHISHIGA_RADIUS + 2.0
	var blocked: Array[Rect2] = []
	for cover: Obstacle in _covers.get_children():
		blocked.append(cover.footprint_rect().grow(margin))
	var side := Balance.BORDER_THICKNESS
	var inner := bounds().grow_individual(-side, -Balance.BORDER_TOP, -side, -side).grow(-margin)
	for x in _grid.region.size.x:
		for y in _grid.region.size.y:
			var center := Vector2(x + 0.5, y + 0.5) * CELL
			var solid := not inner.has_point(center)
			for rect in blocked:
				solid = solid or rect.has_point(center)
			_grid.set_point_solid(Vector2i(x, y), solid)


## Ближайшая проходимая клетка к точке.
func _free_cell(point: Vector2) -> Vector2i:
	var cell := Vector2i((point / CELL).floor()).clamp(Vector2i.ZERO, _grid.region.size - Vector2i.ONE)
	for radius in 5:
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				var candidate := cell + Vector2i(dx, dy)
				if _grid.is_in_boundsv(candidate) and not _grid.is_point_solid(candidate):
					return candidate
	return cell


## Врагов не может быть больше, чем точек SpawnPoints в arena.tscn.
func _spawn_enemies(count: int) -> void:
	var points := _spawns.get_children()
	enemies_alive = mini(count, points.size())
	for i in enemies_alive:
		var enemy: Shishiga = SHISHIGA_SCENE.instantiate()
		enemy.position = points[i].position
		enemy.target = player
		enemy.arena = self
		enemy.died.connect(_on_enemy_died.bind(enemy))
		_world.add_child(enemy)
	enemies_changed.emit(enemies_alive)


func _on_enemy_died(enemy: Shishiga) -> void:
	_drop_loot(enemy.position)
	enemies_alive -= 1
	enemies_changed.emit(enemies_alive)
	if enemies_alive == 0 and not player.is_dead():
		cleared.emit()


func _drop_loot(at: Vector2) -> void:
	var loot := Loot.new()
	loot.position = at
	loot.target = player
	loot.collected.connect(loot_collected.emit)
	_world.add_child(loot)
