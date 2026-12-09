extends CharacterBody3D
class_name CameraPivit

@onready var camera: Camera3D = $Camera3D
@onready var flashlight: Flashlight = $Camera3D/Flashlight

signal state_changed(new_state: STATE)

const MOVE_SPEED: float =  4.0

enum STATE {
	IDLE,
	WALK,
	RUN
}
var state: STATE = STATE.IDLE:
	set(value):
		if state == value: return
		state = value
		[_state_idle, _state_walk, _state_run][state].call()
		state_changed.emit()

var speed_multiply: float = 1.5

func _ready() -> void:
	GlobalUi.toggle_camera_state()
	flashlight.toggle()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if Input.is_action_just_pressed("ui_cancel"):
			GlobalUi.toggle_camera_state()
		elif Input.is_action_just_pressed("action_flashlight"):
			flashlight.toggle()
	
	if event is InputEventMouseMotion:
		if not GlobalUi.is_camera_lock(): return
		rotation_degrees.y -= event.relative.x * 0.5
		camera.rotation_degrees.x -= event.relative.y * 0.5
		camera.rotation_degrees.x = clamp(
			camera.rotation_degrees.x,
			-80, 80
		)

func _physics_process(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction: Vector3 = transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	var speed: float = MOVE_SPEED
	if direction:
		if Input.is_action_pressed("action_run"):
			speed *= speed_multiply
			state = STATE.RUN
		else:
			state = STATE.WALK
		velocity.x = move_toward(velocity.x, direction.x * speed, delta * 50.0)
		velocity.z = move_toward(velocity.z, direction.z * speed, delta * 50.0)
	else:
		state = STATE.IDLE
		velocity.x = move_toward(velocity.x, 0.0, delta * 50.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 50.0)
	
	move_and_slide()

# State's Functions

func _state_idle() -> void:
	GlobalUi.play_camera_to_position(camera, Vector3(0.0, 1.5, 0.0))

func _state_walk() -> void:
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 1.0)

func _state_run() -> void:
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 2.0)
