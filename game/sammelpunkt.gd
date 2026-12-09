extends Area2D

@onready var animal_scene: PackedScene = preload("res://Scenes/animal.tscn")

var own_position := Vector2.ZERO
var new_dog_count := 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	own_position = position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.get_parent().name == "Dog":
		spawn_dog_without_mouse()
		
	if body is RigidBody2D:
		print("Body entered: ", body.name)
		print("Animal Name:", body.get_parent().name)
		# Physik & Bewegung des RigidBody2D sauber stoppen
		body.get_parent().queue_free()

func spawn_dog_without_mouse() -> void:
	
	Global.score += 1
	
	if new_dog_count <= 10:
		new_dog_count += 1
		var new_dog = animal_scene.instantiate()
	

		new_dog.position = Vector2.ZERO 
		new_dog.speed = 20
		var timer = new_dog.get_node("Timer")
		timer.stop()
		
		var rigid_body = new_dog.get_node_or_null("RigidBody2D")
		if rigid_body:
			rigid_body.input_pickable = false
		
		var collision_shape = new_dog.get_node_or_null("RigidBody2D/CollisionShape2D")
		if collision_shape:
			collision_shape.shape = collision_shape.shape.duplicate()
			collision_shape.shape.size *= 0.3

		add_child.call_deferred(new_dog)
		
	else:
		print("Max dog count reached. Cannot spawn more dogs.")
