extends Control

@onready var resume: Button = $Panel/VBox/Resume
@onready var main_menu_button: Button = $Panel/VBox/MainMenuButton

func _on_resume_pressed() -> void:
	GlobalUi.state = GlobalUi.STATE.PLAYING

func _on_main_menu_button_pressed() -> void:
	get_tree().reload_current_scene()
	GlobalUi.state = GlobalUi.STATE.MAIN_MENU
	GlobalUi.main_menu.show()
