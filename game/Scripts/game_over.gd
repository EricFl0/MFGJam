extends CanvasLayer

@onready var time_label: Label = $VBoxContainer/TimeLabel
@onready var restart_button: Button = $VBoxContainer/RestartButton
@onready var background_audio: AudioStreamPlayer = $"../AudioStreamPlayer"

var game_over_active := false

func _ready() -> void:
	hide()
	restart_button.pressed.connect(_on_restart_button_pressed)

func _process(delta: float) -> void:
	if game_over_active:
		background_audio.pitch_scale = move_toward(background_audio.pitch_scale, 0.01, delta * 0.6)
	
func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	Global.lives = 3
	Global.score = 0
	Engine.time_scale = 1.0
	hide()
	get_tree().reload_current_scene()

func show_game_over() -> void:
	show()
	game_over_active = true
	get_tree().paused = true
	
