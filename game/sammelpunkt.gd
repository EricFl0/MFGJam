extends Area2D


signal dog_house_full_signal
signal cat_house_full_signal
signal mouse_house_full_signal
signal horse_house_full_signal

@onready var animal_scene: PackedScene = preload("res://Scenes/animal.tscn")

@export var stats: HouseStats

var animal_stats: Array[AnimalStats] = []

@onready var house_picture: Sprite2D = $GehegeBild
@onready var space_label: Label = $CurrentSpaceLabel
var current_animal: String
var space_in_house: int = 0
var max_space_in_house: int
var full_house_bonus: int
var own_position := Vector2.ZERO
var animal_status: AnimalStats

const MAX_FILL = 0.35

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animal_stats = getAnimals()
	own_position = position
	scale = Vector2(0.2, 0.2)
	
	if stats:
		house_picture.texture = stats.house_picture
		current_animal = stats.current_animal
		max_space_in_house = stats.max_space_in_house
		space_label.text = str(space_in_house) + "/" + str(max_space_in_house)
		full_house_bonus = stats.full_house_bonus
		current_animal = stats.current_animal
	else:
		print("Stats resource is not assigned to the house.")




# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if space_in_house >= max_space_in_house:
		print("House is full!" + str(Global.score))
		Global.score += full_house_bonus
		print("Full house bonus added!" + str(Global.score))
		queue_free()
		match current_animal:
			"dog":
				dog_house_full_signal.emit(own_position)
			"cat":
				cat_house_full_signal.emit(own_position)
			"mouse":
				mouse_house_full_signal.emit(own_position)
			"horse":
				horse_house_full_signal.emit(own_position)
		

	if Global.currently_dragged != null and is_instance_valid(Global.currently_dragged):
		var dragged_animal = Global.currently_dragged
		var animal_body: RigidBody2D = dragged_animal.get_node("RigidBody2D")
		
		
		
		var area_shape: CollisionShape2D = $Sammelarea
		var shape_rect = area_shape.shape.get_rect()
		
		var global_rect = Rect2(
			area_shape.global_position + shape_rect.position * area_shape.global_scale,
			shape_rect.size * area_shape.global_scale
		)
		
		if global_rect.has_point(animal_body.global_position):
			collect_animal(dragged_animal)
	
func collect_animal(animal_node: Node2D) -> void:
	if not is_instance_valid(animal_node) or animal_node.is_queued_for_deletion():
		return

	if animal_node.stats.tag == current_animal:
		animal_status = animal_node.stats
		space_in_house += 1
		space_label.text = str(space_in_house) + "/" + str(max_space_in_house)
		print("Right Animal.")
		spawn_animal_without_mouse()
	else:
		Global.lives -= 1
		print("Wrong Animal.")

	if Global.currently_dragged == animal_node:
		Global.currently_dragged = null
	animal_node.queue_free()

func spawn_animal_without_mouse() -> void:
	Global.score += animal_status.points
	print(str(animal_status.points))

	var spawned_animal = animal_scene.instantiate()
	spawned_animal.position = Vector2.ZERO
	spawned_animal.stats = animal_status
	spawned_animal.lifetime_enabled = false
	spawned_animal.in_house = true
	
	
	
		
	var rigid_body = spawned_animal.get_node_or_null("RigidBody2D")
	if rigid_body:
		rigid_body.input_pickable = false
		rigid_body.collision_layer = 0
		rigid_body.collision_mask = 0
		rigid_body.set_collision_mask_value(4, true)

		
	var collision_shape = spawned_animal.get_node_or_null("RigidBody2D/CollisionShape2D")
	if collision_shape:
		collision_shape.disabled = true
		
		

	add_child.call_deferred(spawned_animal)
	
	await get_tree().process_frame
	spawned_animal.speed *= 0.3
	
	var area_shape: CollisionShape2D = $Sammelarea
	var box_size: Vector2 = area_shape.shape.get_rect().size * area_shape.global_scale
	var animal_size: Vector2 = collision_shape.shape.size * collision_shape.global_scale
	var factor = min(0.3, MAX_FILL * box_size.x / animal_size.x, MAX_FILL * box_size.y / animal_size.y)
		
	collision_shape.shape.size *= factor
	collision_shape.set_deferred("disabled", false)
		
func getAnimals() -> Array:
	var animals:Array[AnimalStats]
	var dir := "res://Resources/Animals/"
	for fileName in DirAccess.get_files_at(dir):
		if fileName.get_extension() == "tres":
			animals.append( load(dir.path_join(fileName)))
	return animals
