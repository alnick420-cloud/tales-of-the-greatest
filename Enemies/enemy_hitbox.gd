class_name Hitbox extends Area2D

@export var stats: EnemyStats
@export var player_stats: PlayerStats
var animation_player: AnimationPlayer

func _ready() -> void:
	area_entered.connect(_on_area_entered)

	var found := get_parent().find_children("*", "AnimationPlayer")
	if not found.is_empty():
		animation_player = found[0]


func _on_area_entered(area: Area2D) -> void:
	# Ignore your own attack box
	if not area is AttackBox or area.get_parent() == get_parent():
		return

	if stats:
		stats.take_damage(area.damage)
		if animation_player:
			animation_player.play("flashing")

	if player_stats:
		player_stats.take_damage(area.damage)
