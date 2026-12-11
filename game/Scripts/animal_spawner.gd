extends Node

const SPAWN_ATTEMPTS := 32
const SPAWN_CLEARANCE := Vector2(12.0, 12.0)

@export var animal_scene: PackedScene = preload("res://Scenes/animal.tscn")
@export var animals: Array[Texture2D]

var animal_stats: Array[AnimalStats] = [
	preload("res://Resources/Animals/Dog1.tres"),
	preload("res://Resources/Animals/Cat1.tres"),
	preload("res://Resources/Animals/Cat2.tres"),
	preload("res://Resources/Animals/Cat3.tres"),
	preload("res://Resources/Animals/Dog2.tres"),
	preload("res://Resources/Animals/Mouse1.tres"),
	preload("res://Resources/Animals/Horse1.tres")
]

var rng := RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	#print("times up")
	
	#var new_animal = animal_scene.instantiate()
	#var new_animal_texture = animals.pick_random()
	#new_animal.position = Vector2(randf_range(200, 700), 500)
	#new_animal.tag = new_animal_texture.resource_path
	#new_animal.speed = 100
	#new_animal.points = 50
	#new_animal.get_node("Sprite2D").texture = new_animal_texture
	#add_child(new_animal)
	#new_animal.deform()
	
	var weights := PackedFloat32Array()
	for animal in animal_stats:
		if animal.spawnable == true:
			weights.append(animal.spawnRate)
		
	print(weights)
	
	spawn_animal(animal_stats[rng.rand_weighted(weights)])
	#var animal = animal_scene.instantiate()


func spawn_animal(stats: AnimalStats):
	var spawned_animal = animal_scene.instantiate()
	spawned_animal.stats = stats

	var collision_shape: CollisionShape2D = spawned_animal.get_node("RigidBody2D/CollisionShape2D")
	var spawn_position := Vector2.ZERO
	var position_found := false

	for _attempt in range(SPAWN_ATTEMPTS):
		var candidate := Vector2(randf_range(200, 700), 500)
		if is_animal_position_free(candidate, stats, collision_shape):
			spawn_position = candidate
			position_found = true
			break

	if not position_found:
		push_warning("No free spawn position found for animal: %s" % stats.tag)
		spawned_animal.free()
		return

	spawned_animal.position = spawn_position
	get_tree().current_scene.add_child(spawned_animal)

	spawned_animal.deform()
	spawned_animal._playSound()

func is_animal_position_free(
	position: Vector2,
	stats: AnimalStats,
	collision_shape: CollisionShape2D
) -> bool:
	var size := collision_shape.shape.get_rect().size
	size = Vector2(
		size.x * collision_shape.scale.x,
		size.y * collision_shape.scale.y
	) * stats.sizeScale + SPAWN_CLEARANCE

	var shape := RectangleShape2D.new()
	shape.size = size

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, position)
	query.collision_mask = 1 | 2
	query.collide_with_areas = true
	query.collide_with_bodies = true

	return get_viewport().world_2d.direct_space_state.intersect_shape(query, 1).is_empty()
