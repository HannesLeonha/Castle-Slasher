class_name HealthComponent extends Node

signal is_dead

@export var max_health: float = 100
@export var health_regeneration_per_second: float = 1

@onready var health: float = max_health
var dead: bool = false

func _process(delta: float) -> void:
	if not dead:
		health += health_regeneration_per_second * delta
	
	check_health()

func take_damage(damage: float) -> void:
	if not dead:
		health -= damage
	
	check_health()

func check_health():
	if health <= 0:
		health = 0
		
		if not dead:
			dead = true
			is_dead.emit()
	
	if health > max_health:
		health = max_health
