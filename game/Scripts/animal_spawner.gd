extends Node
@export var animal_scene: PackedScene
@export var animals: Array[Texture2D]

const dog_scene = preload("res://Scenes/dog.tscn")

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
	
	var dog = dog_scene.instantiate()
	dog.position = Vector2(randf_range(200, 700), 500)
	add_child(dog)
	dog.deform()

	

	pass # Replace with function body.
	
