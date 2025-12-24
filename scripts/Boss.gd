
extends Node2D
signal defeated

@export var hp: float = 300.0
@export var floor_index: int = 1

func take_damage(d: float) -> void:
	hp -= d
	if hp <= 0.0:
		emit_signal("defeated")
