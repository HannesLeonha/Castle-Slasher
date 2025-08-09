extends Node3D

@export var ENEMY_LIST: Array[Node]

var open: bool = false
@onready var animationPlayer := $AnimationPlayer


func _process(delta: float) -> void:
	if open:
		return
	
	for enemy in ENEMY_LIST:
		if enemy:
			return
	
	_open_door()

func _open_door() -> void:
	open = true
	animationPlayer.play("open")
