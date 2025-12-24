
Eight Floors Up — Option A (spaces-only) — v3 warning-clean build

Applied fixes:
- Signals in Events.gd annotated with @warning_ignore("unused_signal").
- SynergyManager _apply_* methods use _player (unused param convention).
- FloorGenerator uses int(floor_index/2.0) to avoid integer-division warning; adds rooms via Game.get_tree().
- Game.gd includes _rooms_for_floor and rarity_weights_for_floor(floor_index) (no shadowing of built-in floor()).
- Player.gd uses _delta in _process/_physics_process.
- ItemDB.gd guards empty candidate arrays and uses Python-style conditional expressions (no ternary '? :').

Import in Godot 4.x and press Play. Main scene: res://scenes/Main.tscn.
