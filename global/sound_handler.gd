extends Node

const ACTIVATED = preload("res://assets/sounds/activated.wav")
const ACTIVATING = preload("res://assets/sounds/activating.wav")
const SELECTED = preload("res://assets/sounds/select.wav")
const VALID_USE = preload("res://assets/sounds/valid_use.wav")
const INVALID_USE = preload("res://assets/sounds/invalid_use.wav")
const ITEM_PICKED_UP = preload("res://assets/sounds/item_picked_up.wav")
const CRANK_ROTATE = preload("res://assets/sounds/crank_rotate.wav")
const SLOT_MACHINE_NOT_HIT = preload("res://assets/sounds/slot_machine_not_hit.wav")
const SLOT_MACHINE_HIT_1 = preload("res://assets/sounds/slot_machine_hit_1.wav")
const SLOT_MACHINE_HIT_2 = preload("res://assets/sounds/slot_machine_hit_2.wav")
const SLOT_STOPPED = preload("res://assets/sounds/slot_stopped.wav")
const SLOT_MACHINE_ROLLING = preload("res://assets/sounds/slot_machine_rolling.wav")
const FOOTSTEP = preload("res://assets/sounds/footstep.wav")
const ITEM_SELECTION = preload("res://assets/sounds/item_selection.wav")
const JUMPSCARE_1 = preload("uid://batvldnd3a6ky")
const JUMPSCARE_2 = preload("uid://fcoavsqw845x")
const JUMPSCARE_3 = preload("uid://dsygo51kfsxlm")

func play_sound(audio_stream: AudioStream, repeat: bool = false) -> AudioStreamPlayer:
	var audio_player: AudioStreamPlayer = AudioStreamPlayer.new()
	audio_player.stream = audio_stream
	if not repeat: audio_player.finished.connect(audio_player.queue_free)
	add_child(audio_player)
	audio_player.play()
	return audio_player

func play_3d_sound(audio_stream: AudioStream, position: Vector3, repeat: bool = false) -> AudioStreamPlayer3D:
	var audio_player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	audio_player.stream = audio_stream
	if not repeat: audio_player.finished.connect(audio_player.queue_free)
	add_child(audio_player)
	audio_player.global_position = position
	audio_player.play()
	return audio_player
