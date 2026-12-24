class_name Player extends CharacterBody2D

@export var SPEED := 200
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
@onready var objectives = $HUD/QuestTracker/Details/Objectives
@onready var texture_button: TextureButton = $HUD/TextureButton
@export var facing := 1
@export var can_move = true
@export var damage_interval: float = 0.5
@onready var health_bar: Sprite2D = $HUD/HealthBar
@onready var kindness_bar: Sprite2D = $HUD/KindnessBar

#dialog and quest vars
var selected_quest: Quest = null
var coin_amount = 0

var hurt_cooldown := 0.0
const RAY_LENGTH := 50

func _ready():
	Global.player = self
	quest_tracker.visible = false
	update_coins()
	texture_button.disabled = true
	# Signal connections
	player_stats.health_changed.connect(_on_health_changed)
	_on_health_changed(player_stats.HEALTH, player_stats.max_health)
	player_stats.died.connect(_on_died)
	player_stats.kindness_changed.connect(_on_kindness_changed)
	_on_kindness_changed(player_stats.kindness, player_stats.max_kindness)
	quest_manager.quest_updated.connect(_on_quest_updated)
	quest_manager.objective_updated.connect(_on_objective_updated)

func _process(_delta: float) -> void:
	
	hurt_cooldown -= _delta
	if hurt_cooldown <= 0.0:
		for area in $Hitbox.get_overlapping_areas():
			if area is AttackBox and area.get_parent() != self:
				$AnimatedSprite2D.play("Hurt")
				player_stats.take_damage(area.damage)
				print(area.owner.name, " dealt ", area.damage, " damage")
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
			var target = ledge_ray.get_collider()
			if target != null:
				if target.is_in_group("NPC"):
					can_move = false
					target.start_dialog()
					check_quest_objectives(target.npc_id, "talk_to")
				elif target.is_in_group("Items"):
					#check if item is needed for quest
					if is_item_needed(target.item_id):
						check_quest_objectives(target.item_id, "collection", target.item_quantity)
						target.queue_free()
					else:
						print("Item not needed for any active quest.")
					
	#Open/close quest log
	if event.is_action_pressed("ui_quest_menu"):
		quest_manager.show_hide_log()

func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.frame = 4 - ceili(float(current) / maximum * 4)
	

func _on_kindness_changed(current: int, maximum: int) -> void:
	kindness_bar.frame = 3 - ceili(float(current) / maximum * 3)
	
# Check if quest item is needed 
func is_item_needed(item_id: String) -> bool:
	if selected_quest != null:
		for objective in selected_quest.objectives:
			if objective.target_id == item_id and objective.target_type == "collection" and not objective.is_completed:
				return true
	return false

# TODO: Check if monster is needed for a slaying quest

func check_quest_objectives(target_id: String, target_type: String, quantity: int = 1):
	if selected_quest == null:
		return
	var objective_updated = false
	for objective in selected_quest.objectives:
		if objective.target_id == target_id and objective.target_type == target_type and not objective.is_completed:
			print("Completing objective for quest: ", selected_quest.quest_name)
			selected_quest.complete_objective(objective.id, quantity)
			objective_updated = true
			break
	#Provide rewards
	if objective_updated:
		if selected_quest.is_completed():
			handle_quest_completion(selected_quest)
		#Update UI
		update_quest_tracker(selected_quest)

#Coin rewards
func handle_quest_completion(quest: Quest):
	for reward in quest.rewards:
		if reward.reward_type == "coins":
			coin_amount += reward.reward_amount
			update_coins()
	update_quest_tracker(quest)
	quest_manager.update_quest(quest.quest_id, "completed")

# Update coin UI
func update_coins():
	amount.text = str(coin_amount)

func update_quest_tracker(quest: Quest):
	#if we have an active quest, populate tracker
	if quest:
		quest_tracker.visible = true
		title.text = quest.quest_name
		
		for child in objectives.get_children():
			objectives.remove_child(child)

		for objective in quest.objectives:
			var label = Label.new()
			label.text = objective.description
			label.add_theme_font_size_override("font_size", 12)
			
			if objective.is_completed:
				label.add_theme_color_override("font_color", Color(0,1,0))
			else:
				label.add_theme_color_override("font_color", Color(1,0,0))
			objectives.add_child(label)
	#no active quest, so hide tracker
	else:
		quest_tracker.visible = false

# update quest tracker UI if quest is completed
func _on_quest_updated(quest_id: String):
	var quest = quest_manager.get_quest(quest_id)
	if quest == selected_quest:
		update_quest_tracker(quest)

# Update quest tracker if objective is finished
func _on_objective_updated(quest_id: String, objective_id: String):
	if selected_quest and selected_quest.quest_id == quest_id:
		update_quest_tracker(selected_quest)

#Death, reload the main scene
func _on_died() -> void:
	get_tree().reload_current_scene.call_deferred()
