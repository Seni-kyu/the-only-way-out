extends InteractiveObject
class_name Door

@export var opened: bool = false
@export var push_left: bool = true
@export var push_right: bool = true
@export var left_door: MeshInstance3D
@export var right_door: MeshInstance3D
@export var duplicate_rigth_rotation: bool = false

@onready var timer: Timer = $Timer
@export var lock_1: Sprite3D
@export var lock_2: Sprite3D

var left_door_rotation_original: float
var right_door_rotation_original: float
var left_door_tweener: Tween
var right_door_tweener: Tween

func _ready() -> void:
	super._ready()
	if not key_path.is_empty():
		if lock_1: lock_1.show()
		if lock_2: lock_2.show()
		feedback_text += " [%s]" % accept_key_id
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	if opened: open()
	if left_door: left_door_rotation_original = left_door.rotation_degrees.y
	if right_door: right_door_rotation_original = right_door.rotation_degrees.y

func action(player: Player) -> void: # Overwritten
	if accept_key_id.is_empty():
		toggle()
	else:
		await get_tree().process_frame
		player.state = Player.STATE.KEYS_SELECTING
		player.ask_for_key_object = self

func valid_key_action(player: Player, item_type: Item.TYPE, id: String) -> void:
	await get_tree().process_frame
	open()
	
	accept_key_id = ""
	if item_type != Item.TYPE.UNASSIGN and id != "":
		Inventory.try_add_item(item_type, id, null, -1)
	if player: player.exit_immovable_state()

	if lock_1: lock_1.hide()
	if lock_2: lock_2.hide()

func toggle() -> void:
	if state in [STATE.ACTIVATING, STATE.DEACTIVATING]: return
	if state == STATE.DEACTIVATE: open()
	elif state == STATE.ACTIVATE: close()

func open() -> void:
	if left_door:
		var target_rotation = -left_door_rotation_original + 100 if not push_left else left_door_rotation_original + 100
		#if duplicate_rigth_rotation:
			#target_rotation = 100 if not push_left else -100
		_animated_door(left_door, left_door_tweener, target_rotation)
	if right_door:
		var target_rotation = right_door_rotation_original - 100 if not push_right else -right_door_rotation_original - 100
		_animated_door(right_door, right_door_tweener, target_rotation)
	state = STATE.ACTIVATING
	feedback_text = "Close Door"
	timer.start()

func close() -> void:
	if left_door:
		_animated_door(left_door, left_door_tweener, left_door_rotation_original)
	if right_door:
		_animated_door(right_door, right_door_tweener, right_door_rotation_original)
	state = STATE.DEACTIVATING
	feedback_text = "Open Door"
	timer.start()

func get_key_name() -> String:
	return accept_key_id


func _animated_door(door: MeshInstance3D, tweener: Tween, new_rotation: float) -> void:
	if tweener and tweener.is_valid(): tweener.kill()
	tweener = door.create_tween()\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
	tweener.tween_property(door, "rotation_degrees:y", new_rotation, timer.wait_time)

func _on_timer_timeout() -> void:
	if state == STATE.ACTIVATING:
		state = STATE.ACTIVATE
	elif state == STATE.DEACTIVATING:
		state = STATE.DEACTIVATE
