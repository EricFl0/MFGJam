extends RigidBody2D

var dragging := false
var mouse_offset := Vector2.ZERO
var mouse_inside := false

@export var speed: float = 200.0
@export var animal_picture: Sprite2D

func _ready() -> void:
	# Startet mit Bewegung nach oben; ab hier übernimmt die Physik das Abprallen
	linear_velocity = Vector2.UP * speed

func _physics_process(_delta: float) -> void:
	if dragging:
		collision_layer = 1
		collision_mask = 1
		var ziel = get_global_mouse_position() + mouse_offset
		linear_velocity = (ziel - global_position) * 20.0
	else:
		collision_layer = 2
		collision_mask = 2

func _on_mouse_shape_entered(_shape_idx: int) -> void:
	mouse_inside = true

func _on_mouse_shape_exited(_shape_idx: int) -> void:
	mouse_inside = false

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and mouse_inside:
			mouse_offset = global_position - get_global_mouse_position()
			dragging = true
		elif not event.pressed:
			dragging = false
			linear_velocity = Vector2.UP * speed