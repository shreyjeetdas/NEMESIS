extends Node2D

const TILE_SIZE = 32
const ARENA_WIDTH = 1152
const ARENA_HEIGHT = 648


func _ready() -> void:
	create_walls()
	$HUD.bind_player($Player)


func _draw() -> void:
	# Arena floor
	draw_rect(
		Rect2(0, 0, ARENA_WIDTH, ARENA_HEIGHT),
		Color("#20242e")
	)

	# Vertical grid lines
	for x in range(0, ARENA_WIDTH, TILE_SIZE):
		draw_line(
			Vector2(x, 0),
			Vector2(x, ARENA_HEIGHT),
			Color("#343b48")
		)

	# Horizontal grid lines
	for y in range(0, ARENA_HEIGHT, TILE_SIZE):
		draw_line(
			Vector2(0, y),
			Vector2(ARENA_WIDTH, y),
			Color("#343b48")
		)

	# Arena border
	draw_rect(
		Rect2(0, 0, ARENA_WIDTH, ARENA_HEIGHT),
		Color("#697386"),
		false,
		4.0
	)


func create_walls() -> void:
	var thickness = 32.0

	# Top wall
	create_wall(
		Vector2(576, -16),
		Vector2(1152, thickness)
	)

	# Bottom wall
	create_wall(
		Vector2(576, 664),
		Vector2(1152, thickness)
	)

	# Left wall
	create_wall(
		Vector2(-16, 324),
		Vector2(thickness, 648)
	)

	# Right wall
	create_wall(
		Vector2(1168, 324),
		Vector2(thickness, 648)
	)


func create_wall(
	wall_position: Vector2,
	wall_size: Vector2
) -> void:
	var wall = StaticBody2D.new()
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()

	shape.size = wall_size
	collision.shape = shape
	wall.position = wall_position

	wall.add_child(collision)
	add_child(wall)
