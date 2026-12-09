extends Control

@export var info: SelectUpgrade

@onready var field_1: NinePatchRect = $Field1
@onready var field_2: NinePatchRect = $Field2
@onready var field_3: NinePatchRect = $Field3


var upgrade_list_positive: Array[SelectUpgrade] = [
	preload("res://Resources/Upgrades/SpeedDownUpgrade.tres")
	
	
]

var upgrade_list_negative: Array[SelectUpgrade] = [
	preload("res://Resources/Upgrades/SpeedUpUpgrade.tres")
	
]


func _ready() -> void:
	$Panel/Field1/Button1.pressed.connect(_on_button_pressed.bind(1))
	$Panel/Field2/Button2.pressed.connect(_on_button_pressed.bind(2))
	$Panel/Field3/Button3.pressed.connect(_on_button_pressed.bind(3))


func _on_button_pressed(btn_name: int) -> void:
	
	print(btn_name)
	
	_change_fields()
	
	



func _change_fields() -> void:
	
	for posField in find_children("*", "PositiveField", true, true):
		posField.text = "yeah"
