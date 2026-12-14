extends Item

func pick_up() -> void: # Overwritten
	queue_free()
	GlobalUi.bottom_panel.flashlight_picked_up.emit()
	GlobalUi.show_interact_feedback("Press V to toggle Flashlight")
	SoundHandler.play_sound(SoundHandler.JUMPSCARE_1)
	SoundHandler.play_sound(SoundHandler.JUMPSCARE_2)
	SoundHandler.play_sound(SoundHandler.JUMPSCARE_3)
