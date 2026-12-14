extends RayCast3D
class_name InteractDectector

signal interactive_object_detected(object: InteractiveObject)
signal item_object_detected(object: Item)
signal request_trigger_object(object: InteractiveObject)
signal request_pick_up_item(item: Item)

var interactive_object: InteractiveObject
var item: Item

func _input(event: InputEvent) -> void:
	if not _is_cursoring(): return
	if event is InputEventKey:
		if Input.is_action_just_pressed("action_interact"):
			if item: request_pick_up_item.emit(item)
			elif interactive_object: request_trigger_object.emit(interactive_object)

func _process(_delta: float) -> void:
	if is_colliding():
		if get_collider() is not CollisionObject3D: return
		var colliding_object: CollisionObject3D = get_collider()
		if colliding_object is InteractiveObject:
			if interactive_object != colliding_object:
				interactive_object = colliding_object
				item = null
				interactive_object_detected.emit(interactive_object)
				interactive_object.selected.emit()
		elif colliding_object is Item:
			if item != colliding_object:
				item = colliding_object
				interactive_object = null
				item_object_detected.emit(item)
				item.selected.emit()
	else:
		if interactive_object: 
			interactive_object.unselected.emit()
			interactive_object = null
		if item: 
			item.unselected.emit()
			item = null

# Internal Helpers

func _is_cursoring() -> bool:
	return item or interactive_object
