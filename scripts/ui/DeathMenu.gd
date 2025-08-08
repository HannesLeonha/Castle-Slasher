extends Control

@export var PLAYER_CONTROLLER: PlayerController
@export var PAUSE_MENU: Control


func _ready() -> void:
	_visibility(false)
	PLAYER_CONTROLLER.get_node("%HealthComponent").is_dead.connect(_player_died)

func _player_died() -> void:
	_visibility(true)
	PAUSE_MENU.free()

func _visibility(is_visible: bool):
	mouse_filter = Control.MOUSE_FILTER_IGNORE if not is_visible else Control.MOUSE_FILTER_STOP
	visible = is_visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if is_visible else Input.MOUSE_MODE_CAPTURED
	Engine.time_scale = 0 if is_visible else 1

func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()

func _on_back_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/LevelSelect.tscn")
