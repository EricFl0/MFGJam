extends Area2D

@export var breite: float = 500.0
@export var hoehe: float = 500.0

var tex_size := Vector2.ZERO
var own_position := Vector2.ZERO
var offset := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var shape = $Sammelarea.shape as RectangleShape2D
	if shape:
		shape = shape.duplicate()
		shape.size = Vector2(breite, hoehe)
		$Sammelarea.shape = shape
		tex_size = $GehegeBild.texture.get_size()
		$GehegeBild.scale = Vector2(breite / tex_size.x, hoehe / tex_size.y)
	
	var shape2 = $Abbouncer/CollisionShape2D.shape as RectangleShape2D
	if shape2:
		shape2 = shape2.duplicate()
		shape2.size = Vector2(breite + 20.0, hoehe + 20.0)
		$Abbouncer/CollisionShape2D.shape = shape2
	
	
	own_position = position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body is RigidBody2D:
		print("Body entered: ", body.name)
		# Physik & Bewegung des RigidBody2D sauber stoppen
		body.set_deferred("freeze", true)
		body.set_deferred("linear_velocity", Vector2.ZERO)
		body.set_deferred("global_position", global_position + Vector2(0, offset))
		
		# Eingaben und weitere Kollisionen deaktivieren
		body.set_physics_process(false)
		body.set_deferred("input_pickable", false)
		body.set_deferred("collision_layer", 0)
		body.set_deferred("collision_mask", 0)
		
		offset += 10
