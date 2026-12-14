extends CanvasLayer
class_name GlobalUI

const DEFAULT_LABEL_SETTING = preload("uid://b8ukicki1jqhr")

@onready var main_ui: VBoxContainer = $VBox
@onready var pause_menu: Control = $PauseMenu
@onready var feedback_label: Label = $VBox/MainScreen/CenterContainer/Crosshair/Label
@onready var upper_panel: UpperPanel = $VBox/UpperPanel
@onready var main_screen: PanelContainer = $VBox/MainScreen
@onready var bottom_panel: UIBottomPanel = $VBox/BottomPanel
@onready var crosshair: TextureRect = $VBox/MainScreen/CenterContainer/Crosshair
@onready var main_menu: Control = $MainMenu
@onready var play_button: Button = $MainMenu/VBoxContainer/VBoxContainer/PlayButton
@onready var exit_button: Button = $MainMenu/VBoxContainer/VBoxContainer/ExitButton
@onready var win_screen: WinScreen = $WinScreen

const CAMERA_BOUNCING_MAX_DISTANCE: float = 0.1

signal state_changed(new_state: STATE)
signal camera_state_changed

enum STATE {
	MAIN_MENU,
	CUTSCENE,
	PLAYING,
	PAUSE,
	WIN
}
var state: STATE = STATE.MAIN_MENU:
	set(value):
		if state == value: return
		state = value
		state_changed.emit(state)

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
var ui_tweener: Tween
var main_screen_style_box: StyleBoxFlat
var upper_panel_ratio: float
var bottom_panel_ratio: float

var camera_offset_from_ground: Vector3:
	set(value):
		camera_offset_from_ground = value
var camera_tweener: Tween

func _ready() -> void:
	main_screen_style_box = main_screen.get_theme_stylebox("panel", "StyleBoxFlat")
	upper_panel_ratio = upper_panel.size_flags_stretch_ratio
	bottom_panel_ratio = bottom_panel.size_flags_stretch_ratio

	state_changed.connect(_on_state_changed)
	state_changed.emit(state)

	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if event is not InputEventKey: return
	if not event.is_pressed(): return
	if Input.is_action_just_pressed("ui_cancel"):
		if state not in [STATE.PLAYING, STATE.PAUSE]: return
		if state != STATE.PAUSE:
			state = STATE.PAUSE
		else:
			state = STATE.PLAYING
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

func _state_main_menu() -> void:
	pass

func _state_intro() -> void:
	pass

func _state_playing() -> void:
	pass

func _state_camera_lock() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _state_camera_unlock() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Animations

func play_main_menu_animation(snappy: bool = false) -> void:
	var upper_panel_element: Control = upper_panel.element_container
	upper_panel_element.hide()
	var bottom_panel_element: Control = bottom_panel.element_container
	bottom_panel_element.hide()
	if ui_tweener: ui_tweener.kill()
	ui_tweener = create_tween()
	ui_tweener.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ui_tweener.set_parallel()
	var duration: float = 0.0 if snappy else 0.5
	ui_tweener.tween_property(main_ui, "offset_transform_scale", Vector2(1.1, 1.1), duration)
	ui_tweener.tween_property(upper_panel_element, "modulate", Color(0.0, 0.0, 0.0, 0.0), 1.0)
	ui_tweener.tween_property(upper_panel, "size_flags_stretch_ratio", 0.1, duration)
	ui_tweener.tween_property(bottom_panel_element, "modulate", Color(0.0, 0.0, 0.0, 0.0), 1.0)
	ui_tweener.tween_property(bottom_panel, "size_flags_stretch_ratio", 0.1, duration)
	crosshair.hide()

func play_playing_animation(snappy: bool = false) -> void:
	var upper_panel_element: Control = upper_panel.element_container
	upper_panel_element.hide()
	var bottom_panel_element: Control = bottom_panel.element_container
	bottom_panel_element.hide()
	if ui_tweener: ui_tweener.kill()
	ui_tweener = create_tween()
	ui_tweener.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ui_tweener.set_parallel()
	var duration: float = 0.0 if snappy else 0.5
	ui_tweener.tween_property(main_ui, "offset_transform_scale", Vector2.ONE, duration)
	ui_tweener.tween_property(upper_panel, "size_flags_stretch_ratio", upper_panel_ratio, duration)
	ui_tweener.tween_property(bottom_panel, "size_flags_stretch_ratio", bottom_panel_ratio, duration)
	ui_tweener.tween_callback(upper_panel_element.show).set_delay(duration)
	ui_tweener.tween_callback(bottom_panel_element.show).set_delay(duration)
	ui_tweener.tween_property(upper_panel_element, "modulate", Color.WHITE, duration).set_delay(duration)
	ui_tweener.tween_property(bottom_panel_element, "modulate", Color.WHITE, duration).set_delay(duration)
	ui_tweener.tween_callback(crosshair.show).set_delay(duration)
	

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

# Signal

func _on_state_changed(new_state: STATE) -> void:
	match new_state:
		STATE.MAIN_MENU:
			play_main_menu_animation(true)
			#Inventory.clear_inventory()
		STATE.CUTSCENE:
			play_main_menu_animation()
		STATE.PLAYING:
			play_playing_animation()
			camera_state = CAMERA_STATE.LOCK
		STATE.PAUSE:
			play_main_menu_animation()
			camera_state = CAMERA_STATE.UNLOCK
		STATE.WIN:
			play_main_menu_animation()
			camera_state = CAMERA_STATE.UNLOCK

	get_tree().paused = new_state == STATE.PAUSE
	pause_menu.visible = new_state == STATE.PAUSE
	crosshair.visible = new_state == STATE.PLAYING


func _on_play_button_pressed() -> void:
	state = STATE.PLAYING
	main_menu.hide()

func _on_exit_button_pressed() -> void:
	get_tree().quit()
