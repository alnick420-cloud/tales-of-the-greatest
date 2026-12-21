extends Area2D

@onready var sprite_2d = $Sprite2D

@export var item_id: String = ""
@export var item_quantity: int = 1
@export var item_icon = Texture2D

func _process(_delta: float) -> void:
	item_id = "2"
	
func start_interact() -> void:
	print("I'm an item!")
