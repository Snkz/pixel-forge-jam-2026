extends CharacterBody2D

@export var speed: float = 100.0
@export var virtual_position = Vector2(0.0, 0.0)
@export var movement_axis = 0
@export var projectile_scene: PackedScene
@export var projectile_3d_scene: PackedScene
@onready var subviewport: SubViewport = $"../Background/SubViewportContainer/SubViewport"
@onready var camera_3d: Camera3D = $"../Background/SubViewportContainer/SubViewport/Background3D/Camera3D"
@export var center_position = Vector2(0.0, 0.0)
@export var max_distance_from_center: float = 200.0
@onready var spawn_point: Marker2D = $ProjectileMarker
@onready var animator: AnimatedSprite2D = $Sprite2D

@export var jump_force: float = 820.0
@export var gravity: float = 2000.0
@export var fall_multiplier: float = 1.4
@onready var shadow = $Shadow
@export var shadow_position = Vector2(0.0, 0.0)

@onready var audio = $"../Audio"

var y_height = 0.0
var y_velocity = 0.0
var is_grounded = true
var is_trapped = true
var is_fishing = false
var is_shooting = false
var is_caught = false
var playable_position = Vector2(0, 0)
var playable_scale = Vector2(0, 0)
@export var fish_position = Vector2(640, 1000)
@export var fish_launch_position = Vector2(640, 0)
var target_position = Vector2(0, 0)
var is_automoving = false
var start_health = 2
var health = start_health

signal bosswins()
signal fishstruggle()

func _ready() -> void:
	virtual_position = position
	center_position = position
	shadow_position = shadow.position
	animator.play(&"default")
	add_to_group("player")	
	get_parent().get_node("Ready").connect("gamestart", _on_gamestart)
	get_parent().get_node("Ready").connect("fishstart", _on_fishstart)
	get_parent().get_node("Ready").connect("gameover", _on_gameover)
	get_parent().get_node("Ready").connect("nextlevel", _on_nextlevel)
	get_parent().get_node("Boss").connect("bossnextstage", _on_bossnextstage)

	playable_position = position
	playable_scale = scale
	prelevel()

func _on_bossnextstage():
	prelevel()

func _on_gameover(win, duration):
	prelevel()
	if (win):
		visible = true
		is_automoving = true
		position.y -= 10
		target_position.y -= 10
		scale *= 0.55
	else:
		visible = false
		is_automoving = true
		health = start_health

func _on_fishstart(wait):
	is_automoving = false
	scale = playable_scale
	is_fishing = true
	visible = true
	target_position = fish_launch_position
	health = start_health

func prelevel():
	target_position = fish_position
	position = fish_position
	is_fishing = true
	visible = false
	is_caught = false
	is_trapped = true
	is_shooting = false
	is_automoving = false
	is_caught = false
	scale = playable_scale

func nextlevel():
	target_position = playable_position
	await get_tree().create_timer(0.3).timeout
	is_trapped = false
	is_shooting = false
	visible = true
	is_fishing = false
	position = playable_position

	
func _on_gamestart():
	position = fish_position
	position.y += 1000
	nextlevel()
	
func _on_nextlevel(level):
	nextlevel()	
	audio.get_node("AltSplash").play()


func on_damage(duration):
	if (is_fishing or health <= 0 or is_trapped):
		return

	audio.get_node("Hit").play()
	animator.play(&"hurt")
	is_trapped = true
	health = health - 1
	get_parent().get_node("Ready").get_node("Game/BaitIcon").play(&"one_hp")
	if (health <= 0):
		get_parent().get_node("Ready").get_node("Game/BaitIcon").play(&"no_health")
		duration = 2
		audio.get_node("PullReel").play()
		audio.get_node("Music").stop()
		fishstruggle.emit()

	get_parent().camera_shake.emit(0.025, 0.05)
	await get_tree().create_timer(duration).timeout

	if (health <= 0):
		target_position = fish_launch_position
		audio.get_node("PullReel").stop()
		audio.get_node("Reel").play()
		is_fishing = true
		bosswins.emit()
	else:
		is_trapped = false
		if animator.is_playing() and animator.animation == &"hurt":
			animator.play(&"default")


