class_name Player extends CharacterBody2D

@export var SPEED := 100
@export var GRAVITY: int = 400
@export var TERMINAL_VELOCITY: int = 600
@export var JUMP_STRENGTH: int = -200
@onready var player_stats: PlayerStats = $PlayerStats
@onready var combo_attack: ComboAttack = $ComboAttack
@onready var combo_attack2: ComboAttack2 = $ComboAttack2
@export var facing := 1
@export var kindness := 20


func _process(_delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
		
	if direction != 0:
		velocity.x = direction * SPEED
		facing = int(direction)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	$AnimatedSprite2D.flip_h = facing < 0
		
	if (Input.is_action_just_pressed("jump") && is_on_floor()):
		velocity.y = JUMP_STRENGTH
		$JumpSFX.play()
	
	if (Input.is_action_just_pressed("attack") and is_on_floor() and combo_attack2.is_attacking == false):
		combo_attack.try_attack()
		print("Current hit damage: ", combo_attack.current_damage)
		
	if (Input.is_action_just_pressed("attack2") and is_on_floor() and combo_attack.is_attacking == false):
		combo_attack2.try_attack()
		
	if combo_attack.is_attacking || combo_attack2.is_attacking:
		$AnimatedSprite2D.visible = false
		SPEED = 15
		combo_attack.attack_box.scale.x = facing
		combo_attack2.attack_box.scale.x = facing
	else:
		SPEED = 100
		$AnimatedSprite2D.visible = true
		$AnimatedSprite2D.flip_h = facing < 0
	
	if (not is_on_floor()):
		velocity.y += GRAVITY * _delta
		velocity.y = min(velocity.y, TERMINAL_VELOCITY)
		
	move_and_slide()
	
	if velocity.y > 0 && not is_on_floor():
		$AnimatedSprite2D.animation = "Jumping"
		
	elif velocity.y < 0 && not is_on_floor():
		$AnimatedSprite2D.animation = "Falling"
	
	if (velocity.x != 0):
		$AnimatedSprite2D.animation = "Moving"
	else :
		$AnimatedSprite2D.animation = "Idle" 
	
	var camera = get_viewport().get_camera_2d()

	
	if (position.y > camera.limit_bottom):
		get_tree().quit()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if (body.is_in_group("Hostiles")):
		player_stats.take_damage(1)
