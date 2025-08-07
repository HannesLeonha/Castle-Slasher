extends VBoxContainer

@export var SCENE: PackedScene

@onready var nameLabel: Label = $Name
@onready var levelButton: TextureButton = $LevelButton
@onready var timeLabel: Label = $Time

var scene: Node

func _ready() -> void:
	if not nameLabel or not levelButton or not timeLabel:
		printerr("Couldn't find one or more ui elements by name")
		return
	
	scene = SCENE.instantiate(PackedScene.GEN_EDIT_STATE_DISABLED)
	
	nameLabel.text = scene.name
	
	var file = FileAccess.open("user://times.dat", FileAccess.READ)
	
	if file:
		var content = file.get_as_text()
		var data = JSON.parse_string(content)
		
		if data and typeof(data) == TYPE_DICTIONARY:
			if data.has(scene.name):
				var time = data[scene.name]
				
				var minutes = floor(time/60)
				var seconds = (int)(floor(time))%60
				var milliseconds = (int)(floor(time*100))%100
	
				timeLabel.text = "Time: %02d:%02d.%02d" % [minutes, seconds, milliseconds]
	
	levelButton.pressed.connect(_pressed_level_button)

func _pressed_level_button() -> void:
	for child in get_tree().root.get_children():
		child.queue_free()
	
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
