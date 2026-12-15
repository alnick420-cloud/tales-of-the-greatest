class_name ComboAttack extends Node

signal attack_started(step: int)
signal attack_finished

const COMBO := [
	{"anim": "Attacking1", "damage": 1, "hit_start": 3, "hit_end": 5},
	{"anim": "Attacking2", "damage": 1, "hit_start": 1, "hit_end": 2},
	{"anim": "Attacking3", "damage": 2, "hit_start": 1, "hit_end": 2}
]

@export var attack_box: AttackBox
@export var combo_window:= 0.4

var is_attacking := false
var combo_step := 0
var attack_queued := false

var _sprite: AnimatedSprite2D
var _shape: CollisionShape2D
var _timer:= Timer.new()

func _ready() -> void:
	_sprite = attack_box.get_node("AnimatedSprite2D")
	_shape = attack_box.get_node("CollisionShape2D")
	_timer.one_shot = true
	add_child(_timer)
	_timer.timeout.connect(_reset)
	_sprite.animation_finished.connect(_on_animation_finished)
	_sprite.frame_changed.connect(_on_frame_changed)
	_end_hit()
	

func try_attack() -> void:
	if is_attacking:
		attack_queued = true
	else:
		_start()
		
func cancel() -> void:
	_end_hit()
	is_attacking = false
	_reset()
	
func _start() -> void:
	is_attacking = true
	attack_queued = false
	_timer.stop()
	var step = COMBO[combo_step]
	attack_box.damage = step.damage
	_sprite.visible = true
	_sprite.play(step.anim)
	attack_started.emit(combo_step)
	
func _on_frame_changed() -> void:
	if not is_attacking:
		return
	var step = COMBO[combo_step]
	var active: bool = _sprite.frame >= step.hit_start and _sprite.frame <= step.hit_end
	_shape.set_deferred("disable", not active)

func _on_animation_finished() -> void:
	_end_hit()
	is_attacking = false
	attack_finished.emit()
	combo_step += 1
	if combo_step >= COMBO.size():
		_reset()
	elif attack_queued:
		_start()
	else:
		_timer.start(combo_window)
		
func _end_hit() -> void:
	_shape.set_deferred("disabled", true)
	_sprite.visible = false
	

func _reset() -> void:
	combo_step = 0
	attack_queued = false
