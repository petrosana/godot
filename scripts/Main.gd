
extends Node2D

func _ready() -> void:
    Game.player = $Player
    Game.load_floor(1)
