extends Control

@export var stopwatch_label : Label

@export var current_house : Node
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

	if current_house:
		current_house.house_full_signal.connect(_on_house_full)
	else:
		print("Current house node is not assigned.")

func _on_house_full() -> void:
	print("House is full! Signal received in control.gd")
	current_house.queue_free()
	new_house = house_scene.instantiate()
	new_house.stats = house_stats.pick_random()
	new_house.position = Vector2(randf_range(200, 700), randf_range(200, 400))
	new_house.house_full_signal.connect(_on_house_full)
	new_house.scale = Vector2(0.3, 0.3)
	current_house = new_house
	get_tree().current_scene.add_child(current_house)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	update_stopwatch_label() 
	
func update_stopwatch_label():
	stopwatch_label.text = stopwatch.time_to_string()
