extends AnimatedSprite2D
signal gamestart()
signal gameover()
signal fishstart(wait)

var game_started = false
var start_tick = -1
func _ready() -> void:
	self.play(&"start")

func _on_timer_timeout():
	gamestart.emit()
	start_tick = Time.get_ticks_msec()	
	get_parent().get_node("Boss").connect("bossdied", _on_bossdied)

func _on_bossdied():
	gameover.emit()
	self.play(&"end")

	await get_tree().create_timer(1).timeout
	game_started = false
	visible = true

	
func _unhandled_input(event):
	if event is InputEventKey or event is InputEventMouseButton:
		if not game_started and event.pressed and not (event is InputEventKey and event.keycode == KEY_ESCAPE):
			visible = not visible
			var wait = 1.5
			game_started = true
			fishstart.emit(wait)
			self.play(&"start")
			var timer = get_node("Timer")
			timer.timeout.connect(_on_timer_timeout)
			timer.wait_time = wait
			timer.start()
