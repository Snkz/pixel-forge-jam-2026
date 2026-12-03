extends Sprite2D
signal gamestart()
signal fishstart()
var start_tick = -1
var game_over = false
	
func _on_timer_timeout():
	gamestart.emit()
	start_tick = Time.get_ticks_msec()	
	
func _unhandled_input(event):
	if event is InputEventKey or event is InputEventMouseButton:
		if visible and event.pressed and not (event is InputEventKey and event.keycode == KEY_ESCAPE):
			visible = not visible
			var wait = 1.5
			fishstart.emit(wait)
			var timer = get_node("Timer")
			timer.timeout.connect(_on_timer_timeout)
			timer.wait_time = wait
			timer.start()
