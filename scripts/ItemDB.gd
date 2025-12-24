
extends Node

const WEAPONS: Dictionary = {
    "service_pistol": {
        "id": "service_pistol", "type": "weapon", "rarity": "common",
        "damage": 6.0, "fire_rate": 5.0, "accuracy": 0.90, "bullet_speed": 750.0,
        "reload_time": 1.4, "magazine": 15, "tags": ["pistol"],
    },
    "detective_snub": {
        "id": "detective_snub", "type": "weapon", "rarity": "uncommon",
        "damage": 9.0, "fire_rate": 3.5, "accuracy": 0.88, "bullet_speed": 700.0,
        "reload_time": 1.6, "magazine": 6, "tags": ["pistol","dual-capable"],
    },
    "street_smg": {
        "id": "street_smg", "type": "weapon", "rarity": "common",
        "damage": 4.0, "fire_rate": 9.0, "accuracy": 0.75, "bullet_speed": 720.0,
        "reload_time": 1.9, "magazine": 30, "tags": ["smg"],
    },
    "urban_ar": {
        "id": "urban_ar", "type": "weapon", "rarity": "uncommon",
        "damage": 6.5, "fire_rate": 6.5, "accuracy": 0.85, "bullet_speed": 850.0,
        "reload_time": 2.0, "magazine": 30, "tags": ["ar"],
    },
}

const ATTACHMENTS: Dictionary = {
    "laser_sight": {
        "id": "laser_sight", "type": "attachment", "rarity": "common",
        "slot": "optic", "modifiers": {"accuracy": +0.05}, "effects": [],
        "tags": ["laser","optic"]
    },
    "ricochet_barrel": {
        "id": "ricochet_barrel", "type": "attachment", "rarity": "rare",
        "slot": "muzzle", "modifiers": {}, "effects": ["ricochet"], "tags": ["ricochet","muzzle"]
    },
    "incendiary_rounds": {
        "id": "incendiary_rounds", "type": "attachment", "rarity": "rare",
        "slot": "ammo", "modifiers": {}, "effects": ["burn"], "tags": ["ammo","incendiary"]
    },
    "breach_barrel": {
        "id": "breach_barrel", "type": "attachment", "rarity": "legendary",
        "slot": "muzzle", "modifiers": {"damage": +1.0}, "effects": ["pierce","breach"], "tags": ["muzzle","breach"]
    },
}

const PASSIVES: Dictionary = {
    "offhand_holster": {"id":"offhand_holster","type":"passive","rarity":"uncommon","tags":["dual-enabler"]},
    "caffeine_rush": {"id":"caffeine_rush","type":"passive","rarity":"common","tags":["rof"],"modifiers":{"player_fire_rate_mult":1.15}},
}

const GEAR: Dictionary = {
    "bulletproof_vest": {"id":"bulletproof_vest","type":"gear","rarity":"common","tags":["armor","vest"],"armor_bonus":2},
    "riot_shield": {"id":"riot_shield","type":"gear","rarity":"rare","tags":["riot","shield"],"front_block":0.6},
}

func get_weapon_def(id: String) -> Dictionary:
    return WEAPONS[id]

func pick_from_pool(kind: String, floor_index: int) -> Dictionary:
    var weights: Dictionary = Game.rarity_weights_for_floor(floor_index)
    var pool: Array = []
    match kind:
        "weapon": pool = WEAPONS.values()
        "attachment": pool = ATTACHMENTS.values()
        "consumable": pool = PASSIVES.values()
        "heal": pool = [{"id":"small_heart","type":"heal","rarity":"common"}]
    var candidates: Array = []
    for it in pool:
        if _rarity_pass(it.rarity, weights):
            candidates.append(it)
    return candidates[randi() % candidates.size()] if candidates.size() > 0         else (pool[randi() % pool.size()] if pool.size() > 0         else {"id":"fallback","type": kind, "rarity":"common"})

func pick_guaranteed_item(floor_index: int) -> Dictionary:
    var weights: Dictionary = Game.rarity_weights_for_floor(floor_index)
    var pool: Array = WEAPONS.values() + ATTACHMENTS.values() + PASSIVES.values() + GEAR.values()
    var candidates: Array = []
    for it in pool:
        if _rarity_pass(it.rarity, weights):
            candidates.append(it)
    return candidates[randi() % candidates.size()] if candidates.size() > 0         else (pool[randi() % pool.size()] if pool.size() > 0         else {"id":"fallback","type":"weapon","rarity":"common"})

func _rarity_pass(rarity: String, weights: Dictionary) -> bool:
    var roll: float = randf()
    match rarity:
        "common":    return roll < weights["common"]
        "uncommon":  return roll < weights["uncommon"]
        "rare":      return roll < weights["rare"]
        "legendary": return roll < weights["legendary"]
        _:            return true
