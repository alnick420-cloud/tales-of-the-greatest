class_name DialogUI extends Control

@onready var panel = $CanvasLayer/Panel
@onready var dialog_speaker = $CanvasLayer/Panel/DialogBox/DialogSpeaker
@onready var dialog_text = $CanvasLayer/Panel/DialogBox/DialogText
@onready var dialog_options = $CanvasLayer/Panel/DialogBox/DialogOptions


func _ready():
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.custom_minimum_size.x = 300
	dialog_text.custom_maximum_size.x = 600
	hide_dialog()

func show_dialog(speaker, text, options):
	panel.visible = true
	
	#Populate data
	dialog_speaker.text = speaker
	dialog_text.text = text
	
	#Remove existing options
	for option in dialog_options.get_children():
		dialog_options.remove_child(option)
	
	# Populate or fill up the options
	for option in options.keys():
		var button = Button.new()
		button.text = option
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(_on_option_selected.bind(option))
		dialog_options.add_child(button)
	
func hide_dialog():
	panel.visible = false
	Global.player.can_move = true

# close dialog
func _on_close_button_pressed() -> void:
	hide_dialog()
	
#Handle response selection
func _on_option_selected(option):
	get_parent().handle_dialog_option(option)
	
	
	
	
	
	
	
	
	
