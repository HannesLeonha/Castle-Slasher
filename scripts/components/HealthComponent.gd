class_name HealthComponent extends Node

signal is_dead
signal health_changed(amount: float)

## Maximum health the component can have
@export var MAX_HEALTH: float = 100
## Health the player starts with (-1 = MAX_HEALTH)
@export var STARTING_HEALTH: float = -1
## Health which gets healed per second
@export var HEALTH_REGENERATION_PER_SECOND: float = 1

class LingeringDamage:
	var damagePerSecond: float
	var remainingSeconds: float
	
	func _init(dps: float, remainingSecs: float) -> void:
		damagePerSecond = dps
		remainingSeconds = remainingSecs

var health: float = MAX_HEALTH if STARTING_HEALTH < 0 else STARTING_HEALTH
var old_health: float = health
var dead: bool = false

var lingeringDamages: Array[LingeringDamage] = []
var lingeringHitboxes: Array[HitboxComponent] = []

func _process(delta: float) -> void:
	if not dead:
		health += HEALTH_REGENERATION_PER_SECOND * delta
		health -= _lingering_damage_per_second_sum() * delta
	
	_update_lingering_damage(delta)
	_check_health()

func take_damage(damage: float) -> void:
	if not dead:
		health -= damage
	
	_check_health()

func heal(amount: float) -> void:
	take_damage(-amount)

func _check_health():
	if health <= 0:
		health = 0
		
		if not dead:
			dead = true
			is_dead.emit()
	
	health = clampf(health, 0, MAX_HEALTH)
	
	if health != old_health:
		health_changed.emit(health - old_health)
		old_health = health

func _lingering_damage_per_second_sum() -> float:
	var dps: float = 0
	
	for lingeringDamage in lingeringDamages:
		dps += lingeringDamage.damagePerSecond
	
	for hitboxes in lingeringHitboxes:
		dps += hitboxes.DAMAGE_PER_SECOND
	
	return dps

func _update_lingering_damage(delta: float) -> void:
	for i in range(lingeringDamages.size()-1, -1, -1):
		lingeringDamages[i].remainingSeconds -= delta
		
		if lingeringDamages[i].remainingSeconds <= 0:
			lingeringDamages.remove_at(i)

func add_lingering_hitbox(hitbox: HitboxComponent) -> void:
	lingeringHitboxes.append(hitbox)

func remove_lingering_hitbox(hitbox: HitboxComponent) -> void:
	lingeringHitboxes.erase(hitbox)
	
	if hitbox.DAMAGE_LINGER_SECONDS > 0:
		lingeringDamages.append(LingeringDamage.new(hitbox.DAMAGE_PER_SECOND, hitbox.DAMAGE_LINGER_SECONDS))
