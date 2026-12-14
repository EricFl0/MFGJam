extends Control

@export var info: SelectUpgrade

#@onready var field_1: NinePatchRect = $Panel/Field1
#@onready var field_2: NinePatchRect = $Panel/Field2
#@onready var field_3: NinePatchRect = $Panel/Field3

var upgradesInField = {}

const UPGRADE_STATS := ["speed", "lifetime", "spawnRate", "points", "sizeScale", "spawnable"]
static var base_values := {}

var upgrade_list_positive: Array[SelectUpgrade] = [

	
]

var upgrade_list_negative: Array[SelectUpgrade] = [

]


func _ready() -> void:
	_reset_animal_stats()
	$Panel/Field1/Button1.pressed.connect(_on_button_pressed.bind(1))
	$Panel/Field2/Button2.pressed.connect(_on_button_pressed.bind(2))
	$Panel/Field3/Button3.pressed.connect(_on_button_pressed.bind(3))
	
	upgrade_list_negative = getUpgrades("negative")
	upgrade_list_positive = getUpgrades("positive")
	
	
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
		var possible_negatives := upgrade_list_negative.filter(
			func(n: SelectUpgrade) -> bool: return not _conflicts(pos, n))
		if possible_negatives.is_empty():
			possible_negatives = upgrade_list_negative
		var neg: SelectUpgrade = possible_negatives.pick_random()
		
		field.find_child("PositiveField", true, false).text = pos.description
		field.find_child("NegativeField", true, false).text = neg.description
		
		upgradesInField[i] = {"pos" : pos, "neg" : neg}

func _conflicts(pos: SelectUpgrade, neg: SelectUpgrade) -> bool:
	if pos.affectedStat != neg.affectedStat:
		return false
	return pos.affect == neg.affect or pos.affect == "all" or neg.affect == "all"

func _reset_animal_stats() -> void:
	for animal in getAnimals():
		var key: String = animal.resource_path
		if not base_values.has(key):
			var snapshot := {}
			for stat in UPGRADE_STATS:
				snapshot[stat] = animal.get(stat)
			base_values[key] = snapshot
		else:
			for stat in UPGRADE_STATS:
				animal.set(stat, base_values[key][stat])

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
	
func getUpgrades(type: String) -> Array:
	var upgrades:Array[SelectUpgrade]
	var dir := "res://Resources/Upgrades/"
	for fileName in DirAccess.get_files_at(dir):
		if fileName.get_extension() == "tres":
			var upgrade = load(dir.path_join(fileName)) as SelectUpgrade
			if upgrade and upgrade.type == type:
				upgrades.append(upgrade)
	return upgrades
