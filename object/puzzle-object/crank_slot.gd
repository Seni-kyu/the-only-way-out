extends InteractiveObject

@onready var cranker_sprite: Sprite3D = $CrankerSprite

signal request_players_camera_transition(player: Player)

var cranker_sprite_tween: Tween

func action(player: Player) -> void: # Overwritten
	if accept_key_id.is_empty():
		pass
	else:
		await get_tree().process_frame
		player.state = Player.STATE.KEYS_SELECTING
		player.ask_for_key_object = self

func valid_key_action(player: Player, item_type: Item.TYPE, id: String) -> void:
	await get_tree().process_frame

	if item_type != Item.TYPE.UNASSIGN and id != "":
		Inventory.try_add_item(item_type, id, null, -1)
	#if player: player.exit_immovable_state()
	
	player.state = Player.STATE.CUTSCENE
	_animated_cranker_sprite(player)
	var audio_player: AudioStreamPlayer = SoundHandler.play_sound(SoundHandler.CRANK_ROTATE, true)
	await request_players_camera_transition
	audio_player.queue_free()

func invalid_key_action(player: Player, _item_type: Item.TYPE, _id: String) -> void:
	await get_tree().process_frame
	GlobalUi.show_interact_feedback("Key doesn't match.")
	if player: player.state = Player.STATE.CROUCH
	SoundHandler.play_sound(SoundHandler.INVALID_USE)

func _animated_cranker_sprite(player: Player) -> void:
	cranker_sprite.show()
	if cranker_sprite_tween: cranker_sprite_tween.kill()
	cranker_sprite_tween = create_tween()
	cranker_sprite_tween.set_loops()
	cranker_sprite_tween.set_parallel()
	cranker_sprite_tween.tween_property(cranker_sprite, "rotation:x", 8*PI, 2.0)
	#cranker_sprite_tween.tween_callback(func(): cranker_sprite.rotation.x = 0.0).set_delay(0.5)
	cranker_sprite_tween.tween_callback(request_players_camera_transition.emit.bind(player)).set_delay(1.4)
	cranker_sprite_tween.tween_callback(func():
		cranker_sprite_tween.kill()
		cranker_sprite.hide()
		cranker_sprite.rotation.x = 0.0
	).set_delay(1.4)
