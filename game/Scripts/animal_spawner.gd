extends Node
@export var animal_scene: PackedScene
@export var animals: Array[Texture2D]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	#print("times up")
	
	var new_animal = animal_scene.instantiate()
	var new_animal_texture = animals.pick_random()
	new_animal.position = Vector2(randf_range(200, 700), 500)
	#new_animal.tag = new_animal_texture.resource_path
	new_animal.speed = 100
	#new_animal.points = 50
	new_animal.get_node("Sprite2D").texture = new_animal_texture
	add_child(new_animal)
	new_animal.deform()
	
	pass # Replace with function body.
	
