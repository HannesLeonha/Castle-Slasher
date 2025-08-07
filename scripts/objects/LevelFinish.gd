extends Area3D


func _on_body_entered(body: Node3D) -> void:
	if not body is PlayerController:
		return
	
	var playerController: PlayerController = body
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menu/LevelSelect.tscn")
