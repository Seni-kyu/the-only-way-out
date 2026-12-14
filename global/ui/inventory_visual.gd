extends Container
class_name InventoryVisual

@export var type: Item.TYPE = Item.TYPE.UNASSIGN
@export var minimum_size: Vector2 = Vector2(20.0, 20.0)
@export var slot_list: Array[TextureRect]

@export var item_name_label: Label

signal request_use_item(item_type: Item.TYPE, id: String)

const BORDER_SELECTED = preload("res://assets/sprite/border-selected.png")
const BORDER = preload("res://assets/sprite/border.png")

const SLOT_BOX_BORDER_SIDE: float = 3.0

enum STATE {
	IDLE,
	SELECTION,
}
var state: STATE = STATE.IDLE:
	set(value):
		if state == value: return
		state = value
		[_state_idle, _state_selection][state].call()

var item_name_list: Array[String] = []
var item_visual_list: Array[TextureRect] = []
var label_list: Array[Label]
var item_quantity_list: Array[int] = []

var is_selection_activating: bool = false
var cursor_slot: int = -1:
	set(value):
		if state != STATE.SELECTION: return
		if cursor_slot != -1: _set_slot_selection(cursor_slot, false)
		if value < 0:
			value = slot_list.size() -1
		elif value > slot_list.size() -1:
			value = 0
		cursor_slot = value
		item_name_label.text = _get_item_name(slot_list[cursor_slot])
		_set_slot_selection(cursor_slot, true)

func _ready() -> void:
	for i in range(slot_list.size()):
		item_name_list.append("")
		item_quantity_list.append(0)
		item_visual_list.append(null)
		label_list.append(null)
	Inventory._get_signal_type(type).connect(_on_item_changed)
	if type == Item.TYPE.KEYS: Inventory.visual = self

func _input(event: InputEvent) -> void:
	if state != STATE.SELECTION: return
	if not event.is_pressed(): return
	if event is InputEventKey:
		if Input.is_action_just_pressed("move_left"):
			cursor_slot -= 1
			SoundHandler.play_sound(SoundHandler.SELECTED)
		elif Input.is_action_just_pressed("move_right"):
			cursor_slot += 1
			SoundHandler.play_sound(SoundHandler.SELECTED)
		elif Input.is_action_just_pressed("action_interact"):
			request_use_item.emit(type, Inventory.get_item_id(type, cursor_slot))

# External Helpers

func set_selection(value: bool) -> void:
	if type == Item.TYPE.CONSUMABLES:return
	state = STATE.IDLE if !value else STATE.SELECTION

# Internal Helpers

func _create_item_visual(slot_idx: int, item_name: String, sprite: CompressedTexture2D) -> void:
	var slot: TextureRect = slot_list[slot_idx]
	var new_texture_rect: TextureRect = TextureRect.new()
	slot.add_child(new_texture_rect)
	new_texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	new_texture_rect.custom_minimum_size = minimum_size
	new_texture_rect.texture = sprite
	new_texture_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	#new_texture_rect.size = Vector2(20.0, 20.0)
	new_texture_rect.position = Vector2(2.0, 2.0)
	new_texture_rect.name = item_name
	item_name_list[slot_idx] = item_name
	item_visual_list[slot_idx] = new_texture_rect

func _create_label_visual(slot_idx: int, quantity: int) -> void:
	var slot: TextureRect = slot_list[slot_idx]
	if not slot:
		push_error("%s (Inventory Visual): Couldn't add label when the item's visual hasn't created.")
		return
	var new_label: Label = Label.new()
	new_label.label_settings = GlobalUi.get_default_label_setting()
	item_visual_list[slot_idx].add_child(new_label)
	new_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	new_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	new_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	new_label.size = minimum_size
	new_label.text = str(quantity)
	new_label.visible = quantity > 1
	label_list[slot_idx] = new_label
	item_quantity_list[slot_idx] = quantity

func _remove_item(slot_idx: int) -> void:
	var slot: TextureRect = slot_list[slot_idx]
	if not _has_item(slot): return
	item_name_list[slot_idx] = ""
	item_visual_list[slot_idx].queue_free()
	item_visual_list[slot_idx] = null
	label_list[slot_idx] = null
	item_quantity_list[slot_idx] = 0

# Internal Helpers

func _has_item(slot: TextureRect) -> bool:
	return slot.get_child_count() > 0

func _get_item_name(slot: TextureRect) -> String:
	if _has_item(slot):
		return slot.get_child(0).name
	else:
		return "empty"

func _set_slot_selection(slot_idx: int, is_selected: bool) -> void:
	slot_list[slot_idx].texture = BORDER_SELECTED if is_selected else BORDER

func _clear_all_selection() -> void:
	for slot in slot_list:
		slot.texture = BORDER

# State's Function

func _state_idle() -> void:
	cursor_slot = -1
	_clear_all_selection()
	item_name_label.text = "Keys"

func _state_selection() -> void:
	cursor_slot = 0
	SoundHandler.play_sound(SoundHandler.ITEM_SELECTION)

# Signal

func _on_item_changed(
	slot_idx: int, 
	item_name: String, 
	sprite: CompressedTexture2D, 
	quantity: int
) -> void:
	var slot: TextureRect = slot_list[slot_idx]
	var item_added: bool = false
	if _has_item(slot):
		if _get_item_name(slot) == item_name:
			item_quantity_list[slot_idx] = quantity
			label_list[slot_idx].text = str(quantity)
			label_list[slot_idx].visible = quantity > 1
			if quantity <= 0:
				_remove_item(slot_idx)
	else:
		_create_item_visual(slot_idx, item_name, sprite)
		_create_label_visual(slot_idx, quantity)
	if item_added: return
