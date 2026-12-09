extends TouchScreenButton

@export var input_action: StringName = ""
@export var input_double_action: StringName = ""
var min_tap_time = 0.2

var tap_timer = null
func _ready() -> void:
	tap_timer = Timer.new()
	tap_timer.one_shot = true
	tap_timer.wait_time = min_tap_time
	tap_timer.timeout.connect(_on_tap_timer_timeout)
	add_child(tap_timer)

	pressed.connect(_on_button_pressed)
	released.connect(_on_button_released)
	
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		if is_pressed():
			get_viewport().set_input_as_handled()

var action_sent = null
func _on_button_released() -> void:
	if (action_sent != null):
		print("DONE: ", action_sent)

		Input.action_release(action_sent)
		action_sent = null

func _on_button_pressed() -> void:
	if tap_timer.is_stopped():
		tap_timer.start()
	else:
		tap_timer.stop()
		do_action(input_double_action)

func _on_tap_timer_timeout() -> void:
	do_action(input_action)

func do_action(name) -> void:
	Input.action_press(name)
	print("DID: ", name)
	action_sent = name
