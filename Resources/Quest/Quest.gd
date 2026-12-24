class_name Quest extends Resource

@export var quest_id: String
@export var quest_name: String
@export var quest_description: String
@export var state: String = "not_started"
@export var unlock_id: String
@export var objectives: Array[Objectives] = []
@export var rewards: Array[Rewards] = []

#Checks objectives state
func is_completed() -> bool:
	for objective in objectives:
		if not objective.is_completed:
			return false
	return true
	
# Update quest state
func complete_objective(objective_id: String, quantity: int = 1):
	for objective in objectives:
		if objective.id == objective_id:
			#collection objective
			if objective.target_type == "collection":
				objective.collected_quantity += quantity
				if objective.collected_quantity >= objective.required_quantity:
					objective.is_completed = true
			# talk to objective
			elif objective.target_type == "talk_to":
				objective.is_completed = true
			# slay enemy objective
			elif objective.target_type == "slay_enemy":
				objective.slain_quantity += quantity
				if objective.slain_quantity >= objective.required_quantity:
					objective.is_completed = true
			break
	# if all objective complete, mark quest as completed
	if is_completed():
		state = "complete"
