extends CharacterBody2D

@onready var behind_boss_markerA: Marker2D = $SpawnMarkerA
@onready var reentry_markerA: Marker2D = $SpawnMarkerAA
@onready var behind_boss_markerB: Marker2D = $SpawnMarkerB
@onready var reentry_markerB: Marker2D = $SpawnMarkerBB
@onready var web_marker: Marker2D = $WebMarker
@onready var canon_marker: Marker2D = $CanonMarker
@onready var boss_3d: AnimatedSprite3D = get_tree().get_first_node_in_group("boss_3d")

@export var urchin_scene: PackedScene
@export var web_scene: PackedScene
@export var canon_scene: PackedScene
@export var projectile_3d_scene: PackedScene
@export var web_3d_scene: PackedScene
@export var urchin_3d_scene: PackedScene

@onready var audio = $"../Audio"
@onready var subviewport: SubViewport = $"../Background/SubViewportContainer/SubViewport"
@onready var camera_3d: Camera3D = $"../Background/SubViewportContainer/SubViewport/Background3D/Camera3D"

var rng := RandomNumberGenerator.new()
var is_trapped = true
var hit_count = 0
var level = 0;
@export var special_attack_cooldown = 0.25
var special_attack = false;
var target_position = Vector3(0.0, 0.0, 0.0)
var start_position = Vector3(0.0, 0.0, 0.0)

signal bossnextstage()

func _ready() -> void:
	rng.seed = 4 # Don't keep this

	add_to_group("enemy")
	$SpawnTimer.timeout.connect(_on_urchin_timer_timeout)
	$WebTimer.timeout.connect(_on_web_timer_timeout)
	$CanonTimer.timeout.connect(_on_canon_timer_timeout)	
	get_parent().get_node("Ready").connect("gamestart", _on_gamestart)
	get_parent().get_node("Ready").connect("fishstart", _on_fishstart)
	get_parent().get_node("Ready").connect("fishfight", _on_fishfight)
	get_parent().get_node("Ready").connect("gameover", _on_gameover)
	get_parent().get_node("Ready").connect("nextlevel", _on_nextlevel)
	get_parent().get_node("Character").connect("bosswins", _on_bosswins)
	get_parent().get_node("Character").connect("fishstruggle", _on_fishstruggle)

	
	boss_3d.play("start")

	target_position = boss_3d.position
	start_position = target_position
	
func levelstart(v):
	boss_3d.play("idle")
	boss_3d.get_node("smoke").visible = false
	is_trapped = false
	hit_count = 0
	level = v
	special_attack = false
	$SpawnTimer.start()
	$WebTimer.start()
	$CanonTimer.start()
	target_position = start_position
	boss_3d.modulate = Color(1.0, 1.0 - level * 0.15 - (hit_count / 30.0) * 0.25, 1.0 - level * 0.15 - (hit_count / 30.0) * 0.25)
	$CanonTimer.wait_time = 0.9 - level * 0.2
	$WebTimer.wait_time = 2.5 - level * 0.2
	if (level < 1):
		$SpawnTimer.stop();

func _on_fishstruggle():
	clear_boss()
	boss_3d.play("pull")

	
func _on_bosswins():
	audio.get_node("Splash").play()
	audio.get_node("Ambient").play()

	clear_boss()
	
func _on_nextlevel(level):
	levelstart(level)

func _on_fishstart(wait):
	boss_3d.play("rage")

func _on_fishfight(wait):
	await get_tree().create_timer(0.5).timeout
	boss_3d.play("pull")
	audio.get_node("Reel").play()
	await get_tree().create_timer(0.4).timeout
	audio.get_node("Splash").play()

func _on_gamestart():
	levelstart(0)
	
func _on_gameover(win, duration):
	clear_boss()

	if (win):
		target_position -= Vector3(0, 10, 0)
		boss_3d.get_node("smoke").visible = true

	if (not win):
		boss_3d.play("start")

func _process(delta: float) -> void:
	var decay_speed = 0.1
	if (not is_trapped):
		decay_speed = 3

	boss_3d.position = boss_3d.position.lerp(target_position, 1.0 - exp(-decay_speed * delta))
	boss_3d.modulate = Color(1.0, 1.0 - level * 0.15 - (hit_count / 30.0) * 0.25, 1.0 - level * 0.15 - (hit_count / 30.0) * 0.25)


