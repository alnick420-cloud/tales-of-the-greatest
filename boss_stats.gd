class_name BossStats extends Node

signal health_changed(current, max)
signal died

@export var max_health := 100
@export var health: int
@export var damage: int = 25

func _ready() -> void:
	health = max_health

func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)
	print("Boss health rn: ", health)
	if health == 0:
		died.emit()
