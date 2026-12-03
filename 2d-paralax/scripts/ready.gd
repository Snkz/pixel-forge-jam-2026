extends Sprite2D
signal gamestart()
var start_tick = -1
var game_over = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var timer = get_node("Timer")
	timer.timeout.connect(_on_timer_timeout)
	var wait = 1.5
	timer.wait_time = wait
	timer.start()
	
func _on_timer_timeout():
	visible = not visible
	gamestart.emit()
	start_tick = Time.get_ticks_msec()	
