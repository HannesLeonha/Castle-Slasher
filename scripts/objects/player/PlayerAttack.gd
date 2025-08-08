class_name PlayerAttack extends Node

#INFO The faster I go, the jankier the project gets. My code begins to deteriorate while my mind starts to crumble... this is going well

@export var ANIMATION_PLAYER: AnimationPlayer
@export_range(0.1, 1) var COMBO_TIME: float = 0.1

var attacks := ["swing_down_right", "swing_left", "swing_up_right"]
var currentCombo := 0

func _ready() -> void:
	ANIMATION_PLAYER.current_animation_changed.connect(_animation_changed)

func _animation_changed(name) -> void:
	if attacks.has(name):
		if name != attacks[attacks.size()-1]:
			currentCombo += 1
			_reset_combo(currentCombo)
		else:
			currentCombo = 0

func _reset_combo(combo: int) -> void:
	await get_tree().create_timer(COMBO_TIME + 0.2).timeout
	
	if currentCombo == combo:
		currentCombo = 0

func _unhandled_input(event: InputEvent) -> void:
	if ANIMATION_PLAYER.current_animation and not ANIMATION_PLAYER.current_animation == "RESET":
		return
	
	_try_attack(event)
	_try_parry(event)

func _try_attack(event: InputEvent):
	if event.is_action_pressed("player_attack"):
		ANIMATION_PLAYER.play(attacks[currentCombo])
		ANIMATION_PLAYER.queue("RESET")

func _try_parry(event: InputEvent):
	if event.is_action_pressed("player_parry"):
		ANIMATION_PLAYER.play("parry")
		ANIMATION_PLAYER.queue("RESET")
