extends InteractiveObject

func action(player: Player) -> void: # Overwritten
	await get_tree().process_frame
	player.state = Player.STATE.KEYS_SELECTING
	player.ask_for_key_object = self

func valid_key_action(player: Player, item_type: Item.TYPE, id: String) -> void:
	await get_tree().process_frame
	if item_type != Item.TYPE.UNASSIGN and id != "":
		Inventory.try_add_item(item_type, id, null, -1)
	if player: player.state = Player.STATE.CROUCH
	GlobalUi.hide_interact_feedback()
	queue_free()
