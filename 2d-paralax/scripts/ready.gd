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
var visible_ratio = 0
var stats = {
	strikes = 0,
	canon = 0,
	web = 0,
	urchin = 0,
	attempt = 0,
	time = 0,
}

@export var duration_seconds: float = 0.4

func _process(delta: float) -> void:
	if visible_ratio < 1.0:
		visible_ratio += delta / duration_seconds
	
	var wt = $Win/Time.visible and $Win/Time.visible_ratio < 1.0
	var wa = $Win/Attempts.visible and $Win/Attempts.visible_ratio < 1.0
	var wc = $Win/Canon.visible and $Win/Canon.visible_ratio < 1.0
	var wu = $Win/Urchin.visible and $Win/Urchin.visible_ratio < 1.0
	var ws = $Win/Strikes.visible and $Win/Strikes.visible_ratio < 1.0
	var ww = $Win/Web.visible and $Win/Web.visible_ratio < 1.0

	if (ws):
		$Win/Strikes.visible_ratio = visible_ratio
	if (wc):
		$Win/Canon.visible_ratio = visible_ratio
	if (ww):
		$Win/Web.visible_ratio = visible_ratio
	if (wu):
		$Win/Urchin.visible_ratio = visible_ratio
	if (wa):
		$Win/Attempts.visible_ratio = visible_ratio
	if (wt):
		$Win/Time.visible_ratio = visible_ratio

func _ready() -> void:
	visible_ratio = 0.0
	$Intro.visible = true
	$Game.visible = false
	$Win.visible = false
	$Lose.visible = false
	get_parent().get_node("Boss").connect("bossnextstage", _on_bossnextstage)
	get_parent().get_node("Character").connect("bosswins", _on_bosswins)
	$Intro/Button.visible = false
	$Lose/Button.pressed.connect(_on_button_pressed)
	$Intro/Button.pressed.connect(_on_button_pressed)
	await get_tree().create_timer(0.25).timeout

	get_tree().get_first_node_in_group("vfx_warmer").visible = false

	var timer = get_node("Timer")
	timer.timeout.connect(_on_timer_timeout)
	await get_tree().create_timer(1).timeout

	
	game_started = false
	$Intro/Button.visible = true

	
	stats.time = 0
	stats.strikes = 0
	stats.canon = 0
	stats.web = 0
	stats.urchin = 0
	stats.attempt = 0

func _on_timer_timeout():
	gamestart.emit()
	start_tick = Time.get_ticks_msec()	
	stats.time = start_tick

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

	await get_tree().create_timer(1).timeout
	$Lose/Button/Sprite2D.modulate = Color(1.0, 1.0, 1.0)
	$Intro/Button/Sprite2D.modulate = Color(1.0, 1.0, 1.0)
	$Lose/Button.visible = true

	stats.attempt = stats.attempt + 1
	game_started = false
	
func bossdied():
	if not game_started:
		return

	$Win/Strikes.visible_ratio = 0;
	$Win/Canon.visible_ratio = 0;
	$Win/Web.visible_ratio = 0;
	$Win/Urchin.visible_ratio = 0;
	$Win/Attempts.visible_ratio = 0;
	$Win/Time.visible_ratio = 0;
	
	$Win/Strikes.visible = false;
	$Win/Canon.visible = false;
	$Win/Web.visible = false;
	$Win/Urchin.visible = false;
	$Win/Attempts.visible = false;
	$Win/Time.visible = false;

	var duration = 4
	gameover.emit(true, duration)
	await get_tree().create_timer(duration).timeout
	
	$Intro.visible = false
	$Game.visible = false
	$Win.visible = true
	$Lose.visible = false
	await get_tree().create_timer(0.25).timeout
	
	visible_ratio = 0.0
	$Win/Strikes.visible = true;
	$Win/Strikes.text = "Lightning Strikes: " + String.num(stats.strikes, 0)
	await get_tree().create_timer(0.5).timeout

	visible_ratio = 0.0
	$Win/Canon.visible = true;
	$Win/Canon.text = "Canon Dodges: " + String.num(stats.canon, 0)
	await get_tree().create_timer(0.5).timeout

	visible_ratio = 0.0
	$Win/Web.visible = true;
	$Win/Web.text = "Nets caught in: " + String.num(stats.web, 0)
	await get_tree().create_timer(0.5).timeout

	visible_ratio = 0.0
	$Win/Urchin.visible = true;
	$Win/Urchin.text = "Urchins jumped: " + String.num(stats.urchin, 0)
	await get_tree().create_timer(0.5).timeout
	
	visible_ratio = 0.0
	$Win/Attempts.visible = true;
	$Win/Attempts.text = "Jellyfish Lost: " + String.num(stats.attempt, 0)
	await get_tree().create_timer(0.5).timeout

	visible_ratio = 0.0
	$Win/Time.visible = true;
	$Win/Time.text = "Time: " + String.num((Time.get_ticks_msec() - stats.time)/1000.0, 2) + " s"

	await get_tree().create_timer(0.5).timeout

	game_started = false
	stats.time = 0
	stats.strikes = 0
	stats.canon = 0
	stats.web = 0
	stats.urchin = 0
	stats.attempt = 0
	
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
	timer.wait_time = wait
	timer.start()
	level = 0
	
	$Intro.visible = false
	$Win.visible = false
	$Lose.visible = false
	await get_tree().create_timer(2).timeout
	$Game.visible = true

func _on_button_pressed():
	if not game_started:
		$Lose/Button/Sprite2D.modulate = Color(0.5, 0.5, 0.5)
		$Intro/Button/Sprite2D.modulate = Color(0.5, 0.5, 0.5)
		startgame()
	
func _unhandled_input(event):
	if $Intro.visible == true or $Lose.visible == true:
		return

	if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
		if not game_started and event.pressed and not (event is InputEventKey and event.keycode == KEY_ESCAPE):
			startgame()
