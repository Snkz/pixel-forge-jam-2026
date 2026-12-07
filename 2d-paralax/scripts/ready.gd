extends AnimatedSprite2D
signal gamestart()
signal gameover(duration)
signal nextlevel(level)
signal fishstart(wait)
signal fishfight(wait)

@onready var audio = $"../Audio"

var game_started = true
var start_tick = -1
var level = 0

func _ready() -> void:
	$Intro.visible = true
	$Game.visible = false
	$Win.visible = false
	$Lose.visible = false
	get_parent().get_node("Boss").connect("bossnextstage", _on_bossnextstage)
	get_parent().get_node("Character").connect("bosswins", _on_bosswins)

	await get_tree().create_timer(1.5).timeout
	game_started = false

func _on_timer_timeout():
	gamestart.emit()
	start_tick = Time.get_ticks_msec()	

func _on_bossnextstage():
	for spawned in  get_tree().get_nodes_in_group("spawn"):
		spawned.queue_free()

	$Intro.visible = false
	$Game.visible = false
	$Win.visible = false
	$Lose.visible = false
	await get_tree().create_timer(1.5).timeout

	level += 1
	if level == 0:
		$Game/bossdial.play(&"boss_level_1")
	if level == 1:
		$Game/bossdial.play(&"boss_level_2")
	if level == 2:
		$Game/bossdial.play(&"boss_level_3")

	if (level > 2):
		bossdied()
	else:
		$Game.visible = true
		nextlevel.emit(level)
		

func _on_bosswins():
	if level > 2 or not game_started:
		return
	
	for spawned in  get_tree().get_nodes_in_group("spawn"):
		spawned.queue_free()

	$Intro.visible = false
	$Game.visible = false
	$Win.visible = false
	$Lose.visible = false

	await get_tree().create_timer(1).timeout

	var duration = 4
	gameover.emit(false, duration)
	$Lose/Button.visible = false
	$Lose/Flash.visible = true

	await get_tree().create_timer(0.25).timeout

	$Lose.visible = true
	$Intro.visible = false
	$Game.visible = false
	$Win.visible = false
	
	
	$Lose/Flash.play(&"default")
	audio.get_node("Flash").play()
	await get_tree().create_timer(0.1).timeout
	$Lose/Flash.visible = false

	await get_tree().create_timer(duration).timeout
	$Lose/Button.visible = true

	game_started = false
	
func bossdied():
	if not game_started:
		return

	var duration = 4
	gameover.emit(true, duration)
	await get_tree().create_timer(duration).timeout
	
	$Intro.visible = false
	$Game.visible = false
	$Win.visible = true
	$Lose.visible = false
	await get_tree().create_timer(0.25).timeout
	game_started = false
	
func startgame():
	game_started = true
	
	$Game/bossdial.play(&"boss_level_1")
	$Intro/SpeedDial.play(&"caught")
	$Game/BaitIcon.play(&"full_health")

	$Win.visible = false
	$Lose.visible = false
	var wait = 1
	fishfight.emit(wait)
	await get_tree().create_timer(wait).timeout
	fishstart.emit(wait)
	var timer = get_node("Timer")
	timer.timeout.connect(_on_timer_timeout)
	timer.wait_time = wait
	timer.start()
	level = 0
	
	$Intro.visible = false
	$Win.visible = false
	$Lose.visible = false
	await get_tree().create_timer(2).timeout
	$Game.visible = true

func _unhandled_input(event):
	if event is InputEventKey or event is InputEventMouseButton:
		if not game_started and event.pressed and not (event is InputEventKey and event.keycode == KEY_ESCAPE):
			startgame()
