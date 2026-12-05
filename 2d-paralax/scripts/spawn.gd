extends Area2D
@onready var screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

@export var charge_speed: float = 1200.0
@export var bg_speed: float = 200.0

@export var fall_speed: float = 15.0
@export var bg_depth = 10
@export var fg_depth = 3

@export var orbit_sensitivity: float = 0.25
@export var fg_radius: float = 7.5
@export var fg_track_y: float = 0.0
@export var track_center_3d: Vector3 = Vector3(0, 1.6, 0)

var visual_3d: Node3D
var camera_3d: Camera3D
@export var start_distance: float = 2.0 
@export var end_distance: float = 4.0
@export var arc_height: float = 150.0
var base_position = Vector2.ZERO
var total_trip_distance: float = 1.0
var target_virtual_position = Vector2.ZERO
var target_player: Node2D = null
var target_position = Vector2.ZERO
var distance_traveled = 0
var current_depth = 0
var max_distance = 1200

var direction: Vector2 = Vector2.RIGHT

var on_screen = false
var run_direction = 1.0
var spawn_side = Vector2(0.0, 0.0)

var orbit_angle = 0.0
var start_orbit_angle = 0.0
var has_hit = false

func _ready() -> void:
	visible = false
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)
	screen_notifier.screen_exited.connect(_on_screen_exited)
	screen_notifier.screen_entered.connect(_on_screen_entered)


	$AnimatedSprite2D.play(&"idle")
	add_to_group("spawn")

func _on_hit(target: Node) -> void:
	if has_hit:
		return

	if target.is_in_group("player"):
		has_hit = true
		var death_anim_duration = 0.25
		set_deferred("monitoring", false)
		if target.has_method("apply_spawn_hit"):
			target.apply_spawn_hit(death_anim_duration)

		await get_tree().create_timer(death_anim_duration).timeout
		if is_instance_valid(self):
			destroy_projectile()

func setup_attack(spawn, player, cam_3d, mesh_3d) -> void:
	spawn_side = spawn
	target_player = player
	camera_3d = cam_3d
	visual_3d = mesh_3d
	visual_3d.hide()
	base_position = spawn_side
	run_direction = 1.0 if spawn.x >= target_player.center_position.x else -1.0
	current_depth = bg_depth

	var player_dist = target_player.virtual_position.x - target_player.center_position.x
	var player_angle = deg_to_rad(player_dist * orbit_sensitivity)
	start_orbit_angle = player_angle + PI
	orbit_angle = start_orbit_angle
	update_3d_visual(on_screen)
	await get_tree().create_timer(0.4).timeout
	visible = true
	visual_3d.show()

	

func _on_screen_entered() -> void:
	if (get_camera_proximity(50)):
		on_screen = true
		var target_y = target_player.center_position.y 
		global_position = Vector2(global_position.x, target_y)
		run_direction = sign(target_player.global_position.x - global_position.x)
		target_virtual_position = target_player.virtual_position
		if run_direction == 0:
			run_direction = -1.0	

var exited_count = 0
func _on_screen_exited() -> void:
	on_screen = false
	if (exited_count > 0):
		destroy_projectile()
	exited_count += 1

func _process(delta: float) -> void:
	if has_hit:
		return

	update_3d_visual(on_screen or get_camera_proximity(50))

func _physics_process(delta: float) -> void:
	if has_hit:
		return

	if (not on_screen):
		var angular_speed = deg_to_rad(bg_speed * orbit_sensitivity)
		orbit_angle += run_direction * angular_speed * delta
		distance_traveled += bg_speed * delta
	else:
		var virtual_position = target_player.virtual_position - target_virtual_position
		global_position.x -= virtual_position.x * 8
		global_position.x += run_direction * charge_speed * delta
		target_virtual_position = target_player.virtual_position

		
		
	update_3d_visual(on_screen)

func destroy_projectile():
	if is_instance_valid(visual_3d):
		visual_3d.queue_free()
	queue_free()

func get_camera_proximity(angle):
	var cam_direction = camera_3d.global_position - track_center_3d
	var cam_angle = atan2(cam_direction.x, cam_direction.z)
	var angle_diff = abs(angle_difference(orbit_angle, cam_angle))
	if (angle_diff <= deg_to_rad(angle)):
		return 1.0
	return 0.0

func update_3d_visual(screen):
	if (not screen):
		visual_3d.global_position.x = track_center_3d.x + sin(orbit_angle) * fg_radius
		visual_3d.global_position.z = track_center_3d.z + cos(orbit_angle) * fg_radius
		visual_3d.global_position.y = track_center_3d.y + fg_track_y

		if not camera_3d.is_position_behind(visual_3d.global_position):
			var screen_pos = camera_3d.unproject_position(visual_3d.global_position)
			global_position = get_canvas_transform().affine_inverse() * screen_pos
	else:
		var screen_pos = get_canvas_transform() * global_position
		visual_3d.global_position = camera_3d.project_position(screen_pos, 1.5)
	
