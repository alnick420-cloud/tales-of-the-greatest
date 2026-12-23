extends CharacterBody2D

signal health_changed(hp, max_hp)
signal died

enum State { PATROL, CHASE, ATTACK, DEAD }

@export var max_hp := 300
@export var speed := 50.0
@export var damage := 1
@export var attack_range := 60.0
@export var windup := 0.6
@export var cooldown := 2.0
@export var gravity := 900.0

var hp: int
var phase := 1
var state := State.PATROL
var direction := 1
var cooldown_left := 0.0
var player: Node2D
var turn_left := 0.0   # add this line

@onready var idle_sprite: AnimatedSprite2D = $Idle
@onready var walk_sprite: AnimatedSprite2D = $Walk
@onready var flip: Node2D = $Flip
@onready var ledge_ray: RayCast2D = $Flip/LedgeRay
@onready var wall_ray: RayCast2D = $Flip/WallRay
@onready var enemy_ray: RayCast2D = $Flip/EnemyRay
@onready var hitbox: Area2D = $Hitbox
@onready var attack_area: Area2D = $Flip/AttackPattern
@onready var attack_sprite: AnimatedSprite2D = $Flip/AttackPattern/AnimatedSprite2D

func _ready() -> void:
	hp = max_hp
	attack_area.monitoring = false
	hitbox.body_entered.connect(_damage_player)
	attack_area.body_entered.connect(_damage_player)
	show_sprite(idle_sprite)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	cooldown_left -= delta

	match state:
		State.PATROL: patrol()
		State.CHASE: chase()
		_: velocity.x = 0

	move_and_slide()

func patrol() -> void:
	var seen = enemy_ray.get_collider()
	if seen and seen.is_in_group("Player"):
		player = seen
		state = State.CHASE
		return

	turn_left -= get_physics_process_delta_time()

	if is_on_floor() and is_blocked():
		velocity.x = 0
		show_sprite(idle_sprite)
		if turn_left <= 0:
			face(-direction)
			turn_left = 1.0
		return

func chase() -> void:
	if not is_instance_valid(player):
		state = State.PATROL
		return

	var dx := player.global_position.x - global_position.x
	if abs(dx) > 5:
		face(1 if dx > 0 else -1)

	if abs(dx) <= attack_range:
		velocity.x = 0
		show_sprite(idle_sprite)
		if cooldown_left <= 0:
			attack()
	elif is_blocked():
		velocity.x = 0
		show_sprite(idle_sprite)
	else:
		velocity.x = direction * speed
		show_sprite(walk_sprite)

func is_blocked() -> bool:
	return wall_ray.is_colliding() or not ledge_ray.is_colliding()

func face(dir: int) -> void:
	if dir == direction:
		return
	direction = dir
	flip.scale.x = dir
	idle_sprite.flip_h = dir < 0
	walk_sprite.flip_h = dir < 0
	ledge_ray.force_raycast_update()
	wall_ray.force_raycast_update()

func show_sprite(sprite: AnimatedSprite2D) -> void:
	for s in [idle_sprite, walk_sprite, attack_sprite]:
		s.visible = s == sprite
	if not sprite.is_playing():
		sprite.play()

func attack() -> void:
	state = State.ATTACK

	# warning flash before the hit
	show_sprite(idle_sprite)
	idle_sprite.modulate = Color.YELLOW
	await get_tree().create_timer(windup).timeout
	idle_sprite.modulate = Color.WHITE
	if state == State.DEAD: return

	show_sprite(attack_sprite)
	attack_sprite.frame = 0
	attack_sprite.play()
	attack_area.monitoring = true
	await attack_sprite.animation_finished
	if state == State.DEAD: return

	attack_area.set_deferred("monitoring", false)
	cooldown_left = cooldown
	state = State.CHASE

func take_damage(amount: int) -> void:
	if state == State.DEAD: return

	hp = max(hp - amount, 0)
	health_changed.emit(hp, max_hp)

	if state == State.PATROL:
		player = get_tree().get_first_node_in_group("player")
		state = State.CHASE

	if hp == 0:
		die()
	elif phase == 1 and hp <= max_hp / 2:
		phase = 2
		speed *= 1.5
		windup *= 0.7
		cooldown *= 0.6
		modulate = Color(1, 0.5, 0.5)

func die() -> void:
	state = State.DEAD
	hitbox.set_deferred("monitoring", false)
	attack_area.set_deferred("monitoring", false)
	died.emit()

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	await tween.finished
	queue_free()

func _damage_player(body: Node2D) -> void:
	if state != State.DEAD and body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
