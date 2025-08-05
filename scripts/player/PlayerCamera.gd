class_name PlayerHead extends Node3D

@export_category("Input")
## Arbituary value for mouse input sensitivity
@export_range(0, 1) var MOUSE_SENSITIVITY: float = 0.3
## Arbituary value for controller input sensitivity
@export_range(0, 1) var CONTROLLER_SENSITIVITY: float = 0.3

@export_category("Camera")
## Fov applied to both the normal and weapon camera
@export_range(1, 179) var FOV: float = 75
## How far you can look down
@export_range(-90, 0) var MIN_VERTICAL_LOOK: float = -80
## How far you can look up
@export_range(0, 90) var MAX_VERTICAL_LOOK: float = 80

@export_category("Camera feel")
## Speed at which the maximum lean amount is reached
@export_range(1, 100) var SPEED_FOR_MAX_DEGREES: float = 15
## Maximum degrees the head will be moved in the movement direction (no camera tilt)
@export_range(-90, 90) var LEAN_AMOUNT_DEGREES: float = 0.0
## Maximum degrees the camera will be tilted in the movement direction
@export_range(-90, 90) var LEAN_ROTATION_DEGREES: float = 0.0
## Dampening factor for both movements (1 = instant; 0 = never)
@export_range(0, 1) var DAMPENING: float = 1.0

@export_category("References")
@export var BODY: CharacterBody3D
@export var CAMERA: Camera3D
@export var WEAPON_CAMERA: Camera3D

#INFO Variables
@onready var inital_position: Vector3 = position
var lean_rotation: Vector3 = Vector3.ZERO
var look_rotation: Vector3 = Vector3.ZERO


func _ready() -> void:
	CAMERA.fov = FOV
	WEAPON_CAMERA.fov = FOV

func _process(delta: float) -> void:
	_lean()
	
	#INFO Add look directions
	BODY.rotation.y = look_rotation.y
	rotation.x = look_rotation.x + lean_rotation.x
	rotation.z = lean_rotation.z
	
	#INFO Add transform to weapon camera
	WEAPON_CAMERA.set_global_transform(get_global_transform())
	
	#INFO Controller look
	var controllerLookInput := Input.get_vector("player_look_right", "player_look_left", "player_look_down", "player_look_up")
	
	var newLength := _ease_in_cubic(controllerLookInput.length())
	controllerLookInput *= newLength / controllerLookInput.length()
	
	if is_nan(controllerLookInput.x) or is_nan(controllerLookInput.y):
		return
	
	controllerLookInput *= CONTROLLER_SENSITIVITY * 10
	
	_rotate_player(controllerLookInput.x, controllerLookInput.y)

func _unhandled_input(event: InputEvent) -> void:
	#INFO Mouse look
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mouseMotion = event.relative * MOUSE_SENSITIVITY * -1
		_rotate_player(mouseMotion.x, mouseMotion.y)
	
	#TODO Temporary workaround (will get replaced by pause menu)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEvent and event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _ease_in_cubic(x: float) -> float:
	return x * x

func _rotate_player(x: float, y: float) -> void:
	look_rotation.x += deg_to_rad(y)
	look_rotation.y += deg_to_rad(x)
		
	look_rotation.x = clampf(look_rotation.x, deg_to_rad(MIN_VERTICAL_LOOK), deg_to_rad(MAX_VERTICAL_LOOK))

func _lean() -> void:
	var leanAmount: float = clampf(BODY.velocity.length() / SPEED_FOR_MAX_DEGREES, 0, 1)
	var leanDirection: Vector3 = BODY.velocity.rotated(Vector3.UP, -BODY.rotation.y).normalized()
	leanDirection.y = 0
	
	#INFO Camera position
	position = position.lerp(inital_position.rotated(Vector3.RIGHT, leanDirection.z * deg_to_rad(LEAN_AMOUNT_DEGREES * leanAmount)).rotated(Vector3.BACK, -leanDirection.x * deg_to_rad(LEAN_AMOUNT_DEGREES * leanAmount)), DAMPENING)
	
	#INFO Camera tilt
	lean_rotation.x = lerpf(lean_rotation.x, leanDirection.z * deg_to_rad(LEAN_ROTATION_DEGREES * leanAmount), DAMPENING)
	lean_rotation.z = lerpf(lean_rotation.z, -leanDirection.x * deg_to_rad(LEAN_ROTATION_DEGREES * leanAmount), DAMPENING)
