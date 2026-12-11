extends Area2D


signal dog_house_full_signal
signal cat_house_full_signal
signal mouse_house_full_signal
signal horse_house_full_signal

@onready var animal_scene: PackedScene = preload("res://Scenes/animal.tscn")

@export var stats: HouseStats

var animal_stats: Array[AnimalStats] = [
	preload("res://Resources/Animals/Dog1.tres"),
	preload("res://Resources/Animals/Cat1.tres"),
	preload("res://Resources/Animals/Mouse1.tres"),
	preload("res://Resources/Animals/Horse1.tres")
]

@onready var house_picture: Sprite2D = $GehegeBild
@onready var space_label: Label = $CurrentSpaceLabel
var current_animal: String
var space_in_house: float = 0.0
var max_space_in_house: float
var full_house_bonus: int
var own_position := Vector2.ZERO
var animal_status: AnimalStats


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	own_position = position
	scale = Vector2(0.2, 0.2)
	
	if stats:
		house_picture.texture = stats.house_picture
		current_animal = stats.current_animal
		max_space_in_house = stats.max_space_in_house
		space_label.text = str(space_in_house) + "/" + str(max_space_in_house)
		full_house_bonus = stats.full_house_bonus
		match current_animal:
			"dog":
				animal_status = animal_stats[0]
			"cat":
				animal_status = animal_stats[1]
			"mouse":
				animal_status = animal_stats[2]
			"horse":
				animal_status = animal_stats[3]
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
				dog_house_full_signal.emit()
			"cat":
				cat_house_full_signal.emit()
			"mouse":
				mouse_house_full_signal.emit()
			"horse":
				horse_house_full_signal.emit()
		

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
		space_in_house += 1
		space_label.text = str(space_in_house) + "/" + str(max_space_in_house)
		print("Right Animal.")
		spawn_animal_without_mouse()
	else:
		print("Wrong Animal.")

	if Global.currently_dragged == animal_node:
		Global.currently_dragged = null
	animal_node.queue_free()

func _on_body_entered(body: Node2D) -> void:
	if not (body is RigidBody2D):
		return
		
	var parent_node = body.get_parent()
	if not parent_node or not ("stats" in parent_node) or parent_node.is_queued_for_deletion():
		return

	var parent_stats = parent_node.stats
	if parent_stats.tag == current_animal:
		space_in_house += 1
		space_label.text = str(space_in_house) + "/" + str(max_space_in_house)
		print("Right Animal.")
		spawn_animal_without_mouse()
	else:
		print("Wrong Animal.")

	parent_node.queue_free()

func spawn_animal_without_mouse() -> void:
	Global.score += 1

	var spawned_animal = animal_scene.instantiate()
	spawned_animal.position = Vector2.ZERO
	spawned_animal.stats = animal_status
	
	var timer = spawned_animal.get_node_or_null("Timer")
	if timer:
		timer.stop()
		
	var rigid_body = spawned_animal.get_node_or_null("RigidBody2D")
	if rigid_body:
		rigid_body.input_pickable = false
		
	var collision_shape = spawned_animal.get_node_or_null("RigidBody2D/CollisionShape2D")
	if collision_shape:
		collision_shape.shape = collision_shape.shape.duplicate()
		collision_shape.shape.size *= 0.3

	add_child.call_deferred(spawned_animal)
