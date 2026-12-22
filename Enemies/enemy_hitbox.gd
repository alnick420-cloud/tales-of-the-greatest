class_name EnemyHitbox extends Area2D

@export var stats: EnemyStats
var animation_player: AnimationPlayer

func _ready() -> void:
	area_entered.connect(_on_area_entered)

	var found := get_parent().find_children("*", "AnimationPlayer")
	if found.is_empty():
		print("No AnimationPlayer under: ", get_parent().get_path())
	else:
		animation_player = found[0]


func _on_area_entered(area: Area2D) -> void:
	if (area is AttackBox or area is AttackBox2) and stats:
		stats.take_damage(area.damage)
		if animation_player:
			animation_player.play("flashing")
