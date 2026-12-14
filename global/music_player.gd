extends AudioStreamPlayer

const HORROR_TEST = preload("res://assets/sounds/horror-test.wav")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GlobalUi.state_changed.connect(_on_global_ui_state_changed)

func _on_global_ui_state_changed(new_state: GlobalUI.STATE) -> void:
	if new_state == GlobalUI.STATE.MAIN_MENU:
		stop()
