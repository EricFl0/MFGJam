extends CanvasLayer

@onready var time_label: Label = $VBoxContainer/TimeLabel
@onready var restart_button: Button = $VBoxContainer/RestartButton

func _ready() -> void:
	hide()
	restart_button.pressed.connect(_on_restart_button_pressed)
	
func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func show_game_over() -> void:
	show()
	get_tree().paused = true
	
