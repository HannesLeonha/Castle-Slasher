extends CharacterBody3D

#INFO Constants
@export_category("Horizontal Movement")
@export_range(0, 100) var WALKING_SPEED: float = 5.0
@export_range(0, 100) var SLIDE_SPEED: float = 1.0
@export_range(0, 100) var SLIDE_IMPULSE: float = 10.0
@export_range(0, 100) var AIR_SPEED: float = 1.0
@export_range(0, 100) var MAX_SPEED: float = 10.0
@export_range(0, 1) var FLOOR_FRICTION: float = 0.9
@export_range(0, 1) var AIR_FRICTION: float = 0.9

@export_category("Jump")
@export var JUMP_VELOCITY: float = 4.5
@export_range(0, 1) var COYOTE_TIME: float = 0.2
@export_range(0, 1) var BUFFER_TIME: float = 0.2

#INFO Variables
var currentSpeed: float = 5.0
var was_on_floor: bool = false
var coyote_active: bool = false
var jump_buffer_active: bool = false

func _physics_process(delta: float) -> void:
	currentSpeed = WALKING_SPEED if is_on_floor() else AIR_SPEED
	
	_handle_slide()
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement(delta)
	
	move_and_slide()
	
	was_on_floor = is_on_floor()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func _handle_jump() -> void:
	#TODO double jump
	#INFO Input
	var just_pressed_jump = Input.is_action_just_pressed("player_jump")
	
	#INFO Jump
	if (just_pressed_jump or jump_buffer_active) and (is_on_floor() or coyote_active):
		velocity.y = JUMP_VELOCITY
		
		coyote_active = false
		jump_buffer_active = false
		was_on_floor = false
	
	#INFO Jump buffer
	if just_pressed_jump and not is_on_floor():
		Thread.new().start(_update_buffer_variable)
	
	#INFO Coyote
	if was_on_floor and not is_on_floor():
		Thread.new().start(_update_coyote_variable)

func _update_buffer_variable() -> void:
	jump_buffer_active = true
	await get_tree().create_timer(BUFFER_TIME).timeout
	jump_buffer_active = false

func _update_coyote_variable() -> void:
	coyote_active = true
	await get_tree().create_timer(COYOTE_TIME).timeout
	coyote_active = false

#TODO Actually make sliding good (id doesn't slide and is basically just a boost button, on the gamepad it is even bound to the button b... b for boost)
func _handle_slide() -> void:
	#TODO Handle standing back up
	
	if not Input.is_action_pressed("player_slide"):
		return
	
	if currentSpeed != AIR_SPEED:
		currentSpeed = SLIDE_SPEED
	
	if Input.is_action_just_pressed("player_slide"):
		var playerRotation := rotation.y + PI
		var flatLookVector := Vector3(sin(playerRotation), 0 , cos(playerRotation)) * SLIDE_IMPULSE
		velocity += flatLookVector
	
	#TODO Make collision box smaller

func _handle_horizontal_movement(delta: float) -> void:
	#INFO Input
	var inputDir := Input.get_vector("player_left", "player_right", "player_forward", "player_backward")
	var direction := (transform.basis * Vector3(inputDir.x, 0, inputDir.y)).normalized() * inputDir.length()
	
	#INFO Movement
	if direction:
		velocity += direction * currentSpeed * delta
	
	#INFO Friction
	var friction := FLOOR_FRICTION if is_on_floor() else AIR_FRICTION
	
	velocity.x *= friction
	velocity.z *= friction
