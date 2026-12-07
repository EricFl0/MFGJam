extends Node

const dog_scene = preload("res://Scenes/dog.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.start()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	print("times up")
	
	var dog = dog_scene.instantiate()
	dog.position = Vector2(randf_range(200, 700), 500)
	add_child(dog)
	dog.deform()

	

	pass # Replace with function body.
	