func clear_boss():
	boss_3d.modulate = Color(1.0, 1.0, 1.0)
	is_trapped = true
	boss_3d.get_node("smoke").visible = false
	boss_3d.play("rage")
	if (is_instance_valid(web)):
		web.queue_free()
	if (is_instance_valid(urchin)):
		urchin.queue_free()

	$SpawnTimer.stop()
	$WebTimer.stop()
	$CanonTimer.stop()

var urchin: Node2D = null
func spawn_urchin(player: Node2D) -> void:
	urchin = urchin_scene.instantiate()
	get_parent().add_child(urchin)
	var urchin_3d = urchin_3d_scene.instantiate()
	subviewport.add_child(urchin_3d)

	var rando = rng.randi() % 2 == 0
	if (rando):
		urchin.global_position = behind_boss_markerA.global_position
		urchin.setup_attack(reentry_markerA.global_position, player, camera_3d, urchin_3d)
		boss_3d.play("urchin_right")
	else:
		urchin.global_position = behind_boss_markerB.global_position
		urchin.setup_attack(reentry_markerB.global_position, player, camera_3d, urchin_3d)
		boss_3d.play("urchin_left")

	get_parent().get_node("Ready").stats.urchin += 1
	audio.get_node("Bin").play()


func _on_urchin_timer_timeout() -> void:
	if is_trapped:
		return

	var player = get_parent().character
	if (not special_attack and not urchin or not is_instance_valid(urchin)):
		special_attack = true
		spawn_urchin(player)
		await get_tree().create_timer(special_attack_cooldown).timeout
		special_attack = false
		
var web: Node2D = null
func spawn_web(player: Node2D) -> void:
	web = web_scene.instantiate()
	get_parent().add_child(web)
	var web_3d = web_3d_scene.instantiate()
	subviewport.add_child(web_3d)
	var movement_axis = Input.get_axis("left", "right")
	var target_position = player.global_position
	var offset = Vector2(1.0, 0.0) * movement_axis * 700;
	
	boss_3d.play("net_throw")
	web.launch(web_marker.global_position, target_position, player, camera_3d, web_3d, offset)
	await get_tree().create_timer(0.4).timeout
	audio.get_node("Toss").play()

func _on_web_timer_timeout() -> void:
	if is_trapped:
		return
		
	var player = get_parent().character
	if (not special_attack and not web or not is_instance_valid(web)):
		special_attack = true
		spawn_web(player)
		await get_tree().create_timer(special_attack_cooldown).timeout
		special_attack = false

var canon: Node2D = null
enum ShotType { Normal, Fast, Hell, Track }
func spawn_canon(shot_type: ShotType, player: Node2D) -> void:
	if (special_attack):
		return
	
	audio.get_node("Canon").play()
	boss_3d.play("cannon")
	canon = canon_scene.instantiate()
	get_parent().add_child(canon)
	var projectile_3d = projectile_3d_scene.instantiate()
	subviewport.add_child(projectile_3d)
	
	var shot_state = randi_range(0, ShotType.size() - 1)
	var movement_axis = Input.get_axis("left", "right")
	var target_position = player.global_position
	var offset = Vector2(0.0, 0.0)
	if (level < 1):
		shot_state = ShotType.Normal

	if (shot_state != ShotType.Fast):
		offset = Vector2(1.0, 0.25) * movement_axis * randf_range(-0.15, 0.15)

	if (shot_state == ShotType.Track):
		if (level < 2):
			shot_state = ShotType.Hell
		else:	
			offset = Vector2(1.0, 0.0) * movement_axis * 2;

	get_parent().get_node("Ready").stats.canon += 1
	audio.get_node("Canon").play()
	canon.launch(shot_state, canon_marker.global_position, target_position, player, camera_3d, projectile_3d, offset)


func _on_canon_timer_timeout() -> void:
	if is_trapped:
		return
	
	var player = get_parent().character
	spawn_canon(ShotType.Hell, player)
	
func hit_boss():
	if is_trapped:
		return
	
	hit_count += 1
	var boss_3d = get_tree().get_first_node_in_group("boss_3d")
	boss_3d.play("hurt")
	audio.get_node("Lightning").play()
	
	var target_hit_count = 10 + 10 * level	
	if (hit_count >= target_hit_count - (3 + level)):
		boss_3d.get_node("smoke").visible = true


	if (hit_count == target_hit_count):
		await get_tree().create_timer(0.25).timeout
		clear_boss()
		bossnextstage.emit()
	else:
		get_parent().camera_shake.emit(0.015, 0.05)
		await get_tree().create_timer(0.25).timeout
		if (boss_3d.is_playing() and boss_3d.animation == "hurt"):
			boss_3d.play("idle")
