
extends Node2D
class_name ItemRoom

@export var floor_index: int = 1

func _ready() -> void:
    var item: Dictionary = ItemDB.pick_guaranteed_item(floor_index)
    _grant_item(item)

func _grant_item(item: Dictionary) -> void:
    if Game.player and Game.player.has_method("add_item"):
        Game.player.add_item(item)
        Events.emit_signal("item_added", item.get("id", "unknown"))
        SynergyManager.recompute(Game.player)
