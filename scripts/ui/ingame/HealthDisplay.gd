extends ProgressBar

@export var HEALTH_COMPONENT: HealthComponent


func _ready() -> void:
	max_value = HEALTH_COMPONENT.MAX_HEALTH
	
	update_display(0)
	HEALTH_COMPONENT.health_changed.connect(update_display)

func update_display(amount: float) -> void:
	value = HEALTH_COMPONENT.health
