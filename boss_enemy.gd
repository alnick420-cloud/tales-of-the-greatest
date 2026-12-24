extends CharacterBody2D

@export var speed: float = 70.0
@export var gravity: float = 400.0
@export var terminal_velocity: float = 500.0
@export var walk_time := Vector2(1.0, 5.0)   # min, max seconds
@export var idle_time := Vector2(0.5, 2.5)   # min, max seconds
@export var attack_cooldown: float = 0.8
@onready var death_sprite: AnimatedSprite2D = $Flip/DeathAnimation


@export var slash_hit_frames: Array[int] = [14, 19, 26]
@export var explosion_hit_frames: Array[int] = [9]  # set to your frame
@export var third_hit_frames: Array[int] = [5]      # set to your frame

@onready var boss_stats: BossStats = $BossStats
@onready var flip: Node2D = $Flip
@onready var ledge_ray: RayCast2D = $Flip/LedgeRay
@onready var wall_ray: RayCast2D = $Flip/WallRay
@onready var enemy_ray: RayCast2D = $Flip/EnemyRay
@onready var idle_sprite: AnimatedSprite2D = $Flip/Idle
@onready var walk_sprite: AnimatedSprite2D = $Flip/Walk

@onready var attacks: Array[Dictionary] = [
	make_attack($Flip/ThreeSlashShape, slash_hit_frames),
	make_attack($Flip/ExplosionShape, explosion_hit_frames),
	make_attack($Flip/WindSlashShape, third_hit_frames),
]

var dead := false
var resting := false
var state_time := 3.0
var direction := 1
var turn_left := 0.0
var current_attack := {}   # empty = not attacking
var last_attack := {}
var cooldown_left := 0.0

func make_attack(box: Area2D, hits: Array[int]) -> Dictionary:
	return {
		"box": box,
		"shape": box.get_node("CollisionShape2D"),
		"sprite": box.get_node("AnimatedSprite2D"),
		"hits": hits,
	}

func _ready() -> void:
	boss_stats.died.connect(_on_died)
	enemy_ray.add_exception($BossHitbox)
	death_sprite.visible = false

	for attack in attacks:
		enemy_ray.add_exception(attack["box"])
		attack["shape"].disabled = true
		var sprite: AnimatedSprite2D = attack["sprite"]
		sprite.visible = false
		# works whether Loop is on or off
		sprite.animation_finished.connect(end_attack.bind(sprite))
		sprite.animation_looped.connect(end_attack.bind(sprite))

func _physics_process(delta: float) -> void:
	
	if dead:
		return
	
	turn_left -= delta
	cooldown_left -= delta

	var target = enemy_ray.get_collider()
	var player_seen: bool = target != null and target.is_in_group("Player")

	if player_seen and current_attack.is_empty() and cooldown_left <= 0:
		start_attack()

	var attacking := not current_attack.is_empty()
	var engaged := attacking or player_seen

	# switch between walk and idle
	if not engaged:
		state_time -= delta
		if state_time <= 0:
			resting = not resting
			var time_range: Vector2 = idle_time if resting else walk_time
			state_time = randf_range(time_range.x, time_range.y)

	var blocked := is_on_floor() and (wall_ray.is_colliding() or not ledge_ray.is_colliding())

	if blocked and not engaged and not resting and turn_left <= 0:
		turn_around()
		blocked = false

	var standing := engaged or resting or blocked
	velocity.x = 0.0 if standing else direction * speed

	if attacking:
		show_sprite(current_attack["sprite"])
		current_attack["shape"].disabled = not (current_attack["sprite"].frame in current_attack["hits"])
	elif standing:
		show_sprite(idle_sprite)
	else:
		show_sprite(walk_sprite)

	if not is_on_floor():
		velocity.y = min(terminal_velocity, velocity.y + gravity * delta)

	move_and_slide()


func start_attack() -> void:
	var choices := attacks.filter(func(a): return a["box"] != last_attack.get("box"))
	current_attack = choices.pick_random()
	last_attack = current_attack

	var sprite: AnimatedSprite2D = current_attack["sprite"]
	sprite.set_frame_and_progress(0, 0.0)
	sprite.play()

func end_attack(sprite: AnimatedSprite2D) -> void:
	if current_attack.is_empty() or current_attack["sprite"] != sprite:
		return
	current_attack["shape"].set_deferred("disabled", true)
	sprite.stop()
	current_attack = {}
	cooldown_left = attack_cooldown

func turn_around() -> void:
	direction *= -1
	turn_left = 0.5
	flip.scale.x = direction
	ledge_ray.force_raycast_update()
	wall_ray.force_raycast_update()

func show_sprite(sprite: AnimatedSprite2D) -> void:
	var all_sprites: Array = [idle_sprite, walk_sprite]
	for attack in attacks:
		all_sprites.append(attack["sprite"])
	for s in all_sprites:
		s.visible = s == sprite
	if not sprite.is_playing():
		sprite.play()

func _on_died() -> void:
	if dead:
		return
	dead = true
	current_attack = {}
	velocity = Vector2.ZERO

	# stop dealing and taking damage, let the player walk through
	for attack in attacks:
		attack["shape"].set_deferred("disabled", true)
		attack["sprite"].stop()
		attack["sprite"].visible = false
	$BossHitbox/CollisionShape2D.set_deferred("disabled", true)
	$CollisionShape2D.set_deferred("disabled", true)

	idle_sprite.visible = false
	walk_sprite.visible = false
	death_sprite.visible = true
	death_sprite.play()

	
	await death_sprite.animation_finished
	Global.player.player_stats.lose_kindness(20)
	queue_free()
