extends Area2D
@onready var screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

@export var speed: float = 200.0
@export var windup_time: float = 0.1
@export var canon_duration: float = 0.1
@export var lifetime: float = 10.0
@export var start_distance: float = 1.0 
@export var end_distance: float = 5.0
@export var arc_height: float = 150.0
var base_position = Vector2.ZERO
var total_trip_distance: float = 1.0
var target_virtual_position = Vector2.ZERO
var target_player: Node2D = null
var target_position = Vector2.ZERO
var is_moving = false
var has_hit = false
var has_woundup = false;
var distance_traveled = 0.0
var starting_scale = 1
var direction = Vector2.ZERO
var max_distance = 1000.0
var target_offset = Vector2.ZERO


var visual_3d: Node3D
var camera_3d: Camera3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	screen_notifier.screen_exited.connect(_on_screen_exited)
	starting_scale = scale
	scale = starting_scale * clamp(0, 0.75, 1.0)
	add_to_group("spawn")

func _on_screen_exited() -> void:
	destroy_projectile()
	
enum ShotType { Normal, Fast, Hell, Track}
func launch(shot_type, start_pos, target_pos, player, cam_3d, mesh_3d, offset) -> void:
	target_offset = offset
	camera_3d = cam_3d
	visual_3d = mesh_3d
	global_position = start_pos
	base_position = start_pos
	target_player = player
	target_virtual_position = player.virtual_position + offset
	target_position = target_pos + offset

	var target_world_position = get_canvas_transform().affine_inverse() * target_position
	max_distance = global_position.distance_to(target_world_position)
	update_3d_visual()

	if windup_time > 0.0:
		await get_tree().create_timer(windup_time).timeout

	target_position.y += 300
	total_trip_distance = max(base_position.distance_to(target_position), 1.0)
	direction = global_position.direction_to(target_position)
	match shot_type:
		ShotType.Normal:
			arc_height = 280.0
		ShotType.Fast:
			arc_height = 100.0
		ShotType.Hell:
			arc_height = 500.0 
		ShotType.Track:
			arc_height = 200.0 
			visual_3d.play("special")

	if is_instance_valid(self):
		is_moving = true
	
	has_woundup = true
	_start_lifetime_timer()

func _start_lifetime_timer() -> void:
	await get_tree().create_timer(lifetime).timeout
	if is_instance_valid(self) and not has_hit:
		destroy_projectile()

func _process(delta: float) -> void:
	var progress = clamp(distance_traveled / 100, 0.0, 1.0)
	update_3d_visual()

func _physics_process(delta: float) -> void:
	if is_instance_valid(target_player):
		var virtual_position = target_player.virtual_position - target_virtual_position
		if has_woundup:
			base_position.x -= virtual_position.x * (1.0 / 0.38)
			target_position.x -= virtual_position.x * (1.0 / 0.38) 
			target_virtual_position = target_player.virtual_position + target_offset

	if is_moving:
		distance_traveled += speed * delta
		base_position = base_position.move_toward(target_position, speed * delta)

		var progress = clamp(distance_traveled / total_trip_distance, 0.0, 1.0)
		var y_arc_offset = -4.0 * arc_height * progress * (1.0 - progress)

		global_position = base_position + Vector2(0, y_arc_offset)

	if base_position.is_equal_approx(target_position):
		is_moving = false
		destroy_projectile()

func _on_body_entered(body: Node2D) -> void:
	if has_hit:
		return
	
	if body.is_in_group("player"):
		has_hit = true
		is_moving = false
		set_deferred("monitoring", false)
		if body.has_method("apply_canon"):
			body.apply_canon(canon_duration)

		visual_3d.play("death")
		await get_tree().create_timer(canon_duration).timeout
		if is_instance_valid(self):
			destroy_projectile()

func update_3d_visual() -> void:
	var screen_position = get_canvas_transform() * global_position
	var progress = clamp(distance_traveled / max_distance, 0.0, 1.0)
	var depth_from_cam = lerp(end_distance, start_distance, progress)
	
	var ray_origin = camera_3d.project_ray_origin(screen_position)
	var ray_direction = camera_3d.project_ray_normal(screen_position)

	var forward = -camera_3d.global_transform.basis.z
	var denom = ray_direction.dot(forward)
	if abs(denom) > 0.0001:
		var t = depth_from_cam / denom
		visual_3d.global_position = ray_origin + ray_direction * t

func hit_boss() -> void:
	destroy_projectile()

func destroy_projectile() -> void:
	visual_3d.queue_free()
	queue_free()
