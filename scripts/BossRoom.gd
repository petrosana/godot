
extends Node2D

func _ready() -> void:
	var boss: Node2D = load("res://scenes/actors/Boss.tscn").instantiate()
	add_child(boss)
	boss.connect("defeated", Callable(self, "_on_boss_defeated"))

func _on_boss_defeated() -> void:
	Events.emit_signal("boss_defeated", Game.current_floor)
	Game.advance_floor()
