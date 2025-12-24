
extends Node

const FLOORS: int = 8

var current_floor: int = 1
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var player: Node = null
var cash: int = 0
var intel: int = 0

func _ready() -> void:
    rng.randomize()
    Events.connect("cash_changed", Callable(self, "_on_cash_changed"))

func _on_cash_changed(new_amount: int) -> void:
    cash = new_amount

func load_floor(floor_index: int) -> void:
    var gen: FloorGenerator = FloorGenerator.new()
    gen.rng = rng
    gen.target_rooms = _rooms_for_floor(floor_index)
    gen.generate_floor(floor_index)

func _rooms_for_floor(floor_index: int) -> int:
    var base: int = 6
    var growth: int = clamp((floor_index - 1), 0, 6)
    return base + growth + (randi() % 2)

func rarity_weights_for_floor(floor_index: int) -> Dictionary:
    return {
        "common":    max(0.60 - 0.06 * (floor_index - 1), 0.20),
        "uncommon":  min(0.30 + 0.03 * (floor_index - 1), 0.40),
        "rare":      min(0.09 + 0.02 * (floor_index - 1), 0.25),
        "legendary": min(0.01 + 0.01 * (floor_index - 1), 0.15),
    }

func advance_floor() -> void:
    current_floor += 1
    if current_floor > FLOORS:
        return
    load_floor(current_floor)
