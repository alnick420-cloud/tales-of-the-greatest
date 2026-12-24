class_name BossHitbox extends Area2D

@export var stats: BossStats
@export var player_stats: PlayerStats
var animation_player: AnimationPlayer

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	if not stats:
		stats = get_parent().get_node_or_null("BossStats")
	var found := get_parent().find_children("*", "AnimationPlayer")
	if not found.is_empty():
		animation_player = found[0]


func _on_area_entered(area: Area2D) -> void:
	# ignore your own attacks
	if owner.is_ancestor_of(area) or not area is AttackBox or area.owner == owner:
		return

	print(get_path(), " touched by: ", area.name, " (", area.owner.name, ")")

	if stats:
		stats.take_damage(area.damage)
		if animation_player:
			animation_player.stop()
			animation_player.play("flashing")

	if player_stats:
		player_stats.take_damage(area.damage)
