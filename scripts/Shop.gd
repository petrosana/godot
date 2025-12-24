
extends Node2D
class_name Shop

@export var floor_index: int = 1
var inventory: Array = []

func _ready() -> void:
	_roll_inventory()

func _roll_inventory() -> void:
	inventory.clear()
	inventory.append(ItemDB.pick_from_pool("weapon", floor_index))
	inventory.append(ItemDB.pick_from_pool("attachment", floor_index))
	inventory.append(ItemDB.pick_from_pool("consumable", floor_index))
	inventory.append(ItemDB.pick_from_pool("heal", floor_index))
