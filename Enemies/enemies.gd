extends CharacterBody2D

# values
@export var speed: float = 67.0
@export var gravity: float = 400.0
@export var terminal_velocity: float = 500.0

@onready var enemy_stats: EnemyStats = $EnemyStats
@onready var attack_box: AttackBox = $AttackBox
@onready var _sprite: AnimatedSprite2D = $AttackBox/AnimatedSprite2D

var attacking := false
var direction := Vector2.RIGHT

func _ready() -> void:
	enemy_stats.died.connect(_on_died)
	_sprite.visible = false
	$Flip/EnemyRay.add_exception(attack_box)
	$Flip/EnemyRay.add_exception($Hitbox)

func _physics_process(delta: float) -> void:
	velocity.x = direction.x * speed

	# Turn around
	if $Flip/LedgeRay.is_colliding() and not $Flip/LedgeRay.get_collider().is_in_group("Player"):
		direction *= -1
		$Flip/LedgeRay.target_position.x *= -1
		$Flip/EnemyRay.target_position.x *= -1
		$AnimatedSprite2D.flip_h = not $AnimatedSprite2D.flip_h
		attack_box.position.x *= -1
		$AttackBox/CollisionShape2D.position.x *= -1
		_sprite.flip_h = not _sprite.flip_h

	# Attack if the player is detected
	attacking = $Flip/EnemyRay.is_colliding() and $Flip/EnemyRay.get_collider().is_in_group("Player")

	if attacking:
		velocity.x = 0
		$AnimatedSprite2D.play("Attack")
	else:
		$AnimatedSprite2D.play("Idle")

	_sprite.visible = attacking
	$AttackBox/CollisionShape2D.disabled = not attacking
	if attacking:
		_sprite.play()
	else:
		_sprite.stop()

	# Gravity
	if not is_on_floor():
		velocity.y = min(terminal_velocity, velocity.y + gravity * delta)
	else:
		velocity.y = 0.0
	
	move_and_slide()

func _on_died() -> void:
	queue_free()
