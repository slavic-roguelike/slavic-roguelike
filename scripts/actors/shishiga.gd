## Шишига: подходит (обходя укрытия), приседает, прыгает, отдыхает.
class_name Shishiga
extends CharacterBody2D

signal died

enum State { APPROACH, WINDUP, LEAP, RECOVER, HURT, DEAD }

const WORLD_MASK := 1

var health := Balance.SHISHIGA_HEALTH
var state := State.RECOVER
var target: Player
var arena: Arena

var _state_time := 0.0
var _duration := Balance.SHISHIGA_SPAWN_DELAY
var _leap_direction := Vector2.DOWN
var _leap_hit := false
var _facing := Vector2.DOWN
var _knockback := Vector2.ZERO
var _path := PackedVector2Array()
var _repath := 0.0

@onready var _visual: ActorVisual = $Visual


func _ready() -> void:
	($Shape.shape as CircleShape2D).radius = Balance.SHISHIGA_RADIUS


func take_damage(amount: int, from_position: Vector2) -> void:
	if state == State.DEAD:
		return
	health -= amount
	_knockback = from_position.direction_to(global_position) * Balance.SHISHIGA_KNOCKBACK
	_visual.flash()
	if health <= 0:
		_die()
	else:
		_set_state(State.HURT, Balance.SHISHIGA_HURT_STUN)


func _physics_process(delta: float) -> void:
	if state == State.DEAD or target == null:
		return
	_state_time += delta
	_knockback = _knockback.move_toward(Vector2.ZERO, 1500.0 * delta)
	velocity = Vector2.ZERO
	var height := 0.0

	match state:
		State.APPROACH:
			_approach(delta)
		State.WINDUP:
			if _state_time >= _duration:
				_leap_hit = false
				_set_state(State.LEAP, Balance.SHISHIGA_LEAP_TIME)
		State.LEAP:
			velocity = _leap_direction * Balance.SHISHIGA_LEAP_SPEED
			height = sin(PI * clampf(_state_time / _duration, 0.0, 1.0)) * Balance.SHISHIGA_LEAP_HEIGHT
			_try_bite()
			if _state_time >= _duration:
				_set_state(State.RECOVER, Balance.SHISHIGA_RECOVERY)
		State.RECOVER, State.HURT:
			if _state_time >= _duration:
				_set_state(State.APPROACH, 0.0)

	velocity += _knockback
	move_and_slide()
	_visual.update_visual(_view_state(), _facing, height)


func _approach(delta: float) -> void:
	if target.is_dead():
		return
	var to_target := target.global_position - global_position
	var sees_target := _has_clear_way(to_target)

	if sees_target and to_target.length() <= Balance.SHISHIGA_LEAP_RANGE:
		_leap_direction = to_target.normalized()
		_facing = _leap_direction
		_set_state(State.WINDUP, Balance.SHISHIGA_LEAP_WINDUP)
		return

	var goal := target.global_position
	_repath -= delta
	if not sees_target:
		if _repath <= 0.0 or _path.is_empty():
			_path = arena.find_path(global_position, target.global_position)
			_repath = 0.35
		while not _path.is_empty() and global_position.distance_to(_path[0]) < 12.0:
			_path.remove_at(0)
		if not _path.is_empty():
			goal = _path[0]

	_facing = global_position.direction_to(goal)
	velocity = _facing * Balance.SHISHIGA_SPEED


## Свободен ли прямой путь для тела целиком (мешают только препятствия).
func _has_clear_way(motion: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = $Shape.shape
	query.transform = $Shape.global_transform
	query.motion = motion
	query.collision_mask = WORLD_MASK
	return get_world_2d().direct_space_state.cast_motion(query)[0] >= 1.0


func _try_bite() -> void:
	if _leap_hit:
		return
	var reach := Balance.SHISHIGA_RADIUS + Balance.HERO_RADIUS
	if global_position.distance_to(target.global_position) <= reach:
		_leap_hit = target.take_damage(Balance.SHISHIGA_DAMAGE, global_position)


func _set_state(new_state: State, duration: float) -> void:
	state = new_state
	_state_time = 0.0
	_duration = duration


func _view_state() -> StringName:
	match state:
		State.APPROACH:
			return &"move"
		State.WINDUP:
			return &"windup"
		State.LEAP:
			return &"leap"
		State.HURT:
			return &"hurt"
	return &"recover"


func _die() -> void:
	state = State.DEAD
	set_deferred(&"collision_layer", 0)
	set_deferred(&"collision_mask", 0)
	died.emit()
	_visual.update_visual(&"dead", _facing)
	var tween := create_tween().set_parallel()
	tween.tween_property(_visual, "scale", Vector2(1.5, 0.2), 0.25)
	tween.tween_property(_visual, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)
