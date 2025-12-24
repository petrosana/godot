
extends CharacterBody2D
class_name Player

@export var move_speed: float = 250.0
@export var dash_speed: float = 500.0
@export var dash_cooldown: float = 1.2
@export var health_hearts: int = 3
@export var armor_pips: int = 0

var dash_ready: bool = true
var current_weapon: Weapon
var attachments: Dictionary = {}
var passives: Array = []
var gear: Array = []

func _ready() -> void:
	current_weapon = Weapon.new()
	current_weapon.equip_base("service_pistol")

func _physics_process(_delta: float) -> void:
	var dir: Vector2 = Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up"))
	velocity = dir.normalized() * move_speed
	move_and_slide()

func _process(_delta: float) -> void:
	if Input.is_action_pressed("shoot"):
		var aim: Vector2 = (get_global_mouse_position() - global_position).normalized()
		current_weapon.fire(global_position, aim)
	if Input.is_action_just_pressed("dash") and dash_ready:
		_do_dash()

func _do_dash() -> void:
	dash_ready = false
	velocity = velocity.normalized() * dash_speed
	move_and_slide()
	await get_tree().create_timer(dash_cooldown).timeout
	dash_ready = true

func add_item(item: Dictionary) -> void:
	match item.get("type", ""):
		"weapon":
			current_weapon.equip_base(item.get("id"))
		"attachment":
			current_weapon.add_attachment(item)
		"passive":
			passives.append(item.get("id"))
		"gear":
			gear.append(item.get("id"))
	Events.emit_signal("player_stats_changed")
