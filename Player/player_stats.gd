class_name PlayerStats extends Node


signal health_changed(current, max)
signal died

@export var HEALTH : =100
@export var max_health := 100
@export var move_speed := 200.0
@export var attack_damage: int = 10
@export var kindness:int

func take_damage(amount: int) -> void:
	HEALTH = max(HEALTH - amount, 0)
	health_changed.emit(HEALTH,max_health)
	if HEALTH == 0:
		died.emit()
