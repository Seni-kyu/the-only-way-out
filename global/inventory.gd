extends Node

signal key_items_changed(slot_idx: int, item_name: String, sprite: CompressedTexture2D, quantity: int)
signal consumable_items_changed(slot_idx: int, item_name: String, sprite: CompressedTexture2D, quantity: int)
signal invalid_item_type_changed(slot_idx: int, item_name: String, sprite: CompressedTexture2D, quantity: int)
signal item_used(slot_idx: int, item_name: String, sprite: CompressedTexture2D, quantity: int)

const KEYS = "keys"
const CONSUMABLE = "consumables"
const NAME = "name"
const SPRITE = "sprite"
const QUANTITY = "quantity"

var inventory: Dictionary[String, Array] = {
	KEYS : [{}, {}, {}, {}, {}],
	CONSUMABLE : [{}, {}, {}]
}
var visual: InventoryVisual

# Life Cycle

func _ready() -> void:
	visual.request_use_item.connect(_on_item_used)

# External Helpers

func get_item(item_type: Item.TYPE, slot_idx: int) -> Dictionary:
	return inventory[_get_type_name(item_type)][slot_idx]

func get_item_id(item_type: Item.TYPE, slot_idx: int) -> String:
	return inventory[_get_type_name(item_type)][slot_idx].get(NAME, "") as String

func get_item_sprite(item_type: Item.TYPE, slot_idx: int) -> CompressedTexture3D:
	return inventory[_get_type_name(item_type)][slot_idx].get(SPRITE, null) as CompressedTexture3D

func get_item_quantity(item_type: Item.TYPE, slot_idx: int) -> int:
	return inventory[_get_type_name(item_type)][slot_idx].get(QUANTITY, 0) as int

func try_add_item(
	item_type: Item.TYPE,
	item_name: String,
	sprite: CompressedTexture2D,
	quantity: int
) -> bool:
	var type: String = _get_type_name(item_type)
	var items: Array = inventory[type]
	for i in items.size():
		if not items[i].is_empty():
			if items[i][NAME] == item_name:
				items[i][QUANTITY] += quantity
				_get_signal_type(item_type).emit(i, item_name, sprite, items[i][QUANTITY])
				if items[i][QUANTITY] <= 0:
					remove_item(item_type, i)
				return true
		else:
			items[i] = {
				NAME : item_name,
				SPRITE: sprite,
				QUANTITY: quantity
			}
			_get_signal_type(item_type).emit(i, item_name, sprite, quantity)
			return true
	return false

func add_item_to_slot(
	item_type: Item.TYPE,
	slot_idx: int,
	item_name: String,
	sprite: CompressedTexture2D,
	quantity: int,
) -> void:
	var type: String = _get_type_name(item_type)
	var items: Array[Dictionary] = inventory[type]
	if not items[slot_idx].is_empty():
		if items[slot_idx][NAME] == item_name:
			items[slot_idx][QUANTITY] += quantity
			_get_signal_type(item_type).emit(slot_idx, item_name, sprite, quantity)
			return
	else:
		items[slot_idx] = {
			NAME : item_name,
			SPRITE: sprite,
			QUANTITY: quantity
		}
		_get_signal_type(item_type).emit(slot_idx, item_name, sprite, quantity)
		return

func remove_item(item_type: Item.TYPE, slot_idx: int) -> void:
	var type: String = _get_type_name(item_type)
	inventory[type][slot_idx] = {}
	_get_signal_type(item_type).emit(slot_idx, "", null, get_item_quantity(item_type, slot_idx))

func remove_item_by_name(item_name: String) -> void:
	for group in inventory:
		var items: Array = inventory[group]
		var i: int = 0
		for item in items:
			if item[NAME] == item_name:
				item = {}
				_get_signal_type_by_name(group).emit(i, "", null, 0)
				return
			i += 1

# Internal Helpers

func _has_item(slot: TextureRect) -> bool:
	return slot.get_child_count() > 0

func _get_type_name(type: Item.TYPE) -> String:
	match type:
		Item.TYPE.KEYS:
			return KEYS
		Item.TYPE.CONSUMABLES:
			return CONSUMABLE
	return ""

func _get_signal_type(type: Item.TYPE) -> Signal:
	match type:
		Item.TYPE.KEYS:
			return key_items_changed
		Item.TYPE.CONSUMABLES:
			return consumable_items_changed
	return invalid_item_type_changed

func _get_signal_type_by_name(type_name: String) -> Signal:
	match type_name:
		KEYS:
			return key_items_changed
		CONSUMABLE:
			return consumable_items_changed
	return invalid_item_type_changed

# Signal

func _on_item_used(item_type: Item.TYPE, id: String) -> void:
	if id == "": 
		item_used.emit("")
		return
	for group in inventory:
		for items in inventory[group]:
			if items.get(NAME, "") == id:
				item_used.emit(items.get(NAME, ""))
				try_add_item(item_type, id, null, -1)
				return
