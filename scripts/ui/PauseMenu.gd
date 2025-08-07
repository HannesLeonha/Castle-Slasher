extends Control

var paused: bool = false


func _ready() -> void:
	_update_pause_menu()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		paused = !paused
		_update_pause_menu()

func _update_pause_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
	mouse_filter = Control.MOUSE_FILTER_STOP if paused else Control.MOUSE_FILTER_IGNORE
	Engine.time_scale = 0 if paused else 1
	visible = paused

func _on_resume_pressed() -> void:
	paused = !paused
	_update_pause_menu()

func _on_options_pressed() -> void:
	pass

func _on_back_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/LevelSelect.tscn")
