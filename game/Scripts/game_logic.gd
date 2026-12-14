extends Node

const MAX_MUSIC_PITCH_SCALE := 1.3

@onready var background_audio: AudioStreamPlayer = $"../AudioStreamPlayer"

@onready var dog_house = $"../Sammelpunkte/Hundehütte"
@onready var cat_house = $"../Sammelpunkte/Katzenhütte"
@onready var mouse_house = $"../Sammelpunkte/Mauseloch"
@onready var horse_house = $"../Sammelpunkte/Pferdestall"
var gameover : bool = false

var horsebool : bool = false
var mousebool : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.start(Global.roundTime)
	mouse_house.visible = false
	mouse_house.process_mode = Node.PROCESS_MODE_DISABLED
	horse_house.visible = false
	horse_house.process_mode = Node.PROCESS_MODE_DISABLED
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Global.lives < 1 and !gameover:
		print("Game over!!")
		gameover = true
		$"../Game Over".show_game_over()
		print(Global.score)

func _on_timer_timeout() -> void: 
	Global.round += 1
	
	if Global.lives < 3:
		Global.lives += 1
	
	print("Wave %d" % Global.round)
	print("wait for signal to continue, upgrade time")
	if Global.currently_dragged != null and is_instance_valid(Global.currently_dragged):
		Global.currently_dragged.stop_dragging()
	get_tree().paused = true
	
	if Global.round > 3 and !mousebool:
		mousebool = true
		mouse_house.visible = true
		mouse_house.process_mode = Node.PROCESS_MODE_INHERIT
		for animal in getAnimals():
			if animal.tag == "mouse":
				animal.spawnable = true
			
	
	if Global.round > 6 and !horsebool:
		horsebool = true
		horse_house.visible = true
		horse_house.process_mode = Node.PROCESS_MODE_INHERIT
		for animal in getAnimals():
			if animal.tag == "horse":
				animal.spawnable = true
	
	var upgradeScreen = 	$"../CanvasLayer/Upgrade"
	
	upgradeScreen.visible = true
	await GlobalSignals.finished_Upgrade
	get_tree().paused = false
	#$Timer.start(Global.roundTime)
	Engine.time_scale += 0.05
	background_audio.pitch_scale = minf(background_audio.pitch_scale + 0.02, MAX_MUSIC_PITCH_SCALE)
	pass


func _animal_fucking_explodes() -> void:
	var explosion = $explosion
	explosion.play()
	
func handleUpgrades() -> void:
	pass
	
func getAnimals() -> Array:
	var animals:Array[AnimalStats]
	var dir := "res://Resources/Animals/"
	for fileName in DirAccess.get_files_at(dir):
		if fileName.get_extension() == "tres":
			animals.append( load(dir.path_join(fileName)))
	return animals
