extends Label

@export var CHARACTER_CONTROLLER: PlayerController


func _ready() -> void:
	update_text()
	
	CHARACTER_CONTROLLER.updated_dashes.connect(update_text)

func update_text() -> void:
	text = "Dashes: %d" % CHARACTER_CONTROLLER.dashes
