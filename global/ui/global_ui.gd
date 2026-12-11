extends CanvasLayer
class_name GlobalUI

const DEFAULT_LABEL_SETTING = preload("uid://b8ukicki1jqhr")

@onready var feedback_label: Label = $VBox/MainScreen/CenterContainer/TextureRect/Label
@onready var bottom_panel: UIBottomPanel = $VBox/BottomPanel

const CAMERA_BOUNCING_MAX_DISTANCE: float = 0.1

signal camera_state_changed

enum CAMERA_STATE {
	LOCK,
	UNLOCK
}
var camera_state: CAMERA_STATE = CAMERA_STATE.UNLOCK:
	set(value):
		if camera_state == value: return
		camera_state = value
		camera_state_changed.emit()
		[_state_camera_lock, _state_camera_unlock][value].call()

var camera_offset_from_ground: Vector3:
	set(value):
		camera_offset_from_ground = value
var camera_tweener: Tween

# External Helpers

func is_camera_lock() -> bool:
	return camera_state == CAMERA_STATE.LOCK

func toggle_camera_state() -> void:
	match camera_state:
		CAMERA_STATE.LOCK:
			camera_state = CAMERA_STATE.UNLOCK
		CAMERA_STATE.UNLOCK:
			camera_state = CAMERA_STATE.LOCK

func show_interact_feedback(text: String = "") -> void:
	feedback_label.text = text if not text.is_empty() else "???"
	feedback_label.show()

func hide_interact_feedback() -> void:
	feedback_label.text = ""
	feedback_label.hide()

func get_default_label_setting() -> LabelSettings:
	return DEFAULT_LABEL_SETTING as LabelSettings

# State's Function

func _state_camera_lock() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _state_camera_unlock() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Animations

func play_camera_to_position(camera: Camera3D, target_position: Vector3, duration: float = 0.5) -> void:
	if camera_tweener: camera_tweener.kill()
	camera_tweener = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	camera_tweener.tween_property(camera, "position", target_position, duration)

func play_camera_bouncing(camera: Camera3D, original_position: Vector3, intensity: float) -> void:
	if camera_tweener: camera_tweener.kill()
	camera_tweener = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	camera_tweener.set_loops()
	camera_tweener.tween_property(camera, "position:y", original_position.y + CAMERA_BOUNCING_MAX_DISTANCE, 0.4 / intensity)
	camera_tweener.tween_property(camera, "position:y", original_position.y - CAMERA_BOUNCING_MAX_DISTANCE, 0.4 / intensity)
