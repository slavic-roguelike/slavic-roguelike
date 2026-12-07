class_name Player
extends CharacterBody2D

signal health_changed(health: int, max_health: int)
signal died
## Удар героя задел хотя бы одного врага.
signal hit_landed
## Герой получил урон.
signal hurt

enum State { NORMAL, ATTACK, DASH, DEAD }

var health := Balance.HERO_HEALTH
var facing := Vector2.DOWN
var state := State.NORMAL
## Для каждого заряда рывка — сколько секунд до восстановления (0 — готов).
var dash_cooldowns: Array[float] = []

var _state_time := 0.0
var _invulnerable := 0.0
var _attack_buffer := 0.0
var _dash_direction := Vector2.DOWN
var _knockback := Vector2.ZERO
var _already_hit: Array[Node] = []

@onready var _visual: ActorVisual = $Visual
@onready var _hitbox: Area2D = $AttackHitbox
@onready var _hitbox_shape: CollisionShape2D = $AttackHitbox/Shape
@onready var _slash: Node2D = $AttackHitbox/Slash
@onready var _trail: Node2D = $DashTrail


func _ready() -> void:
	dash_cooldowns.resize(Balance.DASH_CHARGES)
	dash_cooldowns.fill(0.0)
	($Shape.shape as CircleShape2D).radius = Balance.HERO_RADIUS
	(_hitbox_shape.shape as RectangleShape2D).size = Balance.ATTACK_HITBOX
	_slash.visible = false


func is_dead() -> bool:
	return state == State.DEAD


func is_invulnerable() -> bool:
	return state == State.DASH or _invulnerable > 0.0


func ready_dashes() -> int:
	return dash_cooldowns.count(0.0)


## Переносит героя на новую арену. Здоровье и заряды рывка сохраняются.
func teleport(to: Vector2) -> void:
	position = to
	velocity = Vector2.ZERO
	facing = Vector2.DOWN
	_knockback = Vector2.ZERO
	_attack_buffer = 0.0
	_invulnerable = 0.0
	_set_state(State.NORMAL)
	_trail.clear()
	_update_view(Vector2.ZERO)
	reset_physics_interpolation()


## Останавливает героя, когда вылазка закончена.
func freeze() -> void:
	velocity = Vector2.ZERO
	_invulnerable = 0.0
	_set_state(State.NORMAL)
	_update_view(Vector2.ZERO)
	set_physics_process(false)


## Возвращает true, если урон прошёл.
func take_damage(amount: int, from_position: Vector2) -> bool:
	if is_dead() or is_invulnerable():
		return false
	health = maxi(health - amount, 0)
	_invulnerable = Balance.HERO_HURT_INVULNERABILITY
	_knockback = from_position.direction_to(global_position) * Balance.HERO_KNOCKBACK
	_visual.flash()
	health_changed.emit(health, Balance.HERO_HEALTH)
	hurt.emit()
	if health == 0:
		state = State.DEAD
		velocity = Vector2.ZERO
		_slash.visible = false
		_visual.modulate.a = 1.0
		_visual.update_visual(&"dead", facing)
		died.emit()
	return true


func _physics_process(delta: float) -> void:
	for i in dash_cooldowns.size():
		dash_cooldowns[i] = maxf(dash_cooldowns[i] - delta, 0.0)
	if is_dead():
		return

	_invulnerable = maxf(_invulnerable - delta, 0.0)
	_attack_buffer = maxf(_attack_buffer - delta, 0.0)
	_knockback = _knockback.move_toward(Vector2.ZERO, 1400.0 * delta)
	_state_time += delta

	var input := _move_input()
	if Input.is_action_just_pressed(&"attack"):
		_attack_buffer = Balance.ATTACK_BUFFER
	if Input.is_action_just_pressed(&"dash") and state != State.DASH:
		_try_dash(input)

	match state:
		State.NORMAL:
			if input != Vector2.ZERO:
				facing = input
			velocity = input * Balance.HERO_SPEED + _knockback
			if _attack_buffer > 0.0:
				_start_attack()
		State.ATTACK:
			velocity = input * Balance.HERO_SPEED * Balance.ATTACK_MOVE_FACTOR + _knockback
			_process_attack()
		State.DASH:
			velocity = _dash_direction * Balance.DASH_SPEED
			if _state_time >= Balance.DASH_TIME:
				_set_state(State.NORMAL)

	move_and_slide()
	_update_view(input)


## Ввод с клавиатуры или стика, приведённый к 8 направлениям.
func _move_input() -> Vector2:
	var raw := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if raw == Vector2.ZERO:
		return Vector2.ZERO
	return Vector2.from_angle(snappedf(raw.angle(), PI / 4.0))


func _set_state(new_state: State) -> void:
	state = new_state
	_state_time = 0.0
	_slash.visible = false


func _try_dash(input: Vector2) -> void:
	var charge := dash_cooldowns.find(0.0)
	if charge == -1:
		return
	dash_cooldowns[charge] = Balance.DASH_RECHARGE
	_dash_direction = input if input != Vector2.ZERO else facing
	facing = _dash_direction
	_knockback = Vector2.ZERO
	_set_state(State.DASH)


func _start_attack() -> void:
	_attack_buffer = 0.0
	_already_hit.clear()
	_set_state(State.ATTACK)
	_place_hitbox()


func _process_attack() -> void:
	var active_end := Balance.ATTACK_WINDUP + Balance.ATTACK_ACTIVE
	var active := _state_time >= Balance.ATTACK_WINDUP and _state_time < active_end
	_slash.visible = active
	if active:
		_slash.set_progress((_state_time - Balance.ATTACK_WINDUP) / Balance.ATTACK_ACTIVE)
		var landed := false
		for body in _hitbox.get_overlapping_bodies():
			if body not in _already_hit and body.has_method(&"take_damage"):
				_already_hit.append(body)
				body.take_damage(Balance.ATTACK_DAMAGE, global_position)
				landed = true
		if landed:
			hit_landed.emit()
	if _state_time >= active_end + Balance.ATTACK_RECOVERY:
		_set_state(State.NORMAL)


func _place_hitbox() -> void:
	_hitbox.position = facing * Balance.ATTACK_REACH
	_hitbox.rotation = facing.angle()


func _update_view(input: Vector2) -> void:
	if state != State.ATTACK:
		_place_hitbox()
	var view_state := &"idle"
	if state == State.ATTACK:
		view_state = &"attack"
	elif state == State.DASH:
		view_state = &"dash"
	elif input != Vector2.ZERO:
		view_state = &"move"
	_visual.update_visual(view_state, facing)
	_trail.emitting = state == State.DASH
	# Мигание во время неуязвимости после урона.
	_visual.modulate.a = 0.45 if _invulnerable > 0.0 and fmod(_invulnerable, 0.16) > 0.08 else 1.0
