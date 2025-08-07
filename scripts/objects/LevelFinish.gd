extends Area3D


func _on_body_entered(body: Node3D) -> void:
	if not body is PlayerController:
		return
	
	var playerController: PlayerController = body
	
	print(playerController.velocity)
