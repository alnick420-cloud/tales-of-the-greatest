class_name ComboAttack extends Node

signal attack_start(step: int)
signal attack_finished

const COMBO := [
	{"anim": "Attacking1", "damage": 1, "hit_start": 2, "hit_end": 4},
	{"anim": "Attacking2", "damage": 1, "hit_start": 2, "hit_end": 4},
	{"anim": "Attacking3", "damage": 2, "hit_start": 3, "hit_end": 5}
]
