extends Node2D

var pointing_mouse = load("res://assets/pointing-hand_32.png")
var grabbing_mouse = load("res://assets/grabbing-hand_64.png")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_custom_mouse_cursor(pointing_mouse)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			Input.set_custom_mouse_cursor(grabbing_mouse)
		else:
			Input.set_custom_mouse_cursor(pointing_mouse)
