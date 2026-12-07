extends Node2D

var dragging := false
var mouse_offset := Vector2.ZERO
var mouse_inside := false


@export var speed : int = 200
@export var animal_picture: Texture	


@onready var sprite = $Sprite2D

func _ready() -> void:
	sprite.material = sprite.material.duplicate()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if dragging:
		position = get_global_mouse_position() + mouse_offset
	else:
		position = position+ Vector2.UP
	
	

	



func _on_rigid_body_2d_mouse_shape_entered(_shape_idx: int) -> void:
	mouse_inside = true
	
	print("inside")


func _on_rigid_body_2d_mouse_shape_exited(_shape_idx: int) -> void:
	mouse_inside = false
	print("outside")


func _on_rigid_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and mouse_inside:
			mouse_offset = position - get_global_mouse_position()
			dragging = true
		else:
			dragging = false
			



func deform():

	var duration = randf_range(0.5, 1.2)
	var tween = get_tree().create_tween().bind_node(self).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).set_loops()
	tween.tween_property(sprite.material, "shader_parameter/deformation", Vector2(0.2, 0), duration);
	tween.tween_property(sprite.material, "shader_parameter/deformation", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_SINE) 
	tween.tween_property(sprite.material, "shader_parameter/deformation", Vector2(0, 0.2), duration); 
	tween.tween_property(sprite.material, "shader_parameter/deformation", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_SINE) 
