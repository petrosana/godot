
extends Node2D
class_name Room

@export var grid_position: Vector2i
@export var enemies_min: int = 2
@export var enemies_max: int = 6
@export var locked: bool = false

var enemies: Array = []
var alive_count: int = 0

func _ready() -> void:
	_spawn_enemies()

func _spawn_enemies() -> void:
	var count: int = randi_range(enemies_min, enemies_max)
	alive_count = count
	for i in range(count):
		var enemy: CharacterBody2D = load("res://scenes/actors/Enemy.tscn").instantiate()
		add_child(enemy)
		enemy.connect("dead", Callable(self, "_on_enemy_dead"))
		enemies.append(enemy)

func _on_enemy_dead() -> void:
	alive_count -= 1
	if alive_count <= 0:
		Events.emit_signal("room_cleared", Game.current_floor, get_instance_id())
