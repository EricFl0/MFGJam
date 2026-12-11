extends Node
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
	get_tree().root.add_child(spawned_animal)
	spawned_animal.position = Vector2(randf_range(200, 700), 500)
	spawned_animal.deform()
	spawned_animal._playSound()
