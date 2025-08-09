extends Area3D


func _on_body_entered(body: Node3D) -> void:
	if not body is PlayerController:
		return
	
	var playerController: PlayerController = body
	
	var file = FileAccess.open("user://times.dat", FileAccess.READ)
	var scene = get_tree().current_scene
	var update_time: bool = true
	var data: Variant = null
	
	if file:
		var content = file.get_as_text()
		data = JSON.parse_string(content)
		
		if data and typeof(data) == TYPE_DICTIONARY:
			if data.has(scene.name):
				var time = data[scene.name]
				
				if time < playerController.get_node("%Timer").time:
					update_time = false
	
	if update_time:
		if not data or (data and typeof(data) != TYPE_DICTIONARY):
			data = {}
		
		data[scene.name] = playerController.get_node("%Timer").time
		
		var json_string = JSON.stringify(data)
		file = FileAccess.open("user://times.dat", FileAccess.WRITE)
		
		if file:
			file.store_string(json_string)
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/menu/LevelSelect.tscn")
