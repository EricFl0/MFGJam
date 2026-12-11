extends Node


var gameover : bool = false

var round : int = 1
var horsebool : bool = false
var mousebool : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.wait_time = Global.roundTime
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Global.lives < 1 and !gameover:
		print("Game over!!")
		gameover = true
		$"../Game Over".visible = true
		print(Global.score)
		if $"../AudioStreamPlayer".pitch_scale > 0.01:
			$"../AudioStreamPlayer".pitch_scale -= 0.01
		if Engine.time_scale > 0:
			Engine.time_scale -= 0.01
			#add game over screen with bool ig

func _on_timer_timeout() -> void: 
	round += 1
	print("Wave %d" % round)
	print("wait for signal to continue, upgrade time")
	get_tree().paused = true
	
	if round > 3:
		mousebool = true
		for animal in getAnimals():
			if animal.tag == "mouse":
				animal.spawnable = true
			
	
	if round > 6:
		for animal in getAnimals():
			if animal.tag == "horse":
				animal.spawnable = true
	
	var upgradeScreen = 	$"../CanvasLayer/Upgrade"
	
	upgradeScreen.visible = true
	await GlobalSignals.finished_Upgrade
	get_tree().paused = false
	#$Timer.start(Global.roundTime)
	Engine.time_scale += 0.05
	$"../AudioStreamPlayer".pitch_scale += 0.05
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
