extends InteractiveObject
class_name Door

@export var push: bool = true
@export var left_door: MeshInstance3D
@export var right_door: MeshInstance3D

@onready var timer: Timer = $Timer
@onready var lock_1: Sprite3D = $MeshInstance3D/Lock
@onready var lock_2: Sprite3D = $MeshInstance3D/Lock2

var left_door_tweener: Tween
var right_door_tweener: Tween

enum STATE {
	OPEN,
	OPENING,
	CLOSE,
	CLOSING,
}
var state: STATE = STATE.CLOSE

func _ready() -> void:
	super._ready()
	if not key_path.is_empty():
		accept_key_id = (key_path.split("/")[-1]).split(".")[0]

func action(player: Player) -> void: # Overwritten
	if accept_key_id.is_empty():
		toggle()
	else:
		await get_tree().process_frame
		player.state = Player.STATE.KEYS_SELECTING
		player.ask_for_key_object = self

func valid_key_action(player: Player) -> void:
	await get_tree().process_frame
	open()
	
	accept_key_id = ""
	player.state = Player.STATE.IDLE

	lock_1.hide()
	lock_2.hide()

func invalid_key_action(player: Player) -> void:
	await get_tree().process_frame
	player.state = Player.STATE.IDLE

func toggle() -> void:
	if state in [STATE.OPENING, STATE.CLOSING]: return
	if state == STATE.CLOSE: open()
	elif state == STATE.OPEN: close()

func open() -> void:
	if left_door:
		var target_rotation = 80 if not push else -80
		_animated_door(left_door, left_door_tweener, target_rotation)
	if right_door:
		var target_rotation = 100 if not push else -100
		_animated_door(right_door, right_door_tweener, target_rotation)
	state = STATE.OPENING
	collision_shape.disabled = true
	feedback_text = "Close Door"
	timer.start()

func close() -> void:
	if left_door:
		_animated_door(left_door, left_door_tweener, -180.0)
	if right_door:
		_animated_door(right_door, right_door_tweener, 0.0)
	state = STATE.CLOSING
	collision_shape.disabled = true
	feedback_text = "Open Door"
	timer.start()

func _animated_door(door: MeshInstance3D, tweener: Tween, new_rotation: float) -> void:
	if tweener and tweener.is_valid(): tweener.kill()
	tweener = door.create_tween()\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
	tweener.tween_property(door, "rotation_degrees:y", new_rotation, timer.wait_time)


func _on_timer_timeout() -> void:
	if state == STATE.OPENING:
		state = STATE.OPEN
	elif state == STATE.CLOSING:
		state = STATE.CLOSE
	collision_shape.disabled = false
