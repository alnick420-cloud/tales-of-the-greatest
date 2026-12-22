extends CharacterBody2D

# values
@export var speed: float = 67.0
@export var gravity: float = 400.0
@export var terminal_velocity: float = 500.0

@onready var enemy_stats: EnemyStats = $EnemyStats
@onready var attack_box: AttackBox = $AttackBox
@onready var _sprite_idle: AnimatedSprite2D = $AnimatedSprite2D
@onready var _sprite_attack: AnimatedSprite2D = $AttackBox/AnimatedSprite2D

var attacking := false
var direction := Vector2.LEFT

func _ready() -> void:
	enemy_stats.died.connect(_on_died)
	_sprite_attack.visible = false
	$Flip/EnemyRay.add_exception(attack_box)
	$Flip/EnemyRay.add_exception($Hitbox)

func _physics_process(delta: float) -> void:
	velocity.x = direction.x * speed

	# Turn around
	var ledge_hit: bool = $Flip/LedgeRay.is_colliding() and not $Flip/LedgeRay.get_collider().is_in_group("Player")
	var wall_hit: bool = $Flip/WallRay.is_colliding() and not $Flip/WallRay.get_collider().is_in_group("Player")

	if ledge_hit or wall_hit:
		direction *= -1
		$Flip/LedgeRay.target_position.x *= -1
		$Flip/WallRay.target_position.x *= -1
		$Flip/EnemyRay.target_position.x *= -1
		attack_box.position.x *= -1
		$AttackBox/CollisionShape2D.position.x *= -1
		_sprite_idle.flip_h = not _sprite_idle.flip_h
		_sprite_attack.flip_h = not _sprite_attack.flip_h

	# Attack if the player is detected
	attacking = $Flip/EnemyRay.is_colliding() and $Flip/EnemyRay.get_collider().is_in_group("Player")

	if attacking:
		_sprite_idle.visible = false
		velocity.x = 0
		$AttackBox/AnimatedSprite2D.play("Attack")
	else:
		_sprite_idle.visible = true
		$AnimatedSprite2D.play("Idle")

	_sprite_attack.visible = attacking
	$AttackBox/CollisionShape2D.disabled = not attacking
	if attacking:
		_sprite_attack.play()
	else:
		_sprite_attack.stop()

	# Gravity
	if not is_on_floor():
		velocity.y = min(terminal_velocity, velocity.y + gravity * delta)
	else:
		velocity.y = 0.0
	
	move_and_slide()

func _on_died() -> void:
	queue_free()
