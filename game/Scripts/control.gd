extends Control

@export var stopwatch_label : Label

@export var dog_house : Node
@export var cat_house : Node
@export var mouse_house : Node
@export var horse_house : Node
@export var house_scene : PackedScene = preload("res://Scenes/sammelpunkt.tscn")

var new_house : Node
var house_stats: Array[HouseStats] = [
	preload("res://Resources/Houses/Dog_House.tres"),
	preload("res://Resources/Houses/Cat_House.tres"),
	preload("res://Resources/Houses/Mouse_House.tres"),
	preload("res://Resources/Houses/Horse_House.tres")
]

var stopwatch : Stopwatch
var dog_fallback_pos : Vector2
var cat_fallback_pos : Vector2
var mouse_fallback_pos : Vector2
var horse_fallback_pos : Vector2
var latest_pos : Vector2
var last_second: int = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stopwatch = get_tree().get_first_node_in_group("stopwatch")
	stopwatch_label.label_settings.font_color = Color.WHITE
	stopwatch_label.label_settings.font_size = 25
	stopwatch_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stopwatch_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER 
	await get_tree().process_frame
	stopwatch_label.pivot_offset = stopwatch_label.size / 2.0
	

	dog_house.dog_house_full_signal.connect(_on_house_full.bind("dog"))
	dog_fallback_pos = dog_house.position
			
	cat_house.cat_house_full_signal.connect(_on_house_full.bind("cat"))
	cat_fallback_pos = cat_house.position
		
	mouse_house.mouse_house_full_signal.connect(_on_house_full.bind("mouse"))
	mouse_fallback_pos = mouse_house.position
		
	horse_house.horse_house_full_signal.connect(_on_house_full.bind("horse"))
	horse_fallback_pos = horse_house.position




func _on_house_full(own_position: Vector2, animal_type: String) -> void:
	print("House is full! Signal received in control.gd")
	print(own_position)
	var fallback_position : Vector2
	var last_fallback_option : Vector2 = own_position
	var can_add_new_house := false
	var new_house_position := Vector2.ZERO
	var attempt_count := 0
	while !can_add_new_house and attempt_count < 10:
		new_house_position = Vector2(randf_range(200, 700), randf_range(200, 400))
		if is_house_position_free(new_house_position):
			can_add_new_house = true
		attempt_count += 1


	new_house = house_scene.instantiate()
	match animal_type:
		"dog":
			new_house.stats = house_stats[0]
			new_house.dog_house_full_signal.connect(_on_house_full.bind("dog"))
			fallback_position = dog_fallback_pos
		"cat":
			new_house.stats = house_stats[1]
			new_house.cat_house_full_signal.connect(_on_house_full.bind("cat"))
			fallback_position = cat_fallback_pos
		"mouse":
			new_house.stats = house_stats[2]
			new_house.mouse_house_full_signal.connect(_on_house_full.bind("mouse"))
			fallback_position = mouse_fallback_pos
		"horse":
			new_house.stats = house_stats[3]
			new_house.horse_house_full_signal.connect(_on_house_full.bind("horse"))
			fallback_position = horse_fallback_pos

	if attempt_count >= 10 and is_house_position_free(fallback_position):
		print("Could not find a free position for the new house after 10 attempts.")
		new_house_position = fallback_position
	elif attempt_count >= 10:
		new_house_position = last_fallback_option


	new_house.position = new_house_position
	get_tree().current_scene.add_child(new_house)

	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	update_stopwatch_label() 
	
func format_stopwatch_text(raw_text: String) -> String:
	var parts := raw_text.replace(".", ":").split(":")
	
	if parts.size() == 3:
		var minutes := int(parts[0])
		var seconds := int(parts[1])
		var ms_padded := parts[2].rpad(3, "0")
		var tenth := int(round(float(ms_padded) / 100.0))
		
		if tenth >= 10:
			tenth = 0
			seconds += 1
			if seconds >= 60:
				seconds = 0
				minutes += 1
		
		if minutes > 0:
			return "%d:%02d.%d" % [minutes, seconds, tenth]
		else:
			return "%d.%d" % [seconds, tenth]
			
	return raw_text

	
func update_stopwatch_label():
	stopwatch_label.text = format_stopwatch_text(stopwatch.time_to_string())
	var current_second: int = int(stopwatch.time)
	
	if current_second != last_second:
		last_second = current_second
		_animate_tick()
		
		
func _animate_tick() -> void:
	stopwatch_label.pivot_offset = stopwatch_label.size / 2.0
	var tween := create_tween()
	tween.tween_property(stopwatch_label, "scale", Vector2(1.2, 1.7), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(stopwatch_label, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func is_house_position_free(position: Vector2) -> bool:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(62, 62) 

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, position)
	query.collision_mask = 1 | 2
	query.collide_with_areas = true
	query.collide_with_bodies = true

	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
