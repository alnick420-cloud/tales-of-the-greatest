class_name CharacterStats extends Resource

signal health_changed(current, max)
signal died

@export var HEALTH : =10
@export var max_health := 10
@export var move_speed := 200.0


func take_damage(amount: int) -> void:
	HEALTH = max(HEALTH - amount, 0)
	health_changed.emit(HEALTH,max_health)
	if HEALTH == 0:
		died.emit()
