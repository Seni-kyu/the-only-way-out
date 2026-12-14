extends StaticBody3D
class_name MegaSlotMachine

@export var slot_list: Array[MeshInstance3D]
@export var lever: InteractiveObject
@export var door: Door

@onready var annouce_timer: Timer = $AnnouceTimer
@onready var camera: Camera3D = $Camera3D
@onready var crank_slot: InteractiveObject = $mega_slot_machine/CrankSlot

signal animation_stopped
signal jackpot(code: String)
signal freedom_granted

const SKULL = "skull"
const PARASITE = "parasite"
const FREEDOM = "freedom"

const TAGS = [
	SKULL,
	PARASITE,
	SKULL,
	PARASITE,
	SKULL,
	FREEDOM
]
const TAGS_ROTATION = [0.0, PI/3, PI*2/3, PI, PI*4/3, PI*5/3]

var working_slot_list: Array[MeshInstance3D]
var tags: Array[String]
var rolling_slot: Array[bool]
var original_slot_rotation: Array[Vector3]
var slots_tween: Array[Tween]

func _ready() -> void:
	working_slot_list = slot_list.duplicate(true)
	nulltify_working_slot(-1)
	for slot in slot_list:
		rolling_slot.append(false)
		slots_tween.append(null)
		original_slot_rotation.append(slot.rotation)
		tags.append("skull")
	#tags[-1] = FREEDOM
	_correct_all_slot_rotation()

func roll_slots() -> void:
	var i: int = 0
	for tween in slots_tween:
		if working_slot_list.is_empty(): break
		if i >= working_slot_list.size(): 
			i += 1
			continue
		if not working_slot_list[i]: 
			i += 1
			continue
		if tween: tween.kill()
		tween = create_tween()
		slots_tween[i] = tween
		tween.set_loops()
		tween.tween_method(_rotate_slot_locally.bind(Vector3.RIGHT, working_slot_list[i]), 0.0, PI, 0.5)
		tween.tween_callback(func(): working_slot_list[i].rotation.x = 0)
		rolling_slot[i] = true
		i += 1
	annouce_timer.start()

func lock_next_slot_to_freedom() -> void:
	if _is_no_working_slot_left():
		if tags[10] == FREEDOM:
			GlobalUi.show_interact_feedback("That wasn't really necesarry. All I need is to pull the lever.")
		tags[10] = FREEDOM
		nulltify_working_slot(10)
		SoundHandler.play_3d_sound(SoundHandler.SLOT_STOPPED, global_position)
		_correct_all_slot_rotation()
	for i in working_slot_list.size():
		if not working_slot_list[i]: continue
		working_slot_list[i] = null
		tags[i] = FREEDOM
		nulltify_working_slot(i)
		SoundHandler.play_3d_sound(SoundHandler.SLOT_STOPPED, global_position)
		_correct_all_slot_rotation()
		break

func nulltify_next_working_slot() -> void:
	#print(working_slot_list)
	for i in working_slot_list.size():
		if not working_slot_list[i]: continue
		working_slot_list[i] = null
		break

func nulltify_working_slot(idx: int) -> void:
	working_slot_list[idx] = null

# Internal Helpers

func _rotate_slot_locally(angle: float, axis: Vector3, slot: MeshInstance3D) -> void:
	slot.rotate_object_local(axis, angle)

func _is_all_tag_the_same() -> bool:
	if tags.is_empty(): 
		#print("the tags is empty")
		return false
	var previous_tag: String = ""
	for tag in tags:
		if previous_tag.is_empty():
			previous_tag = tag
			continue
		if previous_tag != tag:
			return false
		previous_tag = tag
	return true

func _is_no_working_slot_left() -> bool:
	for slot in working_slot_list:
		if slot: return false
	return true

func _correct_all_slot_rotation() -> void:
	for i in tags.size():
		slot_list[i].rotation = original_slot_rotation[i]
		slot_list[i].rotate_object_local(
			Vector3.RIGHT, TAGS_ROTATION[TAGS.find(tags[i])])

# Signal

func _on_lever_activated(_player: Player) -> void:
	roll_slots()
	var audio_player := SoundHandler.play_3d_sound(SoundHandler.SLOT_MACHINE_ROLLING, global_position, true)
	await animation_stopped
	audio_player.queue_free()

func _on_annouce_timer_timeout() -> void:
	for i in slot_list.size():
		if rolling_slot[i]:
			slots_tween[i].kill()
			while slots_tween[i].is_valid():
				await get_tree().process_frame
			var random_idx: int = randi_range(0, 0) # Slot will not rotate to Freedom when 4 (max 5)
			slot_list[i].rotation = original_slot_rotation[i]
			slot_list[i].rotate_object_local(
				Vector3.RIGHT, TAGS_ROTATION[random_idx])
			tags[i] = (TAGS[random_idx])
			rolling_slot[i] = false
			annouce_timer.start()
			SoundHandler.play_3d_sound(SoundHandler.SLOT_STOPPED, global_position)
			return
		else:
			continue
	if _is_all_tag_the_same():
		jackpot.emit(tags[0])
	else:
		SoundHandler.play_3d_sound(SoundHandler.SLOT_MACHINE_NOT_HIT, global_position)
	animation_stopped.emit()
	lever.state = InteractiveObject.STATE.DEACTIVATE

func _on_jackpot(code: String) -> void:
	if code == FREEDOM:
		freedom_granted.emit()

func _on_freedom_granted() -> void:
	if not door: return
	if door.state == InteractiveObject.STATE.ACTIVATE: return
	door.try_key(null, Item.TYPE.UNASSIGN, "Slot Machine")
	SoundHandler.play_3d_sound(SoundHandler.SLOT_MACHINE_HIT_2, door.global_position)

func _on_crank_slot_request_players_camera_transition(player: Player) -> void:
	var original_transform: Transform3D = player.camera.global_transform
	var target_transform: Transform3D = camera.global_transform
	var player_camera: Camera3D = player.camera
	var tween: Tween = create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.set_parallel()
	tween.tween_property(player_camera, "global_transform", target_transform, 0.5)
	tween.tween_callback(lock_next_slot_to_freedom).set_delay(1.0)
	tween.tween_property(player_camera, "global_transform", original_transform, 0.5).set_delay(2.0)
	tween.tween_callback(func(): 
		player.state = Player.STATE.CROUCH
		tween.kill()
		player.camera.make_current()
	).set_delay(2.5)
