extends Control
class_name WinScreen

var time: float = 0.0
@onready var time_label: Label = $VBox/Label3
@onready var main_menu_button: Button = $VBox/MainMenuButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	main_menu_button.process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	time += 1.0 * delta

func _input(event: InputEvent) -> void:
	if event is not InputEventKey: return
	if not event.is_pressed(): return
	
func show_result() -> void:
	show()
	var minutes: int = floor(time / 60)
	var seconds: int = int(time) % 60
	time_label.text = "%02d:%02d" % [minutes, seconds]

func _on_global_ui_state_changed(new_state: GlobalUI.STATE) -> void:
	process_mode = Node.PROCESS_MODE_INHERIT if new_state == GlobalUi.STATE.PLAYING else Node.PROCESS_MODE_DISABLED
	if new_state == GlobalUi.STATE.MAIN_MENU:
		hide()
		time = 0.0
	elif new_state == GlobalUi.STATE.WIN:
		show_result()

func _on_main_menu_button_pressed() -> void:
	get_tree().reload_current_scene()
	GlobalUi.state = GlobalUi.STATE.MAIN_MENU
	GlobalUi.main_menu.show()
