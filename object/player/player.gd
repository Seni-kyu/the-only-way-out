extends CharacterBody3D
class_name Player

@onready var camera: Camera3D = $Camera3D
@onready var flashlight: Flashlight = $Camera3D/Flashlight
@onready var interact_detector: InteractDectector = $Camera3D/InteractDetector
@onready var surround_light: OmniLight3D = $SurroundLight
@onready var default_collsion: CollisionShape3D = $NormalCollsion
@onready var crouch_collsion: CollisionShape3D = $CrouchCollsion
@onready var crouch_collision_detector: RayCast3D = $CrouchCollisionDetector
@onready var crouch_timer: Timer = $CrouchTimer

signal state_changed(new_state: STATE)
signal stamina_disabled
signal stamina_restored
#signal item_used(item_name: String)

const MOVE_SPEED: float =  4.0
const STAMINA_DRAIN_SPEED: float = 2.0
const STAMINA_RECHANGE_SPEED: float = 1.0

enum STATE {
	IDLE,
	WALK,
	RUN,
	CROUCH,
	CROUCH_WALKING,
	KEYS_SELECTING,
	CUTSCENE
}
var state: STATE = STATE.IDLE:
	set(value):
		if state == value: return
		state = value
		[
			_state_idle,
			_state_walk,
			_state_run,
			_state_crouch,
			_state_crouch_walking,
			_state_keys_selection,
			_state_cutscene,
		][state].call()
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
var stamina_overused: bool = false
var can_toggle_crouch: bool = true:
	set(value):
		can_toggle_crouch = value
		if not can_toggle_crouch:
			crouch_timer.start()
var ask_for_key_object: InteractiveObject

func _ready() -> void:
	stamina_max = stamina_max
	state_changed.connect(_on_state_changed)

	crouch_timer.timeout.connect(func(): can_toggle_crouch = true)

	GlobalUi.toggle_camera_state()

	Inventory.item_used.connect(func(item_type: Item.TYPE, id: String):
		if ask_for_key_object:
			ask_for_key_object.try_key(self, item_type, id)
	)

	flashlight.state_changed.connect(_on_flashlight_state_changed)
	flashlight.toggle()

	interact_detector.request_trigger_object.connect(_on_object_trigger_requested)
	interact_detector.request_pick_up_item.connect(_on_item_pick_up_requested)

func _input(event: InputEvent) -> void:
	if state == STATE.CUTSCENE: return
	if event is InputEventKey:
		if Input.is_action_just_pressed("ui_cancel"):
			if state == STATE.KEYS_SELECTING:
				state = STATE.IDLE
			else:
				GlobalUi.toggle_camera_state()
		elif Input.is_action_just_pressed("action_flashlight"):
			flashlight.toggle()
	
	if event is InputEventMouseMotion:
		if state == STATE.KEYS_SELECTING: return
		if state == STATE.CUTSCENE: return
		if not GlobalUi.is_camera_lock(): return
		rotation_degrees.y -= event.relative.x * 0.5
		camera.rotation_degrees.x -= event.relative.y * 0.5
		camera.rotation_degrees.x = clamp(
			camera.rotation_degrees.x,
			-80, 80
		)
	elif event is InputEventKey:
		if Input.is_action_just_pressed("action_crouch"):
			if not can_toggle_crouch: return
			toggle_crouch()

func _process(delta: float) -> void:
	if state == STATE.CUTSCENE: return
	if state == STATE.RUN: stamina -= STAMINA_DRAIN_SPEED * delta
	if stamina <= 0.0:
		stamina_overused = true
		stamina_disabled.emit()
	elif stamina_overused and is_equal_approx(stamina, stamina_max):
		stamina_overused = false
		stamina_restored.emit()

func _physics_process(delta: float) -> void:
	if state == STATE.CUTSCENE: return
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if state in [STATE.KEYS_SELECTING]: return
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction: Vector3 = transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	var speed: float = MOVE_SPEED
	if direction:
		if not is_crouching():
			if Input.is_action_pressed("action_run") and not stamina_overused:
				speed *= speed_multiply
				state = STATE.RUN
			else:
				state = STATE.WALK
				stamina += STAMINA_RECHANGE_SPEED * delta
		else:
			state = STATE.CROUCH_WALKING
			speed *= 0.5
		velocity.x = move_toward(velocity.x, direction.x * speed, delta * 50.0)
		velocity.z = move_toward(velocity.z, direction.z * speed, delta * 50.0)
	else:
		state = STATE.IDLE if not is_crouching() else STATE.CROUCH
		velocity.x = move_toward(velocity.x, 0.0, delta * 50.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 50.0)
		stamina += STAMINA_RECHANGE_SPEED * 2.0 * delta
	move_and_slide()

# External Helpers

func toggle_crouch() -> void:
	if crouch_collision_detector.is_colliding(): return
	can_toggle_crouch = false
	if is_crouching():
		state = STATE.IDLE
	else:
		GlobalUi.play_camera_to_position(camera, Vector3(0.0, 0.6, 0.0), 0.25)
		await crouch_timer.timeout
		state = STATE.CROUCH

func is_crouching() -> bool:
	return state in [STATE.CROUCH, STATE.CROUCH_WALKING]

# State's Functions

func _state_idle() -> void:
	GlobalUi.play_camera_to_position(camera, Vector3(0.0, 1.5, 0.0))

func _state_walk() -> void:
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 1.0)

func _state_run() -> void:
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 2.0)

func _state_crouch() -> void:
	GlobalUi.play_camera_to_position(camera, Vector3(0.0, 0.6, 0.0))

func _state_crouch_walking() -> void:
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 0.6, 0.0), 0.5)

func _state_keys_selection() -> void:
	GlobalUi.play_camera_to_position(camera, Vector3(0.0, camera.position.y, 0.0))

func _state_cutscene() -> void:
	pass

# Signal

func _on_state_changed(_new_state: STATE) -> void:
	default_collsion.disabled = is_crouching()
	crouch_collsion.disabled = not is_crouching()
	Inventory.visual.set_selection(_new_state == STATE.KEYS_SELECTING)
	interact_detector.collide_with_areas = state != STATE.CUTSCENE
	interact_detector.collide_with_bodies = state != STATE.CUTSCENE

func _on_flashlight_state_changed(new_state: Flashlight.STATE) -> void:
	match new_state:
		Flashlight.STATE.ON:
			surround_light.hide()
		Flashlight.STATE.OFF:
			surround_light.show()

func _on_object_trigger_requested(object: InteractiveObject) -> void:
	object.action(self)

func _on_item_pick_up_requested(object: Item) -> void:
	#Inventory.try_add_item(object.type, object.id, object.sprite.texture, 1)
	object.pick_up()
	if interact_detector.is_colliding(): 
		if interact_detector.interactive_object:
			interact_detector.interactive_object_detected.emit(interact_detector.interactive_object)
		elif interact_detector.interactive_object:
			interact_detector.item_object_detected.emit(interact_detector.interactive_object)

func _on_interact_detector_interactive_object_detected(object: InteractiveObject) -> void:
	GlobalUi.show_interact_feedback(object.feedback_text)

func _on_interact_detector_item_object_detected(object: Item) -> void:
	GlobalUi.show_interact_feedback("Pick up %s" % object.item_name)
