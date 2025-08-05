class_name PlayerController extends CharacterBody3D

#TODO Implement more movment options
#TODO Implement a way to control jump time and height seperatly

#INFO Constants
@export_category("Horizontal Movement")
## Speed in target direction per second
@export_range(0, 100) var ACCELERATION: float = 2.0
## Speed towards standing still per second
@export_range(0, 100) var DECELERATION: float = 2.0
## Multiplier for countermovment
@export_range(0, 100) var TURN_SPEED: float = 3.0
## Target speed on floor
@export_range(0, 100) var FLOOR_SPEED: float = 5.0

@export_category("Jump")
## Speed in target direction per second while in air
@export_range(0, 100) var AIR_ACCELERATION: float = 2.0
## Speed towards standing still per second while in air
@export_range(0, 100) var AIR_DECELERATION: float = 2.0
## Multiplier for countermovment while in air
@export_range(0, 100) var AIR_TURN_SPEED: float = 3.0
## Target speed in air
@export_range(0, 100) var AIR_SPEED: float = 1.0
## Vertical speed gets multiplied by 1/CUTOFF when releasing jump with upwards momentum
@export_range(1, 10) var VARIABLE_JUMP_CUTOFF: float = 1.0
## Gravity multiplier when vertical velocity goes down 
@export_range(1, 10) var DOWN_GRAVITY: float = 1.0
## Upwards velocity applied upon jumping
@export_range(0, 20) var JUMP_VELOCITY: float = 4.5

@export_category("Assists")
## Amount of time you can still jump after leaving the floor
@export_range(0, 1) var COYOTE_TIME: float = 0.2
## Amount of time a jump input will get buffered when pressed in air
@export_range(0, 1) var BUFFER_TIME: float = 0.2
## Maximum speed reachable (excess speed will get removed, 0 for disabling it)
@export_range(0, 100) var MAX_SPEED: float = 50.0

#INFO Variables
var was_on_floor: bool = false
var coyote_active: bool = false
var jump_buffer_active: bool = false


func _physics_process(delta: float) -> void:
	move_and_slide()
	
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_movement(delta)
	_dash()
	
	if MAX_SPEED != 0:
		velocity = velocity.normalized() * clampf(velocity.length(), 0, MAX_SPEED)
	
	was_on_floor = is_on_floor()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta * (DOWN_GRAVITY if velocity.y < 0 else 1.0)

func _handle_jump() -> void:
	#INFO Input
	var just_pressed_jump := Input.is_action_just_pressed("player_jump")
	var pressing_jump := Input.is_action_pressed("player_jump")
	var just_released_jump := Input.is_action_just_released("player_jump")
	
	#INFO Jump
	if (just_pressed_jump or jump_buffer_active) and (is_on_floor() or coyote_active):
		velocity.y = JUMP_VELOCITY
		
		if jump_buffer_active and not pressing_jump:
			velocity.y *= 1 / VARIABLE_JUMP_CUTOFF
		
		coyote_active = false
		jump_buffer_active = false
		was_on_floor = false
	
	#INFO Jump buffer
	if just_pressed_jump and not is_on_floor():
		Thread.new().start(_update_buffer_variable)
	
	#INFO Coyote
	if was_on_floor and not is_on_floor():
		Thread.new().start(_update_coyote_variable)
	
	#INFO Variable jump
	if just_released_jump and velocity.y > 0:
		velocity.y *= 1 / VARIABLE_JUMP_CUTOFF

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
	pass
	
	#TODO Handle standing back up
	
	#if Input.is_action_pressed("player_slide"):
	#	if current_speed != AIR_SPEED:
	#		current_speed = SLIDE_SPEED
	
	#if Input.is_action_just_pressed("player_slide"):
	#	var playerRotation := rotation.y + PI
	#	var flatLookVector := Vector3(sin(playerRotation), 0 , cos(playerRotation)) * SLIDE_IMPULSE
	#	velocity += flatLookVector
	
	#TODO Make collision box smaller

func _dash() -> void:
	if Input.is_action_just_pressed("player_slide"):
		var playerRotation := rotation.y + PI
		var flatLookVector := Vector3(sin(playerRotation), 0 , cos(playerRotation)) * 5
		velocity += flatLookVector

func _handle_horizontal_movement(delta: float) -> void:
	#INFO Input
	var inputDir := Input.get_vector("player_left", "player_right", "player_forward", "player_backward")
	var direction := (transform.basis * Vector3(inputDir.x, 0, inputDir.y)).normalized() * inputDir.length()
	
	#INFO Update variables for air and floor
	var currentSpeed := FLOOR_SPEED if is_on_floor() else AIR_SPEED
	var currentAcceleration := ACCELERATION if is_on_floor() else AIR_ACCELERATION
	var currentDeceleration := DECELERATION if is_on_floor() else AIR_DECELERATION
	var currentTurnSpeed := TURN_SPEED if is_on_floor() else AIR_TURN_SPEED
	
	#INFO Apply movement
	var speedTarget: Vector3 = direction * currentSpeed if direction else Vector3(0, 0, 0)
	var velocityDeviation: float = abs(velocity.angle_to(speedTarget)) / PI
	
	var stepSize: float = currentAcceleration + velocityDeviation * currentTurnSpeed if inputDir else currentDeceleration
	
	var verticalVelocity := velocity.y
	velocity = velocity.move_toward(speedTarget, stepSize * delta)
	velocity.y = verticalVelocity
