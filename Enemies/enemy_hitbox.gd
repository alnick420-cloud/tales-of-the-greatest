class_name EnemyHitbox extends Area2D

@export var stats: EnemyStats

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is AttackBox || AttackBox2 and stats:
		stats.take_damage(area.damage)
