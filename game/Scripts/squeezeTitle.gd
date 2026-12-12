extends Label

func _ready() -> void:
	await get_tree().process_frame
	start_squeeze_loop()

func start_squeeze_loop() -> void:
	pivot_offset = size / 2.0

	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "scale", Vector2(1.12, 0.88), 0.45)
	tween.tween_property(self, "scale", Vector2(0.90, 1.12), 0.45)
	tween.tween_property(self, "scale", Vector2.ONE, 0.35)
