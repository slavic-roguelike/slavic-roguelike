## След рывка: гаснущие силуэты там, где только что был герой.
extends Node2D

var emitting := false

var _ghosts: Array[Dictionary] = []  # {at: точка на карте, direction, life: сколько осталось}
var _until_next := 0.0

@onready var _visual: ActorVisual = $"../Visual"


func clear() -> void:
	emitting = false
	_ghosts.clear()
	queue_redraw()


func _physics_process(delta: float) -> void:
	var had_ghosts := not _ghosts.is_empty()
	for ghost in _ghosts:
		ghost.life -= delta
	_ghosts = _ghosts.filter(func(ghost: Dictionary) -> bool: return ghost.life > 0.0)

	_until_next -= delta
	if not emitting:
		_until_next = 0.0
	elif _until_next <= 0.0:
		_until_next = Balance.DASH_TRAIL_STEP
		_ghosts.append({
			"at": global_position,
			"direction": _visual.direction_index(),
			"life": Balance.DASH_TRAIL_LIFE,
		})

	if had_ghosts or not _ghosts.is_empty():
		queue_redraw()


func _draw() -> void:
	for ghost in _ghosts:
		var alpha: float = 0.6 * ghost.life / Balance.DASH_TRAIL_LIFE
		_visual.draw_figure(self, to_local(ghost.at), ghost.direction, Color(1.1, 1.5, 2.2, alpha))
