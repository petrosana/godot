
extends CharacterBody2D
signal dead

@export var hp: float = 12.0

func take_damage(dmg: float) -> void:
    hp -= dmg
    if hp <= 0.0:
        emit_signal("dead")
        queue_free()
