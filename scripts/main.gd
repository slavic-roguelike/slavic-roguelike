extends Node

@onready var _arena: Arena = $Arena
@onready var _camera: Camera2D = $Camera
@onready var _hud: CanvasLayer = $HUD


func _enter_tree() -> void:
	InputSetup.ensure_actions()


func _ready() -> void:
	_camera.target = _arena.player
	_camera.limits = _arena.bounds()
	_camera.snap_to_target()
	_hud.setup(_arena.player, _arena.enemies_alive)
	_hud.restart_pressed.connect(_restart)
	_arena.player.died.connect(_hud.show_death)
	_arena.player.hit_landed.connect(
		_camera.shake.bind(Balance.SHAKE_HIT, Balance.SHAKE_HIT_TIME))
	_arena.player.hurt.connect(
		_camera.shake.bind(Balance.SHAKE_HURT, Balance.SHAKE_HURT_TIME))
	_arena.enemies_changed.connect(_hud.set_enemies)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		_restart()


func _restart() -> void:
	get_tree().reload_current_scene.call_deferred()
