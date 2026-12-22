class_name Hitbox extends Area2D

@export var stats: EnemyStats
@export var player_stats: PlayerStats

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is AttackBox and stats:
		stats.take_damage(area.damage)

	if area is AttackBox and player_stats:
		player_stats.take_damage(area.damage)
