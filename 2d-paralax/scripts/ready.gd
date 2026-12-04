extends AnimatedSprite2D
signal gamestart()
signal gameover(duration)
signal nextlevel(level)
signal fishstart(wait)

var game_started = false
var start_tick = -1
var level = 0

func _ready() -> void:
	self.play(&"start")
	get_parent().get_node("Boss").connect("bossnextstage", _on_bossnextstage)

func _on_timer_timeout():
	gamestart.emit()
	start_tick = Time.get_ticks_msec()	

func _on_bossnextstage():
	for spawned in  get_tree().get_nodes_in_group("spawn"):
		spawned.queue_free()

	for spawned in  get_tree().get_nodes_in_group("spawn"):
		print(spawned.name, is_instance_valid(spawned), "hi")
	

	await get_tree().create_timer(1.5).timeout

	level += 1
	if (level > 2):
		bossdied()
	else:
		nextlevel.emit(level)

func bossdied():
	var duration = 1
	gameover.emit(duration)
	await get_tree().create_timer(duration).timeout
	game_started = false
	visible = true
	self.play(&"start")
	
func startgame():
	# Little cinematic before triggering
	visible = false
	var wait = 1.5
	game_started = true
	fishstart.emit(wait)
	var timer = get_node("Timer")
	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = wait
	timer.start()
	level = 0

func _unhandled_input(event):
	if event is InputEventKey or event is InputEventMouseButton:
		if not game_started and event.pressed and not (event is InputEventKey and event.keycode == KEY_ESCAPE):
			startgame()
		
