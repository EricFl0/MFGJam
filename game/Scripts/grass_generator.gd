extends Node2D

@export var field_size: Vector2 = Vector2(1920, 1080)

@export_range(0, 600) var shadow_count: int = 65
@export_range(0, 700) var grass_count: int = 130
@export_range(0, 700) var detail_count: int = 150


@export var random_seed: int = 1506

var rng := RandomNumberGenerator.new()

func _draw():
	rng.seed = random_seed
	shadow()
	grass()
	details()


func random_pos(margin):
	return Vector2(
		rng.randf_range(margin, field_size.x - margin),
		rng.randf_range(margin, field_size.y - margin)
	)


func shadow():
	var color = Color(0.22, 0.48, 0.09, 0.2)

	for i in shadow_count:
		var center = random_pos(0)
		var rx = rng.randf_range(40, 120)
		var ry = rng.randf_range(25, 70)
		var offset = rng.randf_range(0, TAU)

		var points = PackedVector2Array()
		for j in 48:
			var angle = TAU * j / 48.0
			var wobble = 1.0 + 0.12 * sin(angle * 3 + offset)
			points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry) * wobble)

		draw_colored_polygon(points, color)


func grass():
	for i in grass_count:
		var base = random_pos(10)
		var color = Color(0.18, rng.randf_range(0.42, 0.48), 0.08, 0.8)
		var size = rng.randf_range(0.4, 0.8) 

		for x in [-1, 0, 1]:
			var start = base + Vector2(x * 3, 0)
			var height = 14 if x == 0 else 10 
			var tip = start + Vector2(x * 6, -height) * size
			draw_line(start, tip, color, 1.5, true)


func details():
	var color = Color(0.68, 0.9, 0.3, 0.65)

	for i in detail_count:
		draw_circle(random_pos(0), rng.randf_range(1.0, 2.5), color)
