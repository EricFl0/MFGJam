extends Control

@export var info: SelectUpgrade

#@onready var field_1: NinePatchRect = $Panel/Field1
#@onready var field_2: NinePatchRect = $Panel/Field2
#@onready var field_3: NinePatchRect = $Panel/Field3

var upgradesInField = {}


var upgrade_list_positive: Array[SelectUpgrade] = [
	preload("res://Resources/Upgrades/SpeedDownUpgrade.tres"),
	preload("res://Resources/Upgrades/DecreasesSpawnChanceDogs.tres"),
	preload("res://Resources/Upgrades/IncreasePointsUpgradeDog.tres"),
	preload("res://Resources/Upgrades/IncreaseSizeUpgradeDog.tres"),
	preload("res://Resources/Upgrades/IncreaseSpawnChanceDog.tres"),
	preload("res://Resources/Upgrades/LifetimeUpgradeDog.tres"),
	preload("res://Resources/Upgrades/SpeedDownUpgradeDog.tres")
	
	
]

var upgrade_list_negative: Array[SelectUpgrade] = [
	preload("res://Resources/Upgrades/SpeedUpUpgrade.tres"),
	preload("res://Resources/Upgrades/DecreasePointsUpgradeDog.tres"),
	preload("res://Resources/Upgrades/DecreaseSizeUpgradeDog.tres"),
	preload("res://Resources/Upgrades/DecreasesSpawnChanceDogs.tres"),
	preload("res://Resources/Upgrades/IncreaseSpawnChanceDog.tres"),
	preload("res://Resources/Upgrades/LifetimeDowngradeDog.tres"),
	preload("res://Resources/Upgrades/SpeedUpUpgradeDog.tres")

	
]


func _ready() -> void:
	$Panel/Field1/Button1.pressed.connect(_on_button_pressed.bind(1))
	$Panel/Field2/Button2.pressed.connect(_on_button_pressed.bind(2))
	$Panel/Field3/Button3.pressed.connect(_on_button_pressed.bind(3))
	_change_fields()

func _on_button_pressed(field_nr: int) -> void:
	
	var chosen = upgradesInField[field_nr]
	apply_effect(chosen.pos)
	apply_effect(chosen.neg)
	GlobalSignals.finished_Upgrade.emit()
	
	
	visible = false
	_change_fields()
	



func _change_fields() -> void:
	upgradesInField.clear()
	
	for i in range(1, 4):
		var field := get_node("Panel/Field%d" % i)
		var pos: SelectUpgrade = upgrade_list_positive.pick_random()
		var neg: SelectUpgrade = upgrade_list_negative.pick_random()
		
		field.find_child("PositiveField", true, false).text = pos.description
		field.find_child("NegativeField", true, false).text = neg.description
		
		upgradesInField[i] = {"pos" : pos, "neg" : neg}

func apply_effect(upgrade: SelectUpgrade) -> void:
	
	for animal in getAnimals():
		if upgrade.affect == animal.tag or upgrade.affect == "all":
			
			if upgrade.affectedStat in animal: #change to "if speed" if we want other things othe than %
				
				var current = animal.get(upgrade.affectedStat)
				animal.set(upgrade.affectedStat, current * upgrade.value)
			else:
				print("wrong property?")
	
	pass
	

func getAnimals() -> Array:
	var animals:Array[AnimalStats]
	var dir := "res://Resources/Animals/"
	for fileName in DirAccess.get_files_at(dir):
		if fileName.get_extension() == "tres":
			animals.append( load(dir.path_join(fileName)))
	return animals
