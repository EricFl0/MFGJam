extends Node2D

signal animal_fucking_explodes

var dragging := false
var mouse_offset := Vector2.ZERO
var mouse_inside := false

@export var stats: AnimalStats

var lifetime_enabled := true

@onready var timer: Timer = $Timer
@onready var sprite: Sprite2D = $Sprite2D
@onready var body: RigidBody2D = $RigidBody2D
@onready var explosionSFX: AudioStreamPlayer = $explosion
@onready var explosionGIF: AnimatedSprite2D = $RigidBody2D/explosionGif
@onready var sfx: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var collision: CollisionShape2D = $RigidBody2D/CollisionShape2D



var speed: float
const HITBOX_PADDING := 1.15

var in_house := false


func _ready() -> void:
	sprite.material = sprite.material.duplicate()
	
	self.scale = Vector2(stats.sizeScale, stats.sizeScale)
	speed = stats.speed
	sprite.texture = stats.texture
	sfx.stream = stats.sfx
	
	var used := sprite.texture.get_image().get_used_rect()
	var tex_size := sprite.texture.get_size()
	var rect := collision.shape.duplicate() as RectangleShape2D
	rect.size = Vector2(used.size) * sprite.scale * HITBOX_PADDING / collision.scale
	collision.shape = rect
	var used_center := Vector2(used.position) + Vector2(used.size) / 2.0
	collision.position = (used_center - tex_size / 2.0) * sprite.scale
	
	if lifetime_enabled:
		timer.start(stats.lifetime)
	
	var random_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	body.linear_velocity = random_dir * speed

func _physics_process(_delta: float) -> void:
	if dragging:
		body.collision_layer = 2
		body.collision_mask = 2
		body.gravity_scale = 0.0
		body.linear_velocity = Vector2.ZERO
		body.global_position = get_global_mouse_position() + mouse_offset
		if lifetime_enabled:
			timer.stop()
	else:
		if lifetime_enabled and not timer.is_stopped():
			timer.start(timer.time_left)
		if not in_house:
			body.collision_layer = 1
			body.collision_mask = 1
		if body.linear_velocity.length() < 10.0:
			body.linear_velocity = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() * speed
		else:
			body.linear_velocity = body.linear_velocity.normalized() * speed

	sprite.global_position = body.global_position

func _on_rigid_body_2d_mouse_shape_entered(_shape_idx: int) -> void:
	mouse_inside = true
	#print("inside")

func _on_rigid_body_2d_mouse_shape_exited(_shape_idx: int) -> void:
	mouse_inside = false
	#print("outside")

func _on_rigid_body_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if Global.currently_dragged == null:
			Global.currently_dragged = self
			mouse_offset = body.global_position - get_global_mouse_position()
			dragging = true
			get_viewport().set_input_as_handled()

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

func _input(event: InputEvent) -> void:
	if dragging and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		stop_dragging()

func stop_dragging() -> void:
	dragging = false
	if Global.currently_dragged == self:
		Global.currently_dragged = null
	if lifetime_enabled:
		timer.start()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if dragging:
			stop_dragging()

func _exit_tree() -> void:
	# Für den Fall, wenn Tier im Sammelpunkt ist
	if Global.currently_dragged == self:
		Global.currently_dragged = null

func _playSound() -> void:
	sfx.play()
