extends CharacterBody3D

@export_range(0, 100) var SPEED: float = 1

@onready var HEALTH_COMPONENT := $HealthComponent
@onready var PLAYER_DETECTOR_AREA := $PlayerDetector
@onready var ANIMATION_PLAYER := $Bat/AnimationPlayer

var player: PlayerController = null

func _ready() -> void:
	HEALTH_COMPONENT.is_dead.connect(_remove_bat)
	PLAYER_DETECTOR_AREA.body_entered.connect(_player_enter_detector)
	PLAYER_DETECTOR_AREA.body_exited.connect(_player_exit_detector)

func _remove_bat() -> void:
	queue_free()

func _player_enter_detector(body: Node3D) -> void:
	if not body is PlayerController:
		return
	
	player = body

func _player_exit_detector(body: Node3D) -> void:
	if not body is PlayerController:
		return
	
	player = null

func _physics_process(delta: float) -> void:
	if not player:
		return
	
	look_at(player.global_position)
	velocity = velocity.move_toward(player.get_node("Head").global_position - global_position, SPEED * delta)
	
	move_and_slide()
	
	if (player.get_node("Head").global_position - global_position).length() < 1.5 and not ANIMATION_PLAYER.current_animation == "attack":
		ANIMATION_PLAYER.play("attack")
		ANIMATION_PLAYER.queue("idle")
