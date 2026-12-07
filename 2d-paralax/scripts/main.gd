extends Node2D

@onready var character: CharacterBody2D = $Character
@onready var cam_3d: Camera3D = $Background/SubViewportContainer/SubViewport/Background3D/Camera3D

@export var start_radius: float = 4.0
@export var orbit_radius: float = 8.0
@export var start_height: float = 2
@export var camera_height: float = 2

@export var orbit_sensitivity: float = 0.25

@export var max_camera_shake_offset = Vector2(100, 75) 
@export var max_camera_roll = 0.1 

@onready var audio = $Audio

var rng = RandomNumberGenerator.new()
var game_time = 0.0
var camera_shake_lifetime = 0
var camera_shake_strength = 0
var offset = Vector2(0, 0)
var current_orbit = 0
var target_orbit = 0
var current_height = 0
var target_height = 0

signal camera_shake(a, b)

func do_camera_shake(strength) -> void:
	var amount = pow(strength, 2)
	#rotation = max_camera_roll * amount * randf_range(-1.0, 1.0)
	cam_3d.h_offset = max_camera_shake_offset.x * amount * randf_range(-1.0, 1.0)
	cam_3d.v_offset = max_camera_shake_offset.y * amount * randf_range(-1.0, 1.0)

func clear_camera_shake():
	rotation = 0
	camera_shake_strength = 0;
	cam_3d.h_offset = 0
	cam_3d.v_offset = 0
	
func _on_camera_shake(strength, lifetime) -> void:
	camera_shake_lifetime = max(camera_shake_lifetime, lifetime)
	camera_shake_strength = max(camera_shake_strength, strength)

func _ready() -> void:
	current_orbit = start_radius
	target_orbit = current_orbit
	current_height = start_height
	target_height = start_height
	connect("camera_shake", _on_camera_shake)
	get_node("Ready").connect("gamestart", _on_gamestart)
	get_node("Ready").connect("gameover", _on_gameover)
	get_node("Ready").connect("nextlevel", _on_nextlevel)

	get_node("Ready").connect("fishstart", _on_fishstart)
	get_node("Ready").connect("fishfight", _on_fishfight)

	get_node("Boss").connect("bossnextstage", _on_bossnextstage)
	audio.get_node("Ambient").play()

func _on_bossnextstage():
	target_height = start_height
	target_orbit = 4.0
	camera_shake.emit(0.035, 0.25)
	audio.get_node("Horn").play()


func _on_gameover(win, duration):
	if (win):
		target_orbit = 9.0
		target_height = 4.0
		camera_shake.emit(0.035, duration)
		audio.get_node("Sinking").play()

	else:
		target_height = start_height
		target_orbit = 4.0
		audio.get_node("AltSplash").play()


func _on_gamestart():
	target_orbit = orbit_radius
	target_height = camera_height
	camera_shake.emit(0.035, 0.25)
	audio.get_node("Ambient").stop()

	if (not audio.get_node("Music").is_playing()):
			audio.get_node("Music").play()


func _on_nextlevel(level):
	target_orbit = orbit_radius
	target_height = camera_height
	camera_shake.emit(0.025, 0.15)
		
func _on_fishstart(wait):
	target_height = camera_height + 2 
	target_orbit = start_radius
	camera_shake.emit(0.025, 0.15)
	audio.get_node("Ambient").stop()
	if (not audio.get_node("Music").is_playing()):
		audio.get_node("Music").play()

	
func _on_fishfight(wait):
	audio.get_node("Reel").play()
	camera_shake.emit(0.025, 0.15)
	await get_tree().create_timer(1.25).timeout
	audio.get_node("Splash").play()

	
func _process(delta: float) -> void:
	var decay_speed = 5
	current_orbit = lerp(current_orbit, target_orbit, 1.0 - exp(-decay_speed * delta))
	current_height = lerp(current_height, target_height, 1.0 - exp(-decay_speed * delta))

	var dist_from_center: float = character.virtual_position.x - character.center_position.x
	var angle_deg: float = dist_from_center * orbit_sensitivity
	var angle_rad: float = deg_to_rad(angle_deg)

	cam_3d.position.x = sin(angle_rad) * current_orbit
	cam_3d.position.z = cos(angle_rad) * current_orbit
	cam_3d.position.y = current_height
	cam_3d.look_at(Vector3(0, 0, 0), Vector3.UP)

	if camera_shake_lifetime > 0:
		do_camera_shake(camera_shake_strength)
		camera_shake_lifetime -= delta
	else:
		camera_shake_lifetime = 0;
		clear_camera_shake()
	
func _unhandled_input(event):
	if OS.get_name() == "Web":
		return
		
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			get_tree().quit()
