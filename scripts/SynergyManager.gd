
extends Node

const RECIPES: Array = [
	{
		"id": "dual_pistols",
		"requires_all": ["pistol","dual-capable"],
		"requires_any": ["dual-enabler"],
		"apply": "_apply_dual_pistols",
	},
	{
		"id": "tracer_inferno",
		"requires_all": ["smg","incendiary","laser"],
		"requires_any": [],
		"apply": "_apply_tracer_inferno",
	},
	{
		"id": "breacher",
		"requires_all": ["shotgun","breach"],
		"requires_any": [],
		"apply": "_apply_breacher",
	},
	{
		"id": "chain_authority",
		"requires_all": ["shock","ricochet"],
		"requires_any": [],
		"apply": "_apply_chain_authority",
	},
]

func recompute(player: Node) -> void:
	var weapon: Weapon = player.current_weapon
	var tags: Array = weapon.tags.duplicate()
	for slot in weapon.attachments.keys():
		var att = weapon.attachments[slot]
		if att and att.has("tags"):
			tags.append_array(att.tags)
	for p in player.passives:
		var def = ItemDB.PASSIVES.get(p, null)
		if def and def.has("tags"):
			tags.append_array(def.tags)

	for s in RECIPES:
		var passes: bool = true
		if s.has("requires_all"):
			for t in s["requires_all"]:
				if not tags.has(t):
					passes = false
					break
		if passes and s.has("requires_any") and s["requires_any"].size() > 0:
			var any: bool = false
			for t in s["requires_any"]:
				if tags.has(t):
					any = true
					break
			if not any:
				passes = false
		if passes:
			var m: String = s["apply"]
			if has_method(m):
				call(m, player, weapon)
				Events.emit_signal("synergy_activated", s["id"])

func mutate_bullet_effects(tags: Array, attachments: Dictionary, effects: Array) -> Array:
	var a_tags: Array = []
	for slot in attachments.keys():
		var att = attachments[slot]
		if att and att.has("tags"):
			a_tags.append_array(att.tags)
	if a_tags.has("ricochet") and a_tags.has("shock") and not effects.has("chain_lightning"):
		effects.append("chain_lightning")
	return effects

func _apply_dual_pistols(_player: Node, weapon: Weapon) -> void:
	weapon.fire_rate *= 1.60
	weapon.accuracy -= 0.10
	weapon.reload_time *= 0.90
	weapon.tags.append("dual_wield")

func _apply_tracer_inferno(_player: Node, weapon: Weapon) -> void:
	weapon.tags.append("burn_bonus")

func _apply_breacher(_player: Node, weapon: Weapon) -> void:
	weapon.tags.append("breach_shot")

func _apply_chain_authority(_player: Node, weapon: Weapon) -> void:
	weapon.damage *= 0.90
	weapon.tags.append("ricochet_chain")
