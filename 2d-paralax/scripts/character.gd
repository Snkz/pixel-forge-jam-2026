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
var y_height = 0.0
var y_velocity = 0.0
var is_grounded = true
var is_trapped = true
var is_fishing = false
var playable_position = Vector2(0, 0)
var playable_scale = Vector2(0, 0)
@export var fish_position = Vector2(640, 1000)
@export var fish_launch_position = Vector2(640, 0)
var target_position = Vector2(0, 0)
var is_automoving = false
var health = 2

signal bosswins()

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
		scale *= 0.6
	else:
		visible = false
		is_automoving = true

func _on_fishstart(wait):
	is_automoving = false
	scale = playable_scale
	is_fishing = true
	visible = true
	target_position = fish_launch_position
	health = 2

func prelevel():
	target_position = fish_position
	position = fish_position
	is_fishing = true
	visible = false
	is_trapped = true
	is_automoving = false
	scale = playable_scale

func nextlevel():
	target_position = playable_position
	await get_tree().create_timer(0.3).timeout
	is_trapped = false
	visible = true
	is_fishing = false
	
func _on_gamestart():
	position = fish_position
	position.y += 1000
	nextlevel()
	
func _on_nextlevel(level):
	nextlevel()	

func on_damage():
	health -= 1
	get_parent().get_node("Ready").get_node("Game/BaitIcon").play(&"one_hp")

	if (health < 0):
		get_parent().get_node("Ready").get_node("Game/BaitIcon").play(&"no_health")

		animator.play(&"hurt")
		is_fishing = true
		is_trapped = true
		target_position = playable_position
		bosswins.emit()

func handle_movement_input(delta, actionable) -> void:
	if is_automoving:
		animator.play(&"run")
		movement_axis = 1
		virtual_position.x += movement_axis * speed * delta
		position.x += movement_axis * speed * delta;
		position.x = min(position.x, center_position.x + max_distance_from_center)
		position.x = max(position.x, center_position.x - max_distance_from_center)
		
	if not actionable:
		return

	movement_axis = Input.get_axis("left", "right")
	virtual_position.x += movement_axis * speed * delta
	position.x += movement_axis * speed * delta;
	position.x = min(position.x, center_position.x + max_distance_from_center)
	position.x = max(position.x, center_position.x - max_distance_from_center)

	if (movement_axis != 0.0):
		animator.play(&"run")
		animator.flip_h = (movement_axis < 0.0)
	elif animator.is_playing() and animator.animation == &"run":
		animator.play(&"default")
	
func _process(delta: float) -> void:
	# Should this be blocked while jumping
	handle_shoot_input(delta)
	
	var decay_speed = 10
	if (is_fishing and not is_automoving):
		position = position.lerp(target_position, 1.0 - exp(-decay_speed * delta))

func handle_shoot_input(delta: float) -> void:
	if Input.is_action_just_pressed("shoot") and not is_trapped:
		fire_at_mouse()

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
	is_trapped = true
	get_parent().camera_shake.emit(0.015, 0.05)
	await get_tree().create_timer(0.65).timeout
	is_trapped = false
	var is_shooting = animator.is_playing() and animator.animation == &"attack"
	if (is_shooting):
		animator.play(&"default")

func apply_canon(duration):
	if is_fishing:
		return

	animator.play(&"hurt")
	is_trapped = true
	get_parent().camera_shake.emit(0.025, 0.05)
	await get_tree().create_timer(duration).timeout
	is_trapped = false
	on_damage()

func apply_net_trap(trap_duration):
	if is_fishing:
		return
	
	animator.play(&"hurt")
	is_trapped = true
	get_parent().camera_shake.emit(0.025, 0.05)
	await get_tree().create_timer(trap_duration).timeout
	is_trapped = false
	on_damage()

func apply_spawn_hit(spawn_duration):
	if is_fishing:
		return

	animator.play(&"hurt")
	is_trapped = true
	get_parent().camera_shake.emit(0.025, 0.05)
	await get_tree().create_timer(spawn_duration).timeout
	is_trapped = false
	on_damage()

func _physics_process(delta: float) -> void:
	var is_shooting = animator.is_playing() and animator.animation == &"attack"
	var is_actionable = not is_trapped and not is_shooting

	handle_movement_input(delta, is_actionable)
	handle_jump_input(delta, is_actionable)

	move_and_slide()

func handle_jump_input(delta, actionable) -> void:
	if Input.is_action_just_pressed("jump") and is_grounded and actionable:
		y_velocity = jump_force
		is_grounded = false

	if Input.is_action_just_released("jump") and y_velocity > 0.0 and actionable:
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
	shadow.position.y = shadow_position.y + (((center_position.y - position.y) + y_height)/ shadow.scale.x)
