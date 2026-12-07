## Ведёт вылазку: арены по порядку, рюкзак, выход с добычей или смерть.
extends Node

var _arena_number := 0
## Добыча в рюкзаке. Сохраняется только у камня возвращения.
var _backpack := 0

@onready var _arena: Arena = $Arena
@onready var _camera: Camera2D = $Camera
@onready var _hud: CanvasLayer = $HUD


func _enter_tree() -> void:
	InputSetup.ensure_actions()


func _ready() -> void:
	_camera.target = _arena.player
	_camera.limits = _arena.bounds()
	_hud.setup(_arena.player)
	_hud.restart_pressed.connect(_restart)
	_arena.player.died.connect(_on_player_died)
	_arena.player.hit_landed.connect(
		_camera.shake.bind(Balance.SHAKE_HIT, Balance.SHAKE_HIT_TIME))
	_arena.player.hurt.connect(
		_camera.shake.bind(Balance.SHAKE_HURT, Balance.SHAKE_HURT_TIME))
	_arena.enemies_changed.connect(_hud.set_enemies)
	_arena.loot_collected.connect(_on_loot_collected)
	_arena.cleared.connect(_on_arena_cleared)
	_arena.exit_reached.connect(_next_arena)
	_arena.return_reached.connect(_on_return_reached)
	_next_arena()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		_restart()


func _next_arena() -> void:
	_arena_number += 1
	var total := Balance.RUN_ARENA_ENEMIES.size()
	_hud.set_arena(_arena_number, total)
	_arena.start(Balance.RUN_ARENA_ENEMIES[_arena_number - 1])
	_camera.snap_to_target()
	_hud.show_banner("Арена %d из %d" % [_arena_number, total])


func _on_loot_collected() -> void:
	_backpack += 1
	_hud.set_backpack(_backpack)


func _on_arena_cleared() -> void:
	if _arena_number < Balance.RUN_ARENA_ENEMIES.size():
		_arena.open_exit()
		_hud.show_banner("Проход открыт — идите на север")
	else:
		_arena.show_return_stone()
		_hud.show_banner("Появился камень возвращения")


func _on_return_reached() -> void:
	_arena.player.freeze()
	_hud.show_victory(_backpack, SaveData.add_loot(_backpack))


func _on_player_died() -> void:
	var lost := _backpack
	_backpack = 0
	_hud.set_backpack(_backpack)
	_hud.show_death(lost)


## Новая вылазка с первой арены; несохранённая добыча пропадает.
func _restart() -> void:
	get_tree().reload_current_scene.call_deferred()
