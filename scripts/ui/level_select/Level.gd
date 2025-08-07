extends VBoxContainer

@export var NAME: String
@export var SCENE: PackedScene

@onready var nameLabel: Label = $Name
@onready var levelButton: TextureButton = $LevelButton
@onready var timeLabel: Label = $Time

func _ready() -> void:
	if not nameLabel or not levelButton or not timeLabel:
		printerr("Couldn't find one or more ui elements by name")
		return
	
	nameLabel.text = NAME
	levelButton.pressed.connect(_pressed_level_button)

func _pressed_level_button() -> void:
	get_tree().change_scene_to_packed(SCENE)
