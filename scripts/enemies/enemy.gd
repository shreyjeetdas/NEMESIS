
extends CharacterBody2D

signal damage_received(amount: float)
signal defeated
signal state_changed(new_state: String)

# Enemy configuration
@export var max_health: float = 100.0
@export var speed: float = 120.0
@export var detection_range: float = 300.0
@export var attack_range: float = 55.0
@export var attack_damage: float = 10.0

# Finite State Machine
enum State {
	IDLE,
	CHASE,
	ATTACK,
	RECOVER,
	DEAD
}

var current_state: State = State.IDLE

var health: float
var player: CharacterBody2D
var original_color: Color

@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var attack_timer: Timer = $AttackTimer
@onready var windup_timer: Timer = $WindupTimer
@onready var hit_flash_timer: Timer = $HitFlashTimer
@onready var collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	health = max_health
	original_color = sprite.modulate

	health_bar.max_value = max_health
	health_bar.value = health

	add_to_group("damageable")

	player = get_tree().get_first_node_in_group("player") as CharacterBody2D

	attack_timer.timeout.connect(finish_recovery)
	windup_timer.timeout.connect(perform_attack)
	hit_flash_timer.timeout.connect(reset_flash)

	print("Enemy initialized")


func _physics_process(_delta: float) -> void:
	if current_state == State.DEAD:
		return

	if not is_instance_valid(player):
		return

	if player.is_dead:
		windup_timer.stop()
		attack_timer.stop()
		change_state(State.IDLE)
		velocity = Vector2.ZERO
		return

	var distance = global_position.distance_to(
		player.global_position
	)

	match current_state:

		State.IDLE:
			velocity = Vector2.ZERO

			if distance <= detection_range:
				change_state(State.CHASE)

		State.CHASE:
			if distance > detection_range:
				velocity = Vector2.ZERO
				change_state(State.IDLE)

			elif distance <= attack_range:
				velocity = Vector2.ZERO
				start_attack()

			else:
				chase_player()

		State.ATTACK:
			velocity = Vector2.ZERO

		State.RECOVER:
			velocity = Vector2.ZERO

	move_and_slide()


func change_state(new_state: State) -> void:
	if current_state == new_state:
		return

	current_state = new_state

	var state_name = State.keys()[current_state]

	state_changed.emit(state_name)

	print("Enemy state: ", state_name)


func chase_player() -> void:
	var direction = (
		player.global_position - global_position
	).normalized()

	velocity = direction * speed


func start_attack() -> void:
	change_state(State.ATTACK)

	sprite.modulate = Color.YELLOW

	windup_timer.start()


func perform_attack() -> void:
	if current_state != State.ATTACK:
		return

	if is_instance_valid(player):
		if not player.is_dead:
			var distance = global_position.distance_to(
				player.global_position
			)

			if distance <= attack_range:
				player.take_damage(attack_damage)

				print("Enemy attack attempted")
			else:
				print("Enemy attack missed")

	sprite.modulate = original_color

	change_state(State.RECOVER)

	attack_timer.start()


func finish_recovery() -> void:
	if current_state != State.DEAD:
		change_state(State.IDLE)


func take_damage(amount: float) -> void:
	if current_state == State.DEAD:
		return

	health = maxf(health - amount, 0.0)

	health_bar.value = health

	damage_received.emit(amount)

	sprite.modulate = Color.WHITE
	hit_flash_timer.start()

	print("Enemy HP: ", health, "/", max_health)

	if health <= 0.0:
		die()


func reset_flash() -> void:
	if current_state == State.ATTACK:
		sprite.modulate = Color.YELLOW
	else:
		sprite.modulate = original_color


func die() -> void:
	change_state(State.DEAD)

	velocity = Vector2.ZERO

	attack_timer.stop()
	windup_timer.stop()
	hit_flash_timer.stop()

	collision.set_deferred("disabled", true)

	defeated.emit()

	print("Enemy defeated")

	queue_free()
