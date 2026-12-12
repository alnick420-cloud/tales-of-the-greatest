extends CharacterBody2D

@export var SPEED := 100 
@export var GRAVITY: int = 400
@export var TERMINAL_VELOCITY: int = 600
@export var JUMP_STRENGTH: int = -200
@onready var player_stats: = $PlayerStats
@onready var combo_attack: = $Combo



func _process(_delta: float) -> void:
	attack()
	# Add the gravity.
	
	if ($AnimationPlayer.is_playing()):
		$Hitbox/CollisionShape2D.disabled = true
	else :
		$Hitbox/CollisionShape2D.disabled = false
		
	var direction: Vector2
	
	if (Input.is_action_pressed("move_left")):
		direction = Vector2(-1,0)
		$AnimatedSprite2D.flip_h = true
		$AttackBox.scale.x = -1
		
	elif (Input.is_action_pressed("move_right")):
		direction = Vector2(1,0)
		$AnimatedSprite2D.flip_h = false
		$AttackBox.scale.x = 1
		
	if (Input.is_action_just_pressed("jump") && is_on_floor()):
		velocity.y = JUMP_STRENGTH
		$JumpSFX.play()
		
	if (not is_on_floor()):
		velocity.y += GRAVITY * _delta
		velocity.y = min(velocity.y, TERMINAL_VELOCITY)
		
	velocity.x = direction.x * SPEED
	move_and_slide()
	
	if (velocity.x != 0):
		$AnimatedSprite2D.animation = "Moving"
	else :
		$AnimatedSprite2D.animation = "Idle" 
	
	var camera = get_viewport().get_camera_2d()
	
	if (position.y > camera.limit_bottom):
		get_tree().quit()

func attack() -> void :
	if (Input.is_action_just_pressed("attack")):
		$AttackBox/AnimatedSprite2D.play("Attacking1")
		$AttackBox/CollisionShape2D.disabled = false
		$AttackBox.visible = true

func _on_animated_sprite_2d_animation_finished() -> void:
	$AttackBox/CollisionShape2D.disabled = true
	$AttackBox.visible = false

func _on_hitbox_body_entered(body: Node2D) -> void:
	if (body.is_in_group("Enemies")):
		player_stats.take_damage(1)
