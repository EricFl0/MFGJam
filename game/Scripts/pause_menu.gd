extends CanvasLayer

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton

func _ready() -> void:
	print("PauseMenu ready")
	hide()
	resume_button.pressed.connect(resume)
	
func pause() -> void:
	show()
	get_tree().paused = true
	resume_button.grab_focus()
		
func resume() -> void:
	hide()
	get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if visible:
			resume()
		elif not get_tree().paused:
			pause()
		get_viewport().set_input_as_handled()
