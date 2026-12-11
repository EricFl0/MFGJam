
extends Node2D

@export var tree_scene: PackedScene
@export var stone_scene: PackedScene

@export var tree_count: int = 15
@export var stone_count: int = 20

@export var spawn_area: Rect2 = Rect2(-500, -300, 1000, 600)

@export var min_distance: float = 80.0

var rng = RandomNumberGenerator.new()

var placed_positions: Array[Vector2] = []


func _ready():
    rng.randomize()
    spawn_environment()


func spawn_environment():
    for i in range(tree_count):
        spawn_object(tree_scene)
    for i in range(stone_count):
        spawn_object(stone_scene)


func spawn_object(object_scene: PackedScene):
    if object_scene == null:
        push_warning("Eine Objekt-Szene wurde nicht zugewiesen!")
        return

    for attempt in range(100):

        var spawn_position = Vector2(
            rng.randf_range(spawn_area.position.x, spawn_area.end.x),
            rng.randf_range(spawn_area.position.y, spawn_area.end.y)
        )

        var valid_position = true

        for existing_position in placed_positions:
            if spawn_position.distance_to(existing_position) < min_distance:
                valid_position = false
                break

        if valid_position:
            var new_object = object_scene.instantiate()
            add_child(new_object)

            new_object.position = spawn_position
            placed_positions.append(spawn_position)
            return
