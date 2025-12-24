
extends Node

func prices_for_floor(floor_index: int) -> Dictionary:
    return {"weapon": 40 + floor_index*10, "attachment": 30 + floor_index*8, "heal": 20 + floor_index*6}
