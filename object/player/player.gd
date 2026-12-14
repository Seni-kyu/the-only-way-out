extends CharacterBody3D
class_name Player

@export var has_flashlight: bool = false

@onready var camera: Camera3D = $Camera3D
@onready var flashlight: Flashlight = $Camera3D/Flashlight
@onready var interact_detector: InteractDectector = $Camera3D/InteractDetector
@onready var surround_light: OmniLight3D = $SurroundLight
@onready var default_collsion: CollisionShape3D = $NormalCollsion
@onready var crouch_collsion: CollisionShape3D = $CrouchCollsion
@onready var crouch_collision_detector: RayCast3D = $CrouchCollisionDetector
@onready var crouch_timer: Timer = $CrouchTimer
@onready var foot_step_timer: Timer = $FootStepTimer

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
var state: STATE = STATE.CUTSCENE:
	set(value):
		if state == value: return
		state = value
		if value not in [STATE.KEYS_SELECTING, STATE.CUTSCENE]:
			previous_state = value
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
var previous_state: STATE = STATE.IDLE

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
var footstep_sound_player: AudioStreamPlayer

func _ready() -> void:
	stamina_max = stamina_max
	state_changed.connect(_on_state_changed)

	crouch_timer.timeout.connect(func(): can_toggle_crouch = true)

	GlobalUi.state_changed.connect(_on_global_ui_state_changed)
	#GlobalUi.toggle_camera_state()
	GlobalUi.bottom_panel.flashlight_picked_up.connect(_on_flashlight_picked_up)

	Inventory.item_used.connect(func(item_type: Item.TYPE, id: String):
		if ask_for_key_object:
			if ask_for_key_object.try_key(self, item_type, id):
				SoundHandler.play_sound(SoundHandler.VALID_USE)
			else:
				SoundHandler.play_sound(SoundHandler.INVALID_USE)
	)

	flashlight.state_changed.connect(_on_flashlight_state_changed)

	interact_detector.request_trigger_object.connect(_on_object_trigger_requested)
	interact_detector.request_pick_up_item.connect(_on_item_pick_up_requested)
	
	footstep_sound_player = SoundHandler.play_sound(SoundHandler.FOOTSTEP, true)
	footstep_sound_player.reparent(self)
	footstep_sound_player.volume_db = -10.0
	footstep_sound_player.stop()

func _input(event: InputEvent) -> void:
	if state == STATE.CUTSCENE: return
	if event is InputEventKey:
		if Input.is_action_just_pressed("action_flashlight"):
			toggle_flashlight()
	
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
		#footstep_sound_player.play()
		if foot_step_timer.is_stopped(): foot_step_timer.start()
	else:
		state = STATE.IDLE if not is_crouching() else STATE.CROUCH
		velocity.x = move_toward(velocity.x, 0.0, delta * 50.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 50.0)
		stamina += STAMINA_RECHANGE_SPEED * 2.0 * delta
		footstep_sound_player.stop()
		foot_step_timer.stop()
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

func toggle_flashlight() -> void:
	if not has_flashlight: return
	flashlight.toggle()
	SoundHandler.play_sound(SoundHandler.INVALID_USE)

func exit_immovable_state() -> void:
	await get_tree().process_frame
	state = previous_state

func is_crouching() -> bool:
	return state in [STATE.CROUCH, STATE.CROUCH_WALKING]

# State's Functions

func _state_idle() -> void:
	GlobalUi.play_camera_to_position(camera, Vector3(0.0, 1.5, 0.0))

func _state_walk() -> void:
	foot_step_timer.wait_time = 0.5
	footstep_sound_player.play()
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 1.0)

func _state_run() -> void:
	foot_step_timer.wait_time = 0.25
	footstep_sound_player.play()
	GlobalUi.play_camera_bouncing(camera, Vector3(0.0, 1.5, 0.0), 2.0)

func _state_crouch() -> void:
	foot_step_timer.wait_time = 0.75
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

func _on_global_ui_state_changed(new_state: GlobalUI.STATE) -> void:
	match new_state:
		GlobalUi.STATE.MAIN_MENU:
			state = STATE.CUTSCENE
		GlobalUi.STATE.CUTSCENE:
			state = STATE.CUTSCENE
		GlobalUi.STATE.PLAYING:
			exit_immovable_state()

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
	if object.item_name == "Flashlight": return
	await get_tree().process_frame # ] -- > wait for the object to completely freed.
	await get_tree().process_frame # ]
	if interact_detector.get_collider(): 
		if interact_detector.interactive_object:
			interact_detector.interactive_object_detected.emit(interact_detector.interactive_object)
		elif interact_detector.item:
			interact_detector.item_object_detected.emit(interact_detector.item)
	else:
		GlobalUi.hide_interact_feedback()

func _on_interact_detector_interactive_object_detected(object: InteractiveObject) -> void:
	GlobalUi.show_interact_feedback(object.feedback_text)

func _on_interact_detector_item_object_detected(object: Item) -> void:
	GlobalUi.show_interact_feedback("Pick up %s" % object.item_name)

func _on_flashlight_picked_up() -> void:
	has_flashlight = true
	toggle_flashlight()

func _on_foot_step_timer_timeout() -> void:
	footstep_sound_player.pitch_scale = randf_range(1.5, 1.6)
	footstep_sound_player.play()
	#print("called")
