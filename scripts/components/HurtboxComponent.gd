class_name HurtboxComponent extends Area3D

#TODO When monitoring changes the areas get enetered again, which stacks lingering damage

@export var HEALTH_COMPONENT: HealthComponent

func _ready() -> void:
	area_entered.connect(_entered_area)
	area_exited.connect(_left_area)

func _entered_area(area: Area3D) -> void:
	if not area is HitboxComponent:
		return
	
	var hitbox: HitboxComponent = area
	
	HEALTH_COMPONENT.take_damage(hitbox.DAMAGE)
	
	if hitbox.DAMAGE_PER_SECOND >= 0:
		HEALTH_COMPONENT.add_lingering_hitbox(hitbox)

func _left_area(area: Area3D) -> void:
	if not area is HitboxComponent:
		return
	
	var hitbox: HitboxComponent = area
	
	if hitbox.DAMAGE_PER_SECOND >= 0:
		HEALTH_COMPONENT.remove_lingering_hitbox(hitbox)
