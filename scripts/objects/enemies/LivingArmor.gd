extends CharacterBody3D

@export_range(0, 100) var SPEED: float = 10.0

@onready var HEALTH_COMPONENT := $HealthComponent
@onready var PLAYER_DETECTOR_AREA := $PlayerDetector
@onready var ANIMATION_PLAYER := $LivingArmor/AnimationPlayer

var player: PlayerController = null

func _ready() -> void:
	HEALTH_COMPONENT.is_dead.connect(_remove_living_armor)
	PLAYER_DETECTOR_AREA.body_entered.connect(_player_enter_detector)
	PLAYER_DETECTOR_AREA.body_exited.connect(_player_exit_detector)

func _remove_living_armor() -> void:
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
	if ANIMATION_PLAYER.current_animation != "attack":
		if velocity != Vector3.ZERO:
			if ANIMATION_PLAYER.current_animation != "walk":
				ANIMATION_PLAYER.play("walk")
		else:
			if ANIMATION_PLAYER.current_animation != "idle":
				ANIMATION_PLAYER.play("idle")
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var dampening := 0.9 if is_on_floor() else 0.99
	velocity.x *= dampening * delta
	velocity.z *= dampening * delta
	
	if player:
		#TODO make looking slower
		
		# walk
		var direction = (player.global_position - global_position).normalized() * delta * SPEED
		direction.y = 0
		
		velocity += direction
		
		# rotate
		rotation.y = rotate_toward(rotation.y, -Vector2(direction.x, direction.z).angle() - PI/2, delta * 1)
		
		if (player.global_position - global_position).length() < 3 and not ANIMATION_PLAYER.current_animation == "attack":
			ANIMATION_PLAYER.play("attack")
			ANIMATION_PLAYER.queue("idle")
	
	move_and_slide()
