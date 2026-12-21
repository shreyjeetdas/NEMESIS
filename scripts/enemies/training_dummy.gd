
extends CharacterBody2D

signal damage_received(amount: float)
signal defeated

@export var max_health: float = 100.0

var health: float
var is_dead: bool = false
var original_color: Color

@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar
@onready var respawn_timer: Timer = $RespawnTimer
@onready var hit_flash_timer: Timer = $HitFlashTimer
@onready var collision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	health = max_health
	original_color = sprite.modulate

	health_bar.max_value = max_health
	health_bar.value = health

	add_to_group("damageable")

	respawn_timer.timeout.connect(respawn)
	hit_flash_timer.timeout.connect(reset_flash)

	print("Training dummy initialized")


func take_damage(amount: float) -> void:
	if is_dead:
		return

	health = maxf(health - amount, 0.0)
	health_bar.value = health

	damage_received.emit(amount)

	sprite.modulate = Color.RED
	hit_flash_timer.start()

	print("Dummy received: ", amount, " damage")
	print("Dummy HP: ", health, "/", max_health)

	if health <= 0.0:
		die()


func reset_flash() -> void:
	sprite.modulate = original_color


func die() -> void:
	is_dead = true

	hide()
	collision.set_deferred("disabled", true)

	defeated.emit()
	respawn_timer.start()

	print("Training dummy defeated")


func respawn() -> void:
	health = max_health
	is_dead = false

	health_bar.value = health
	sprite.modulate = original_color

	collision.set_deferred("disabled", false)
	show()

	print("Training dummy respawned")
