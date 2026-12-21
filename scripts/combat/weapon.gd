
extends Node2D

signal attack_performed(attack_type: String, damage: int)

# Light attack configuration
const LIGHT_DAMAGE: int = 15
const LIGHT_STAMINA: float = 10.0
const LIGHT_RANGE: float = 70.0
const LIGHT_COOLDOWN: float = 0.35
const LIGHT_ARC: float = 90.0

# Heavy attack configuration
const HEAVY_DAMAGE: int = 35
const HEAVY_STAMINA: float = 25.0
const HEAVY_RANGE: float = 95.0
const HEAVY_COOLDOWN: float = 0.8
const HEAVY_ARC: float = 120.0

@onready var attack_timer: Timer = $AttackTimer

var attack_direction: Vector2 = Vector2.RIGHT
var current_range: float = 70.0
var current_arc: float = 90.0
var current_damage: int = 15
var attack_visual_time: float = 0.0
var current_attack: String = ""


func _ready() -> void:
	attack_timer.one_shot = true
	$Hitbox.monitoring = false


func _process(delta: float) -> void:
	if attack_visual_time > 0.0:
		attack_visual_time = maxf(
			0.0, attack_visual_time - delta
		)
		queue_redraw()


func can_attack() -> bool:
	return attack_timer.is_stopped()


func light_attack() -> bool:
	if not can_attack():
		return false

	execute_attack(
		"light",
		LIGHT_DAMAGE,
		LIGHT_RANGE,
		LIGHT_ARC,
		LIGHT_COOLDOWN
	)
	return true


func heavy_attack() -> bool:
	if not can_attack():
		return false

	execute_attack(
		"heavy",
		HEAVY_DAMAGE,
		HEAVY_RANGE,
		HEAVY_ARC,
		HEAVY_COOLDOWN
	)
	return true


func execute_attack(
	attack_type: String,
	damage: int,
	attack_range: float,
	arc: float,
	cooldown: float
) -> void:

	attack_direction = (
		get_global_mouse_position() - global_position
	).normalized()

	if attack_direction == Vector2.ZERO:
		attack_direction = Vector2.RIGHT

	current_attack = attack_type
	current_damage = damage
	current_range = attack_range
	current_arc = arc

	attack_timer.start(cooldown)
	attack_visual_time = 0.18

	attack_performed.emit(attack_type, damage)
	detect_hits()

	print("Attack: ", attack_type, " | Damage: ", damage)

	queue_redraw()


func _draw() -> void:
	if attack_visual_time <= 0.0:
		return

	var direction_angle: float = to_local(
		global_position + attack_direction
	).angle()
	var half_arc: float = deg_to_rad(current_arc / 2.0)

	var attack_color: Color

	if current_attack == "light":
		attack_color = Color(0.3, 0.7, 1.0, 0.8)
	else:
		attack_color = Color(1.0, 0.3, 0.2, 0.8)

	draw_arc(
		Vector2.ZERO,
		current_range,
		direction_angle - half_arc,
		direction_angle + half_arc,
		32,
		attack_color,
		5.0,
		true
	)

func detect_hits() -> void:
	var targets = get_tree().get_nodes_in_group("damageable")

	var minimum_dot = cos(deg_to_rad(current_arc / 2.0))

	for target in targets:
		if not target.has_method("take_damage"):
			continue

		if not target.is_visible_in_tree():
			continue

		var offset: Vector2 = (
			target.global_position - global_position
		)

		var distance: float = offset.length()

		# Check attack range
		if distance > current_range:
			continue

		var direction_to_target = offset.normalized()

		var dot_product = attack_direction.dot(
			direction_to_target
		)

		# Check attack angle
		if distance > 0.001 and dot_product < minimum_dot:
			continue

		target.take_damage(current_damage)

		print("Target hit: ", target.name)
