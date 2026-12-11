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

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stopwatch = get_tree().get_first_node_in_group("stopwatch")

	dog_house.dog_house_full_signal.connect(_on_house_full.bind("dog"))
			
	cat_house.cat_house_full_signal.connect(_on_house_full.bind("cat"))
		
	mouse_house.mouse_house_full_signal.connect(_on_house_full.bind("mouse"))
		
	horse_house.horse_house_full_signal.connect(_on_house_full.bind("horse"))



func _on_house_full(animal_type: String) -> void:
	print("House is full! Signal received in control.gd")
	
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
		"cat":
			new_house.stats = house_stats[1]
			new_house.cat_house_full_signal.connect(_on_house_full.bind("cat"))
		"mouse":
			new_house.stats = house_stats[2]
			new_house.mouse_house_full_signal.connect(_on_house_full.bind("mouse"))
		"horse":
			new_house.stats = house_stats[3]
			new_house.horse_house_full_signal.connect(_on_house_full.bind("horse"))
	
	new_house.position = new_house_position
	get_tree().current_scene.add_child(new_house)

	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	update_stopwatch_label() 
	
func update_stopwatch_label():
	stopwatch_label.text = stopwatch.time_to_string()


func is_house_position_free(position: Vector2) -> bool:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(160, 160) # an die aktuelle Hausgröße anpassen

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, position)
	query.collision_mask = 1 | 2
	query.collide_with_areas = true
	query.collide_with_bodies = true

	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
