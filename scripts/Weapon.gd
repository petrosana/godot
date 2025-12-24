
extends RefCounted
class_name Weapon

var id: String = "service_pistol"
var damage: float = 6.0
var fire_rate: float = 5.0
var accuracy: float = 0.90
var bullet_speed: float = 750.0
var reload_time: float = 1.4
var magazine: int = 15
var tags: Array = ["pistol"]

var attachments: Dictionary = {
	"muzzle": null,
	"optic": null,
	"magazine": null,
	"ammo": null,
	"underbarrel": null,
}

var last_shot_at: float = 0.0

func equip_base(weapon_id: String) -> void:
	var def: Dictionary = ItemDB.get_weapon_def(weapon_id)
	id = def.id
	damage = def.damage
	fire_rate = def.fire_rate
	accuracy = def.accuracy
	bullet_speed = def.bullet_speed
	reload_time = def.reload_time
	magazine = def.magazine
	tags = def.tags.duplicate()

func add_attachment(item: Dictionary) -> void:
	attachments[item.get("slot")] = item
	var mods: Dictionary = item.get("modifiers", {})
	for k in mods.keys():
		var v = mods[k]
		self.set(k, self.get(k) + v)

func fire(origin: Vector2, dir: Vector2) -> void:
	var now: float = float(Time.get_ticks_msec()) / 1000.0
	if (now - last_shot_at) < (1.0 / fire_rate):
		return
	last_shot_at = now

	var spread: float = (1.0 - accuracy) * 0.15
	var jitter: Vector2 = Vector2(randf_range(-spread, spread), randf_range(-spread, spread))

	var b: Node2D = load("res://scenes/actors/Bullet.tscn").instantiate()
	b.damage = damage
	b.speed = bullet_speed
	b.effects = _collect_bullet_effects()
	b.dir = (dir + jitter).normalized()
	b.global_position = origin
	Game.get_tree().current_scene.add_child(b)

func _collect_bullet_effects() -> Array:
	var effects: Array = []
	for slot in attachments.keys():
		var att = attachments[slot]
		if att and att.has("effects"):
			for e in att.effects:
				effects.append(e)
	effects = SynergyManager.mutate_bullet_effects(tags, attachments, effects)
	return effects
