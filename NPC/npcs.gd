extends CharacterBody2D

# values
@export var npc_id: String
@export var npc_name: String
@export var hostile:= false
@export var speed: float = 0.0
@export var gravity: float = 400.0
@export var terminal_velocity: float = 500.0
@onready var player_stats: PlayerStats
@onready var _sprite: AnimatedSprite2D = $AttackBox/AnimatedSprite2D
@onready var enemy_stats: EnemyStats = $NPCStats
@onready var attack_box: AttackBox = $AttackBox
@onready var hitbox: Hitbox = $Hitbox
var attacking := false
var direction := Vector2.RIGHT

#Kindness interaction vars
@export var quest_kindness: int
@export var friendly_kindness: int

# Dialog vars
@export var dialog_resource: Dialog
@onready var dialog_manager: Node2D = $DialogManager
var current_state = "start"
var current_branch_index = 0

#Quest vars
@export var quests: Array[Quest] = []
var quest_manager: Node = null


func _ready():
	#Load dialog data from JSON file
	dialog_resource.load_from_json("res://Resources/Dialog/dialog_data.json")
	dialog_manager.npc = self
	enemy_stats.died.connect(_on_died)
	_sprite.visible = false
	$Flip/EnemyRay.add_exception(attack_box)
	$Flip/EnemyRay.add_exception($Hitbox)
	#Get quest manager
	quest_manager = Global.player.quest_manager
	print("NPC Ready. Quests loaded: ", quests.size())
	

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

	# Attack if the player is detected and kindness too low
	if hostile:
		speed = 100.0
		hitbox.set_deferred("disabled", false)   # enable
		$Flip/EnemyRay.set_deferred("disabled", false)
	else:
		speed = 0.0
		hitbox.set_deferred("disabled", true)   # disable
		$Flip/EnemyRay.set_deferred("disabled", true)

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

func face_player():
	#Use this if the npc by default faces RIGHT, else reverse the logic < to >
	var player = get_tree().get_first_node_in_group("Player")
	if player == null:
		return
	_sprite.flip_h = player.global_position.x < global_position.x

func start_dialog():
	face_player()
	var npc_dialogs = dialog_resource.get_npc_dialog(npc_id)
	if npc_dialogs.is_empty():
		return
	dialog_manager.show_dialog(self)
 
# Get current branch dialog
func get_current_dialog():
	var npc_dialogs = dialog_resource.get_npc_dialog(npc_id)
	if current_branch_index < npc_dialogs.size():
		for dialog in npc_dialogs[current_branch_index]["dialogs"]:
			if dialog["state"] == current_state:
				return dialog
	return null

# Update dialog branch so can move to next avail branch in dialog tree
func set_dialog_branch(branch_index):
	current_branch_index = branch_index
	current_state = "start"

# Update dialog state
func set_dialog_state(state):
	current_state = state
	
# offer quest  at required branch
func offer_quest(quest_id: String):
	print("Attempting to offer quest: ", quest_id)
	
	for quest in quests:
		if quest.quest_id == quest_id and quest.state == "not_started":
			quest.state = "in_progress"
			quest_manager.add_quest(quest)
			return
	print("Quest not found or already started")

# Return quest dialog
func get_quest_dialog() -> Dictionary:
	var active_quests = quest_manager.get_active_quests()
	for quest in active_quests:
		for objective in quest.objectives:
			if objective.target_id == npc_id and objective.target_type == "talk_to" and not objective.is_completed:
				if current_state == "start":
					return {"text": objective.objective_dialog, "options": {}}
	return {"text": "", "options": {}}
