extends CharacterBody2D

# values
@export var player = get_tree().get_first_node_in_group("player")
@export var speed: float = 67.0
@export var gravity: float = 400.0
@export var terminal_velocity: float = 500.0
@export var health := 10
var attacking := false
var direction := Vector2.RIGHT

func _physics_process(_delta: float) -> void:

		# set the enemy velo based on direction
	velocity.x = direction.x * speed 
	
	# 2. Wall turn-around check
	if $Flip/LedgeRay.is_colliding():
		direction *= -1
		$Flip/LedgeRay.target_position.x *= -1
		$Flip/EnemyRay.target_position.x *= -1
		$AnimatedSprite2D.flip_h = !$AnimatedSprite2D.flip_h
	
	# Detects enemy position and attack if collided
	if $Flip/EnemyRay.is_colliding() and $Flip/EnemyRay.get_collider().is_in_group("Player"):
		velocity.x = 0
		attacking = true
		$AnimatedSprite2D.play("Attack")
	else:
		attacking = false
	if not attacking:
		$AnimatedSprite2D.play("Idle")
		
		
	# 3. Gravity (runs only in the air)
	if (not is_on_floor()):
		velocity.y += gravity
		velocity.y = min(terminal_velocity, velocity.y)
	else:
		velocity.y = 0.0
	
	# 4. Apply physics ALWAYS (un-indented outside the if-statement!)
	move_and_slide()

func _on_hitbox_area_entered(_area: Area2D) -> void:
	
	health -= 1
	print("Enemy Health -1")

	if (health <= 0) :
		
		print("Enemy Beaten!")
		
		queue_free()
