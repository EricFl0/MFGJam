extends Node
@export var animal_scene: PackedScene = preload("res://Scenes/animal.tscn")
@export var animals: Array[Texture2D]




#put this in the spawner script
var animal_stats: Array[AnimalStats] = [
	preload("res://Resources/Dog1.tres")
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	#print("times up")
	
	#var new_animal = animal_scene.instantiate()
	#new_animal.position = Vector2(randf_range(200, 700), 500)
	#new_animal.get_node("Sprite2D").texture = animals.pick_random()
	#add_child(new_animal)
	#new_animal.deform()
	
	spawn_animal(animal_stats.pick_random())
	#var animal = animal_scene.instantiate()


func spawn_animal(stats: AnimalStats):
	var spawned_animal = animal_scene.instantiate()
	spawned_animal.stats = stats
	get_tree().root.add_child(spawned_animal)
	spawned_animal.position = Vector2(randf_range(200, 700), 500)
	spawned_animal.deform()
