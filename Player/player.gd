class_name Player extends CharacterBody2D

@export var SPEED := 100
@export var GRAVITY: int = 400
@export var TERMINAL_VELOCITY: int = 600
@export var JUMP_STRENGTH: int = -200
@onready var player_stats: PlayerStats = $PlayerStats
@onready var combo_attack: ComboAttack = $ComboAttack
@onready var combo_attack2: ComboAttack2 = $ComboAttack2
@onready var ray_cast: RayCast2D = $Flip/RayCast2D
@onready var ledge_ray: RayCast2D = $Flip/LedgeRay2D
@onready var icon: TextureRect = $HUD/Coins/Icon
@onready var amount: Label = $HUD/Coins/Amount
@onready var quest_manager: Node2D = $QuestManager
@onready var quest_tracker: ColorRect = $HUD/QuestTracker
@onready var title: Label = $HUD/QuestTracker/Details/Title
@onready var objectives: VBoxContainer = $HUD/QuestTracker/Details/Objectives
@onready var texture_button: TextureButton = $HUD/TextureButton
@export var facing := 1
@export var can_move = true
@export var damage_interval: float = 1.0
@onready var health_bar: Sprite2D = $HUD/HealthBar
@onready var kindness_bar: Sprite2D = $HUD/KindnessBar

var hurt_cooldown := 0.0
const RAY_LENGTH := 50

func _ready():
	Global.player = self
	quest_tracker.visible = false
	texture_button.disabled = true
	player_stats.health_changed.connect(_on_health_changed)
	_on_health_changed(player_stats.HEALTH, player_stats.max_health)
	player_stats.died.connect(_on_died)
	player_stats.kindness_changed.connect(_on_kindness_changed)
	_on_kindness_changed(player_stats.kindness, player_stats.max_kindness)

func _process(_delta: float) -> void:
	
	hurt_cooldown -= _delta
	if hurt_cooldown <= 0.0:
		for area in $Hitbox.get_overlapping_areas():
			if area is AttackBox and area.get_parent() != self:
				player_stats.take_damage(area.damage)
				print(area.get_parent().name, " dealt ", area.damage, " damage")
				hurt_cooldown = damage_interval
				break
	if can_move:
		var direction := Input.get_axis("move_left", "move_right")
		
		if direction != 0:
			velocity.x = direction * SPEED
			facing = int(direction)
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
		
	ray_cast.target_position.x = RAY_LENGTH * facing
	if facing == 1:
		ledge_ray.target_position.y = 40
		ledge_ray.target_position.x = 50
	else:
		ledge_ray.target_position.y = 40
		ledge_ray.target_position.x = -60
		
		
	$AnimatedSprite2D.flip_h = facing < 0
		
	if can_move:	
		if (Input.is_action_just_pressed("jump") && is_on_floor()):
			velocity.y = JUMP_STRENGTH
			$JumpSFX.play()
	
		if (Input.is_action_just_pressed("attack") and is_on_floor() and combo_attack2.is_attacking == false):
			combo_attack.try_attack()
		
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
	update_animation()
	
	var camera = get_viewport().get_camera_2d()
	
	if (position.y > camera.limit_bottom):
		get_tree().quit()


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Hostiles"):
		player_stats.take_damage(1)

func update_animation() -> void:
	if not is_on_floor():
		if velocity.y < 0:
			$AnimatedSprite2D.play("Jumping")
		
		else:
			$AnimatedSprite2D.play("Falling")
	
	elif (velocity.x != 0):
		$AnimatedSprite2D.play("Moving")
	else :
		$AnimatedSprite2D.play("Idle") 

func _input(event) -> void:
	if can_move:
		if event.is_action_pressed("interact"):
			var target = ray_cast.get_collider()
			if target != null:
				if target.is_in_group("NPC"):
					print("Hi there")
					can_move = false
					target.start_dialog()
				if target.is_in_group("Items"):
					print("This is an item")
					target.start_interact()

func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.frame = 4 - ceili(float(current) / maximum * 4)
	

func _on_kindness_changed(current: int, maximum: int) -> void:
	kindness_bar.frame = 3 - ceili(float(current) / maximum * 3)


func _on_died() -> void:
	get_tree().reload_current_scene.call_deferred()
