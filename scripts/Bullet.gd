
extends Node2D
class_name Bullet

var damage: float = 1.0
var speed: float = 600.0
var dir: Vector2 = Vector2.RIGHT
var effects: Array = []

func _physics_process(_delta: float) -> void:
	position += dir * speed * _delta
