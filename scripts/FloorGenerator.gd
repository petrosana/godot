
extends Node
class_name FloorGenerator

var rng: RandomNumberGenerator
var target_rooms: int = 6

enum RoomType { COMBAT, ELITE, SHOP, ITEM, BOSS, SECRET }

class RoomData:
    var id: int
    var rtype: RoomType
    var enemies_min: int = 2
    var enemies_max: int = 6
    var position: Vector2i
    var locked: bool = false

var rooms: Array = []

func generate_floor(floor_index: int) -> void:
    rooms.clear()
    var start: RoomData = _make_room(RoomType.COMBAT, Vector2i(0, 0))
    rooms.append(start)

    var path_len: int = 3 + int(floor_index / 2.0)
    var prev: RoomData = start
    for i in range(path_len):
        var step_pos: Vector2i = prev.position + _rand_dir()
        var next: RoomData = _make_room(RoomType.COMBAT, step_pos)
        rooms.append(next)
        prev = next

    var boss: RoomData = _make_room(RoomType.BOSS, prev.position + _rand_dir())
    rooms.append(boss)

    while rooms.size() < target_rooms:
        var base_room: RoomData = rooms[rng.randi_range(0, rooms.size() - 1)]
        var pos: Vector2i = base_room.position + _rand_dir()
        if _occupied(pos):
            continue
        rooms.append(_make_room(RoomType.COMBAT, pos))

    _place_unique(RoomType.SHOP, 2)
    _place_unique(RoomType.ITEM, 1)
    _maybe_place_secrets(floor_index)
    _spawn_rooms(floor_index)

func _make_room(rt: RoomType, pos: Vector2i) -> RoomData:
    var rd: RoomData = RoomData.new()
    rd.id = rooms.size()
    rd.rtype = rt
    rd.position = pos
    return rd

func _rand_dir() -> Vector2i:
    var dirs: Array = [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]
    return dirs[rng.randi_range(0, dirs.size() - 1)]

func _occupied(pos: Vector2i) -> bool:
    for r in rooms:
        if r.position == pos:
            return true
    return false

func _place_unique(rt: RoomType, min_distance: int) -> void:
    var tries: int = 0
    while tries < 200:
        var candidate: RoomData = rooms[rng.randi_range(0, rooms.size()-1)]
        var dist: float = (candidate.position - Vector2i(0,0)).length()
        if candidate.rtype == RoomType.COMBAT and dist >= float(min_distance):
            candidate.rtype = rt
            return
        tries += 1

func _maybe_place_secrets(floor_index: int) -> void:
    if rng.randf() < 0.10 + floor_index * 0.03:
        var candidate: RoomData = rooms[rng.randi_range(0, rooms.size()-1)]
        if candidate.rtype == RoomType.COMBAT:
            candidate.rtype = RoomType.SECRET
            candidate.locked = true

func _spawn_rooms(floor_index: int) -> void:
    for r in rooms:
        var scene_path: String = ""
        match r.rtype:
            RoomType.COMBAT, RoomType.ELITE, RoomType.SECRET:
                scene_path = "res://scenes/rooms/Room.tscn"
            RoomType.SHOP:
                scene_path = "res://scenes/rooms/Shop.tscn"
            RoomType.ITEM:
                scene_path = "res://scenes/rooms/ItemRoom.tscn"
            RoomType.BOSS:
                scene_path = "res://scenes/rooms/BossRoom.tscn"

        var scene: Node = load(scene_path).instantiate()

        match r.rtype:
            RoomType.COMBAT, RoomType.ELITE, RoomType.SECRET:
                var room := scene as Room
                if room:
                    room.grid_position = r.position
                    room.enemies_min  = r.enemies_min
                    room.enemies_max  = r.enemies_max
                    room.locked       = r.locked
            RoomType.SHOP:
                var shop := scene as Shop
                if shop:
                    shop.floor_index = floor_index
            RoomType.ITEM:
                var item_room := scene as ItemRoom
                if item_room:
                    item_room.floor_index = floor_index
            RoomType.BOSS:
                pass

        Game.get_tree().current_scene.add_child(scene)
