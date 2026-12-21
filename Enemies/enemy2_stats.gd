class_name EnemyStats2 extends Node

signal health_changed(current, max)
signal died

@export var max_health := 100
var health: int

func _ready() -> void:
	health = max_health

func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)
	if health == 0:
		died.emit()
