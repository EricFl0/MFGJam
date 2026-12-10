extends Node2D

signal animal_fucking_explodes

var dragging := false
var mouse_offset := Vector2.ZERO
var mouse_inside := false

@export var stats: AnimalStats

@onready var timer: Timer = $Timer
@onready var sprite: Sprite2D = $Sprite2D
@onready var body: RigidBody2D = $RigidBody2D
@onready var explosionSFX: AudioStreamPlayer = $explosion
@onready var explosionGIF: AnimatedSprite2D = $RigidBody2D/explosionGif

var speed: float




func _ready() -> void:
	sprite.material = sprite.material.duplicate()
	
	self.scale = Vector2(stats.sizeScale, stats.sizeScale)
	speed = stats.speed
	sprite.texture = stats.texture
	#timer.wait_time = stats.lifetime
	timer.start(stats.lifetime)
	
	var random_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	body.linear_velocity = random_dir * speed

func _physics_process(_delta: float) -> void:
	if dragging:
		$RigidBody2D.collision_layer = 2
		$RigidBody2D.collision_mask = 2
		body.linear_velocity = Vector2.ZERO
		body.global_position = get_global_mouse_position() + mouse_offset
		timer.stop()
	else:
		$RigidBody2D.collision_layer = 1
		$RigidBody2D.collision_mask = 1
		if body.linear_velocity.length() < 10.0:
			body.linear_velocity = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * speed
		else:
			body.linear_velocity = body.linear_velocity.normalized() * speed

	# Sprite folgt dem RigidBody2D (falls Sprite2D nicht schon Kind vom RigidBody2D ist)
	sprite.global_position = body.global_position

func _on_rigid_body_2d_mouse_shape_entered(_shape_idx: int) -> void:
	mouse_inside = true
	#print("inside")

func _on_rigid_body_2d_mouse_shape_exited(_shape_idx: int) -> void:
	mouse_inside = false
	#print("outside")

func _on_rigid_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and mouse_inside:
			mouse_offset = body.global_position - get_global_mouse_position()
			dragging = true
		else:
			dragging = false

func deform() -> void:
	
	var duration = randf_range(0.5, 1.2)
	
	if(timer.time_left < 3):
		duration = 0.2
	
	var tween = get_tree().create_tween().bind_node(self).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).set_loops(1).set_parallel()
	
	tween.tween_property(sprite.material, "shader_parameter/deformation", Vector2(0.2, 0), duration)
	if(timer.time_left < 3):
		tween.tween_property(sprite, "self_modulate", Color.RED, duration)
	
	tween.chain().tween_property(sprite.material, "shader_parameter/deformation", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_SINE)
	if (timer.time_left < 3):
		tween.tween_property(sprite, "self_modulate", Color.WHITE, duration)
	#
	
	tween.chain().tween_property(sprite.material, "shader_parameter/deformation", Vector2(0, 0.2), duration)
	tween.chain().tween_property(sprite.material, "shader_parameter/deformation", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_SINE)
	await tween.finished
	
	deform()
	

	
	


func _on_timer_timeout() -> void:
	explosionSFX.play()
	animal_fucking_explodes.emit()
	explosionGIF.visible = true
	sprite.visible = false
	explosionGIF.play()
	Global.lives = Global.lives - 1


func _on_explosion_gif_animation_finished() -> void:
	print("-1 life")
	queue_free()
	
func get_timer() -> Timer:
	return timer #god i wish this worked
