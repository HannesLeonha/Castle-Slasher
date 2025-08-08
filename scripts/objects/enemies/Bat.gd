extends CharacterBody3D

@onready var HEALTH_COMPONENT := $HealthComponent

func _ready() -> void:
	HEALTH_COMPONENT.is_dead.connect(_remove_bat)

func _remove_bat():
	queue_free()
