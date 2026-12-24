class_name PlayerStats extends Node


signal health_changed(current, max)
signal died

@export var HEALTH : = 100
@export var max_health := 100
@export var move_speed := 200.0
@export var attack_damage: int = 10
@export var max_kindness: int = 100
@export var kindness:int = 70

func take_damage(amount: int) -> void:
	HEALTH = max(HEALTH - amount, 0)
	health_changed.emit(HEALTH,max_health)
	if HEALTH == 0:
		died.emit()

signal kindness_changed(current, max)

func lose_kindness(amount: int) -> void:
	kindness = clampi(kindness - amount, 0, max_kindness)
	kindness_changed.emit(kindness, max_kindness)
