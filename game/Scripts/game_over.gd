extends CanvasLayer

const SAVE_PATH := "user://highscore.cfg"

@onready var score_label: Label = $CenterContainer/Content/PanelContainer/GridContainer/ScoreValue
@onready var highscore_label: Label = $CenterContainer/Content/PanelContainer/GridContainer/HighscoreValue
@onready var time_label: Label = $CenterContainer/Content/PanelContainer/GridContainer/TimeValue
@onready var new_highscore_label: Label = $CenterContainer/Content/NewHighscoreLabel
@onready var restart_button: Button = $CenterContainer/Content/Buttons/RestartButton
@onready var menu_button: Button = $CenterContainer/Content/Buttons/MenuButton
@onready var background_audio: AudioStreamPlayer = $"../AudioStreamPlayer"


var game_over_active := false

func _ready() -> void:
	hide()
	new_highscore_label.hide()
	restart_button.pressed.connect(_on_restart_button_pressed)
	menu_button.pressed.connect(_on_menu_button_pressed)
	
func _process(delta: float) -> void:
	if game_over_active:
		background_audio.pitch_scale = move_toward(background_audio.pitch_scale, 0.01, delta * 0.6)

func show_game_over() -> void:
	if game_over_active:
		return
	game_over_active = true
	
	var stopwatch: Stopwatch = get_tree().get_first_node_in_group("stopwatch")
	if stopwatch:
		stopwatch.stopped = true
		time_label.text = stopwatch.time_to_string()

	score_label.text = str(int(Global.score))
	var highscore := _load_highscore()
	if Global.score > highscore:
		highscore = int(Global.score)
		_save_highscore(highscore)
		new_highscore_label.show()
	highscore_label.text = str(highscore)
	
	show()
	get_tree().paused = true
	restart_button.grab_focus()

func _load_highscore() -> int:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return 0
	return int(config.get_value("stats", "highscore", 0))

func _save_highscore(value: int) -> void:
	var config := ConfigFile.new()
	config.set_value("stats", "highscore", value)
	config.save(SAVE_PATH)
	
func _reset_game_state() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	Global.lives = 3
	Global.score = 0
	Global.round = 1
	Global.currently_dragged = null
	
func _on_restart_button_pressed() -> void:
	_reset_game_state()
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	_reset_game_state()
	get_tree().change_scene_to_file("res://Scenes/TitleScreen.tscn")
