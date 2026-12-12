extends InteractiveObject

@export_file() var item_order: Array[String]
@export var item_per_period: Array[int]

@onready var animation_player: AnimationPlayer = $crate/AnimationPlayer
@onready var timer: Timer = $Timer

var item_period: int = 0:
	set(value):
		if value >= item_per_period.size():
			value = 0
		item_period = value
var current_item_idx: int = 0:
	set(value):
		if value >= item_order.size():
			value = 0
		current_item_idx = value
var current_item_recieve: int = 0

func _ready() -> void:
	super._ready()
	if item_per_period.reduce(func(a, b): return a + b) != item_order.size():
		print("Crate: Item that suppose to be recieve and its quantity doesn't match")

func action(player: Player) -> void: # Overwritten
	if accept_key_id.is_empty():
		toggle()
	else:
		await get_tree().process_frame
		player.state = Player.STATE.KEYS_SELECTING
		player.ask_for_key_object = self

func valid_key_action(player: Player, item_type: Item.TYPE, id: String) -> void:
	await get_tree().process_frame

	if item_type != Item.TYPE.UNASSIGN and id != "":
		Inventory.try_add_item(item_type, id, null, -1)
	if player: player.state = Player.STATE.IDLE

	current_item_recieve = item_per_period[item_period]
	open()
	spawn_items()

func spawn_items() -> void:
	var item_path: String = item_order[current_item_idx]
	var new_item: Item = (load(item_path) as PackedScene).instantiate() as Item
	add_child(new_item)
	var tween: Tween = new_item.create_tween()
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_property(new_item, "position:y", 0.3, 0.5)
	new_item.picked_up.connect(_on_item_picked_up)

func toggle() -> void:
	if state in [STATE.ACTIVATING, STATE.DEACTIVATING]: return
	if state == STATE.DEACTIVATE: open()
	elif state == STATE.ACTIVATE: close()

func open() -> void:
	animation_player.play("open")
	state = STATE.ACTIVATING

func close() -> void:
	animation_player.play("close")
	state = STATE.DEACTIVATING
	timer.start()

func _on_item_picked_up() -> void:
	current_item_recieve -= 1
	current_item_idx += 1
	if current_item_recieve > 0:
		spawn_items()
	else:
		close()
		item_period += 1

func _on_timer_timeout() -> void:
	if state == STATE.ACTIVATING:
		state = STATE.ACTIVATE
	elif state == STATE.DEACTIVATING:
		state = STATE.DEACTIVATE
