extends Control

@onready var panel: Panel = $CanvasLayer/Panel
@onready var quest_list: VBoxContainer = $CanvasLayer/Panel/Contents/Details/QuestList
@onready var quest_title: Label = $CanvasLayer/Panel/Contents/Details/QuestDetails/QuestTitle
@onready var quest_description: Label = $CanvasLayer/Panel/Contents/Details/QuestDetails/QuestDescription
@onready var quest_objectives: VBoxContainer = $CanvasLayer/Panel/Contents/Details/QuestDetails/QuestObjectives
@onready var quest_rewards: VBoxContainer = $CanvasLayer/Panel/Contents/Details/QuestDetails/QuestRewards


var selected_quest: Quest = null
var quest_manager

func _ready():
	panel.visible = false
	clear_quest_details()
	#QUest manager/UI connection
	quest_manager = get_parent()
	quest_manager.quest_updated.connect(_on_quest_updated)
	quest_manager.objective_updated.connect(_on_objectives_updated)

# show/hide quest log
func show_hide_log():
	panel.visible = !panel.visible
	update_quest_lists()
	if selected_quest:
		_on_quest_selected(selected_quest)

# Populate quest list
func update_quest_lists():
	#Remove all items
	for child in quest_list.get_children():
		quest_list.remove_child(child)
		
	#Populate with new items
	var active_quests = get_parent().get_active_quests()
	if active_quests.size() == 0:
		clear_quest_details()
		Global.player.selected_quest = null
		Global.player.update_quest_tracker(null)
	else: 
		for quest in active_quests:
			var button = Button.new()
			button.add_theme_font_size_override("font_size", 15)
			button.text = quest.quest_name
			button.pressed.connect(_on_quest_selected.bind(quest))
			quest_list.add_child(button)
	# Update quest tracker
	Global.player.update_quest_tracker(selected_quest)	

func _on_quest_selected(quest: Quest):
	selected_quest = quest
	Global.player.selected_quest = quest
	#Populate details
	quest_title.text = quest.quest_name
	quest_description.text = quest.quest_description
	
	#Populate objectives
	for child in quest_objectives.get_children():
		quest_objectives.remove_child(child)
		
	for objective in quest_objectives:
		var label = Label.new()
		label.add_theme_font_size_override("font_size", 15)
		if objective.target_type == "collection":
			label.text = objective.description + "(" + str(objective.collected_quantity) + "/" + str(objective.required_quantity) + ")"
		else:
			label.text = objective.description
		if objective.is_completed:
			label.add_theme_color_override("font_color", Color(0,1,0))
		else:
			label.add_theme_color_override("font_color", Color(1,0,0))
		
		quest_objectives.add_child(label)
		
	# Populate rewards
	for child in quest_rewards.get_children():
		quest_rewards.remove_child(child)
	
	for reward in quest.rewards:
		var label = Label.new()
		label.add_theme_font_size_override("font_size", 15)
		label.add_theme_color_override("font_color", Color(0.8,0.8,0))
		label.text = "Rewards: " + reward.reward_type.capitalize() + ": " + str(reward.reward_amount)
		quest_rewards.add_child(label)

#trigger to clear quest details
		
func clear_quest_details():
	quest_title.text = ""
	quest_description.text = ""
	
	for child in quest_rewards.get_children():
		quest_rewards.remove_child(child)
	
	for child in quest_objectives.get_children():
		quest_objectives.remove_child(child)


#Trigger to update quest list
func _on_quest_updated(quest_id: String):
	if selected_quest and selected_quest.quest_id == quest_id:
		_on_quest_selected(selected_quest)
	else:
		update_quest_lists()

#Trigger to update quest details
func _on_objectives_updated(quest_id: String, objectives_id: String):
	if selected_quest and selected_quest.quest_id == quest_id:
		_on_quest_selected(selected_quest)
	else:
		update_quest_lists()
		
func _on_close_button_pressed() -> void:
	show_hide_log()
