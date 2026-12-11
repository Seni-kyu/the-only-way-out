extends CharacterBody3D
class_name CameraPivit

@onready var camera: Camera3D = $Camera3D
@onready var flashlight: Flashlight = $Camera3D/Flashlight
@onready var surround_light: OmniLight3D = $SurroundLight

signal state_changed(new_state: STATE)
signal stamina_disabled
signal stamina_restored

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
		state_changed.emit(state)

var speed_multiply: float = 1.25
var stamina_max: float = 10.0:
	set(value):
		stamina_max = value
		GlobalUi.bottom_panel.set_stamina_max_value(value)
var stamina: float = 10.0:
	set(value):
		stamina = clamp(value, -1.0, stamina_max)
		GlobalUi.bottom_panel.set_stamina_value(value)
var stamina_drain_speed: float = 2.0
var stamina_rechange_speed: float = 1.0
var stamina_overused: bool = false

func _ready() -> void:
	stamina_max = stamina_max
	state_changed.connect(_on_state_changed)

	GlobalUi.toggle_camera_state()

	flashlight.state_changed.connect(_on_flashlight_state_changed)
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
	#elif event is InputEventKey:
		#if Input.is_action_just_pressed("key_test"):
			#flashlight.full_change()

func _process(delta: float) -> void:
	if state == STATE.RUN: stamina -= stamina_drain_speed * delta
	if stamina <= 0.0:
		stamina_overused = true
		stamina_disabled.emit()
	elif stamina_overused and is_equal_approx(stamina, stamina_max):
		stamina_overused = false
		stamina_restored.emit()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction: Vector3 = transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	var speed: float = MOVE_SPEED
	if direction:
		if Input.is_action_pressed("action_run") and not stamina_overused:
			speed *= speed_multiply
			state = STATE.RUN
		else:
			state = STATE.WALK
			stamina += stamina_rechange_speed * delta
		velocity.x = move_toward(velocity.x, direction.x * speed, delta * 50.0)
		velocity.z = move_toward(velocity.z, direction.z * speed, delta * 50.0)
	else:
		state = STATE.IDLE
		velocity.x = move_toward(velocity.x, 0.0, delta * 50.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 50.0)
		stamina += stamina_rechange_speed * 2.0 * delta
	move_and_slide()

# State's Functions

func _state_idle() -> void:
	GlobalUi.play_camera_to_position(camera, Vector3(0.0, 1.5, 0.0))

func _state_walk() -> void:
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 1.0)

func _state_run() -> void:
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 2.0)

# Signal

func _on_state_changed(_new_state: STATE) -> void:
	pass

func _on_flashlight_state_changed(new_state: Flashlight.STATE) -> void:
	match new_state:
		Flashlight.STATE.ON:
			surround_light.hide()
		Flashlight.STATE.OFF:
			surround_light.show()
