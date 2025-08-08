extends Label

var started: bool = false
var time: float = 0


func _process(delta: float) -> void:
	if not started and (Input.is_action_just_pressed("player_dash") or Input.is_action_just_pressed("player_jump") or Input.get_vector("player_left", "player_right", "player_forward", "player_backward")):
		started = true
	
	if not started:
		return
	
	time += delta
	_update_time_label()

func _update_time_label() -> void:
	var minutes = floor(time/60)
	var seconds = (int)(floor(time))%60
	var milliseconds = (int)(floor(time*100))%100
	
	text = "Time: %02d:%02d.%02d" % [minutes, seconds, milliseconds]
