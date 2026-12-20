extends CanvasLayer

@onready var health_bar: ProgressBar = $VBoxContainer/HealthBar
@onready var stamina_bar: ProgressBar = $VBoxContainer/StaminaBar


func bind_player(player) -> void:
	player.health_changed.connect(update_health)
	player.stamina_changed.connect(update_stamina)

	update_health(player.health, player.max_health)
	update_stamina(player.stamina, player.max_stamina)


func update_health(current: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current


func update_stamina(current: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
