extends Area2D

@export var speed: float = 1000.0
@export var start_distance: float = 0
@export var end_distance: float = 7

var direction: Vector2 = Vector2.RIGHT
var visual_3d: Node3D
var camera_3d: Camera3D
var distance_traveled = 0.0
var max_distance = 1000.0
var has_hit = false

func _ready() -> void:
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)

var lifetime: float = 1.0
func _physics_process(delta: float) -> void:
	if has_hit:
		return

	global_position += direction * speed * delta
	distance_traveled += speed * delta

	if (lifetime < 0):
		destroy_projectile()

	lifetime -= delta
	
func _process(delta: float) -> void:
	if has_hit:
		return
	
	update_3d_visual()
	
func _on_hit(target: Node) -> void:
	if target.is_in_group("enemy"):
		var death_anim_duration = 0.25
		set_deferred("monitoring", false)
		has_hit = true
		update_3d_visual()
		if target.has_method("hit_boss"):
			target.hit_boss()

		visual_3d.play("death")
		await get_tree().create_timer(death_anim_duration).timeout
		if is_instance_valid(self):
			destroy_projectile()

func setup(mouse_position, cam_3d, mesh_3d) -> void:
	camera_3d = cam_3d
	visual_3d = mesh_3d

	max_distance = global_position.distance_to(mouse_position)
	update_3d_visual()

func update_3d_visual() -> void:
	var screen_position = get_canvas_transform() * global_position
	
	var progress = clamp(distance_traveled / max_distance, 0.0, 1.0)
	var depth_from_cam = lerp(start_distance, end_distance, progress)
	if (has_hit):
		depth_from_cam = end_distance
	
	var ray_origin = camera_3d.project_ray_origin(screen_position)
	var ray_direction = camera_3d.project_ray_normal(screen_position)

	var forward = -camera_3d.global_transform.basis.z
	var denom = ray_direction.dot(forward)
	if abs(denom) > 0.0001:
		var t = depth_from_cam / denom
		visual_3d.global_position = ray_origin + ray_direction * t
		visual_3d.global_position.y += 3

func destroy_projectile() -> void:
	if (is_instance_valid(visual_3d)):
		visual_3d.queue_free()
	if (is_instance_valid(self)):
		queue_free()
