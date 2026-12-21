extends CharacterBody2D

signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal died

# Movement
@export var speed: float = 200.0
@export var sprint_speed: float = 350.0
@export var dodge_speed: float = 600.0
@export var dodge_duration: float = 0.2
@export var dodge_cooldown: float = 0.6

# Health
@export var max_health: float = 100.0
var health: float

# Stamina
@export var max_stamina: float = 100.0
@export var sprint_cost: float = 20.0
@export var dodge_cost: float = 25.0
@export var stamina_regen: float = 15.0
@export var regen_delay: float = 1.0

var stamina: float
var regen_timer: float = 0.0

# Player states
var is_dodging: bool = false
var is_dead: bool = false
var dodge_timer: float = 0.0
var cooldown_timer: float = 0.0

var dodge_direction: Vector2 = Vector2.ZERO
var last_direction: Vector2 = Vector2.DOWN
# Combat
@onready var weapon = $Weapon


func _ready() -> void:
	health = max_health
	stamina = max_stamina
	
	add_to_group("player")


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	cooldown_timer = maxf(cooldown_timer - delta, 0.0)
	regen_timer = maxf(regen_timer - delta, 0.0)

	var direction = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	if direction != Vector2.ZERO:
		last_direction = direction

	# Start dodge
	if Input.is_action_just_pressed("dodge"):
		if not is_dodging and cooldown_timer <= 0.0:
			if stamina >= dodge_cost:
				start_dodge()
				
	# Combat input
	if not is_dodging:
		handle_combat()

	# Movement
	if is_dodging:
		velocity = dodge_direction * dodge_speed
	else:
		var current_speed = speed

		if Input.is_action_pressed("sprint"):
			if direction != Vector2.ZERO:
				if stamina >= sprint_cost * delta:
					current_speed = sprint_speed
					use_stamina(sprint_cost * delta)

		velocity = direction * current_speed

	move_and_slide()

	if is_dodging:
		dodge_timer -= delta

		if dodge_timer <= 0.0:
			is_dodging = false

	# Regenerate stamina
	if regen_timer <= 0.0 and not is_dodging:
		if stamina < max_stamina:
			stamina = minf(
				stamina + stamina_regen * delta,
				max_stamina
			)

			stamina_changed.emit(stamina, max_stamina)


func start_dodge() -> void:
	is_dodging = true
	dodge_timer = dodge_duration
	cooldown_timer = dodge_cooldown
	dodge_direction = last_direction

	use_stamina(dodge_cost)


func use_stamina(amount: float) -> void:
	stamina = maxf(stamina - amount, 0.0)
	regen_timer = regen_delay

	stamina_changed.emit(stamina, max_stamina)


func take_damage(amount: float) -> void:
	if is_dodging or is_dead:
		return

	health = maxf(health - amount, 0.0)

	health_changed.emit(health, max_health)

	if health <= 0.0:
		die()


func heal(amount: float) -> void:
	if is_dead:
		return

	health = minf(health + amount, max_health)

	health_changed.emit(health, max_health)


func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO

	died.emit()
	print("Player defeated")
	

func handle_combat() -> void:
	if not weapon.can_attack():
		return

	# Light attack
	if Input.is_action_just_pressed("attack_light"):
		if stamina >= weapon.LIGHT_STAMINA:
			if weapon.light_attack():
				use_stamina(weapon.LIGHT_STAMINA)

	# Heavy attack
	elif Input.is_action_just_pressed("attack_heavy"):
		if stamina >= weapon.HEAVY_STAMINA:
			if weapon.heavy_attack():
				use_stamina(weapon.HEAVY_STAMINA)
