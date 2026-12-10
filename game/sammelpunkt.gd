extends Area2D

signal house_full_signal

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
var own_position := Vector2.ZERO
var animal_status: AnimalStats


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	own_position = position
	
	if stats:
		house_picture.texture = stats.house_picture
		current_animal = stats.current_animal
		max_space_in_house = stats.max_space_in_house
		space_label.text =  str(space_in_house) + "/" + str(max_space_in_house)

	else:
		print("Stats resource is not assigned to the house.")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if current_animal == "dog":
		animal_status = animal_stats[0]
	elif current_animal == "cat":
		animal_status = animal_stats[1]
	elif current_animal == "mouse":
		animal_status = animal_stats[2]
	elif current_animal == "horse":
		animal_status = animal_stats[3]

	if space_in_house >= max_space_in_house:
		print("House is full!")
		house_full_signal.emit()
	


func _on_body_entered(body: Node2D) -> void:
	var parent_node = body.get_parent()
	var parent_stats = parent_node.stats
	if parent_stats.tag == current_animal:
		space_in_house += 1
		space_label.text =  str(space_in_house) + "/" + str(max_space_in_house)
		print("Right Animal.")
		spawn_animal_without_mouse()
	else:
		print("Wrong Animal.")

		
	if body is RigidBody2D:
		body.get_parent().queue_free()

func spawn_animal_without_mouse() -> void:
	
	Global.score += 1

	var spawned_animal = animal_scene.instantiate()
	spawned_animal.position = Vector2.ZERO
	spawned_animal.stats = animal_status
	var timer = spawned_animal.get_node("Timer")
	timer.stop()
		
	var rigid_body = spawned_animal.get_node_or_null("RigidBody2D")
	if rigid_body:
		rigid_body.input_pickable = false
		
	var collision_shape = spawned_animal.get_node_or_null("RigidBody2D/CollisionShape2D")
	if collision_shape:
		collision_shape.shape = collision_shape.shape.duplicate()
		collision_shape.shape.size *= 0.3

	add_child.call_deferred(spawned_animal)
