extends StaticBody2D

@export var sender_node: Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if sender_node:
		sender_node.signal("house_full_signal").connect(_on_house_full_signal)
	else:
		print("Sender node is not assigned.")

func _on_house_full_signal() -> void:
	print("House is full signal received.")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass # Replace with function body.
