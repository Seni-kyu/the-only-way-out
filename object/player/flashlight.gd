extends SpotLight3D
class_name Flashlight

@export var brightness_graph: Curve

signal state_changed(new_state: STATE)

var battery_life_max: float = 10.0:
	set(value):
		battery_life_max = value
		GlobalUi.bottom_panel.set_battery_max_value(value)
var battery_life: float = 10.0:
	set(value):
		battery_life = clamp(value, 0.0, battery_life_max)
		GlobalUi.bottom_panel.set_battery_value(round(value))
var battery_overused: bool = false
var drain_speed: float = 0.1
var rechange_speed: float = 1.0

enum STATE {
	ON,
	OFF
}
var state: STATE = STATE.OFF:
	set(value):
		if state == value: return
		state = value
		state_changed.emit(state)
		[_state_on, _state_off][value].call()

# Life's Cycle

func _ready() -> void:
	battery_life_max = battery_life_max

func _process(delta: float) -> void:
	if state == STATE.ON:
		if battery_life <= 0.0 or battery_overused:
			battery_overused = true
			state = STATE.OFF
			return
		battery_life -= drain_speed * delta
		
	elif state == STATE.OFF:
		if battery_life >= battery_life_max: 
			battery_life = battery_life_max
			battery_overused = false
			process_mode = Node.PROCESS_MODE_DISABLED
		battery_life += rechange_speed * delta

# External Helpers

func full_change() -> void:
	battery_life = battery_life_max

func toggle() -> void:
	match state:
		STATE.ON:
			state = STATE.OFF
		STATE.OFF:
			
			state = STATE.ON
			process_mode = Node.PROCESS_MODE_INHERIT

# State's Function

func _state_on() -> void:
	visible = true

func _state_off() -> void:
	visible = false
