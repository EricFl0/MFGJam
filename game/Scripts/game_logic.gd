extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	#every minute / % seconds there should be an upgrade that changes the speed or timer
	pass


func _animal_fucking_explodes() -> void:
	var explosion = $explosion
	explosion.play()
