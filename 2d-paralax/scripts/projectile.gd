extends Area2D

@export var speed: float = 500.0
@export var start_distance: float = 2.0 
@export var end_distance: float = 10.0

var direction: Vector2 = Vector2.RIGHT
var visual_3d: Node3D
var camera_3d: Camera3D
var distance_traveled = 0.0
var max_distance = 1000.0

func _ready() -> void:
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)
	add_to_group("spawn")


var lifetime: float = 1.0
func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	distance_traveled += speed * delta

	if (lifetime < 0):
		destroy_projectile()

	lifetime -= delta
	
func _process(delta: float) -> void:
		update_3d_visual()
	
func _on_hit(target: Node) -> void:
	if target.is_in_group("enemy"):
		var death_anim_duration = 0.05
		set_deferred("monitoring", false)
		if target.has_method("hit_boss"):
			target.hit_boss()

		visual_3d.play("death")
		await get_tree().create_timer(death_anim_duration).timeout
		if is_instance_valid(self):
			destroy_projectile()

func setup(mouse_position, cam_3d, mesh_3d) -> void:
	camera_3d = cam_3d
	visual_3d = mesh_3d

	var target_world_position = get_canvas_transform().affine_inverse() * mouse_position
	max_distance = global_position.distance_to(target_world_position)
	update_3d_visual()

func update_3d_visual() -> void:
	var screen_position = get_canvas_transform() * global_position
	
	var progress = clamp(distance_traveled / max_distance, 0.0, 1.0)
	var depth_from_cam = lerp(start_distance, end_distance, progress)
	
	var ray_origin = camera_3d.project_ray_origin(screen_position)
	var ray_direction = camera_3d.project_ray_normal(screen_position)

	var forward = -camera_3d.global_transform.basis.z
	var denom = ray_direction.dot(forward)
	if abs(denom) > 0.0001:
		var t = depth_from_cam / denom
		visual_3d.global_position = ray_origin + ray_direction * t

func destroy_projectile() -> void:
	visual_3d.queue_free()
	queue_free()
