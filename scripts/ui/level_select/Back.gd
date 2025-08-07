extends Button

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_pressed()

func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/Main.tscn")
