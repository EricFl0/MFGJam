extends Node

const MAX_MUSIC_PITCH_SCALE := 1.3

@onready var background_audio: AudioStreamPlayer = $"../AudioStreamPlayer"

var gameover : bool = false



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Timer.wait_time = Global.roundTime
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Global.lives < 1 and !gameover:
		print("Game over!!")
		gameover = true
		$"../Game Over".show_game_over()
		print(Global.score)

func _on_timer_timeout() -> void: 
	
	print("wait for signal to continue, upgrade time")
	get_tree().paused = true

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
	
