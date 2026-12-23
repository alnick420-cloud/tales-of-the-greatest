extends StaticBody2D

@export var npc_id: String
@export var npc_name: String
# Dialog vars
@export var dialog_resource: Dialog
var current_state = "start"
var current_branch_index = 0


# Called when the node enters the scene tree for the first time.
func _ready():
	#Load dialog data from JSON file
	dialog_resource = Dialog.new()
	dialog_resource.load_from_json("res://Resources/Dialog/shopkeeper_dialog.json")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func start_dialog() -> void:
	var npc_dialogs = dialog_resource.get_npc_dialog(npc_id)
	if npc_dialogs.is_empty():
		return
	#todo: show dialog box
 
# Get current branch dialog
func get_current_dialog():
	var npc_dialogs = dialog_resource.get_npc_dialog(npc_id)
	if current_branch_index < npc_dialogs.size():
		for dialog in npc_dialogs[current_branch_index]["dialogs"]:
			if dialog["state"] == current_state:
				return dialog
	return null

# Update dialog branch so can move to next avail branch in dialog tree
func set_dialog_tree(branch_index):
	current_branch_index = branch_index
	current_state = "start"

# Update dialog state
func set_dialog_state(state):
	current_state = state