func handle_movement_input(delta, actionable) -> void:
	if is_automoving:
		audio.get_node("Running").play()
		animator.play(&"run")
		movement_axis = 1
		animator.flip_h = false
		virtual_position.x += movement_axis * speed * delta
		position.x += movement_axis * speed * delta;
		position.x = min(position.x, center_position.x + max_distance_from_center)
		position.x = max(position.x, center_position.x - max_distance_from_center)
		
	if not actionable:
		return

	var s = speed
	if (is_caught):
		s = s * 0.25

	movement_axis = Input.get_axis("left", "right")
	virtual_position.x += movement_axis * s * delta
	position.x += movement_axis * s * delta;
	position.x = min(position.x, center_position.x + max_distance_from_center)
	position.x = max(position.x, center_position.x - max_distance_from_center)

	if (movement_axis != 0.0):
		animator.play(&"run")
		animator.flip_h = (movement_axis < 0.0)
		if (is_grounded):
			if (not audio.get_node("Running").is_playing()):
				audio.get_node("Running").play()
		else:
			audio.get_node("Running").stop()
	elif animator.is_playing() and animator.animation == &"run":
		animator.play(&"default")
	else:
		audio.get_node("Running").stop()

	
func _process(delta: float) -> void:	
	var decay_speed = 10
	if (is_fishing and not is_automoving):
		position = position.lerp(target_position, 1.0 - exp(-decay_speed * delta))

func handle_shoot_input() -> void:
	if Input.is_action_just_pressed("shoot") and not is_trapped and not is_shooting and not is_caught:
		fire_at_mouse()
		get_parent().get_node("Ready").stats.strikes += 1

func fire_at_mouse() -> void:
	var projectile = projectile_scene.instantiate()
	var mouse_position = get_global_mouse_position()
	
	target_position = get_parent().get_node("Boss").global_position
	projectile.direction = global_position.direction_to(target_position)
	projectile.rotation = projectile.direction.angle()
	projectile.global_position = global_position
	
	var projectile_3d = projectile_3d_scene.instantiate()
	subviewport.add_child(projectile_3d)
	get_parent().add_child(projectile)
	animator.play(&"attack")

	assert(camera_3d)
	projectile.setup(mouse_position, camera_3d, projectile_3d)
	is_shooting = true
	get_parent().camera_shake.emit(0.015, 0.05)

	await get_tree().create_timer(0.5).timeout
	is_shooting = false
	var is_animating = animator.is_playing() and animator.animation == &"attack"
	if (is_animating):
		animator.play(&"default")

func apply_canon(duration):
	if is_fishing:
		return

	on_damage(duration)

func apply_net_trap():
	get_parent().get_node("Ready").stats.web += 1

	is_caught = true
	if (not audio.get_node("Goop").is_playing()):
		audio.get_node("Goop").play()

func free_net_trap():
	is_caught = false
	if (audio.get_node("Goop").is_playing()):
		audio.get_node("Goop").stop()

func apply_spawn_hit(spawn_duration):
	if is_fishing:
		return

	on_damage(spawn_duration)

func _physics_process(delta: float) -> void:
	var is_actionable = not is_trapped and not is_shooting
	handle_movement_input(delta, is_actionable)
	handle_jump_input(delta, is_actionable)
	move_and_slide()

func handle_jump_input(delta, actionable) -> void:
	if Input.is_action_just_pressed("jump") and is_grounded and actionable and not is_caught:
		y_velocity = jump_force
		is_grounded = false

	if Input.is_action_just_released("jump") and y_velocity > 0.0 and actionable and not is_caught:
		y_velocity *= 0.5
	
	if actionable and not is_grounded and animator.is_playing() and animator.animation == &"run":
		animator.play(&"default")

	if is_grounded or is_automoving:
		return

	var current_gravity = gravity
	if y_velocity < 0.0:
		current_gravity *= fall_multiplier

	y_velocity -= current_gravity * delta
	y_height += y_velocity * delta

	if y_height <= 0.0:
		y_height = 0.0
		y_velocity = 0.0
		is_grounded = true

	position.y = center_position.y - y_height
	shadow.position.y = shadow_position.y + y_height * 11.0
	
func _unhandled_input(event: InputEvent) -> void:
	if (event.is_pressed() and not event.device == InputEvent.DEVICE_ID_EMULATION and not event is InputEventScreenTouch):
		handle_shoot_input()
