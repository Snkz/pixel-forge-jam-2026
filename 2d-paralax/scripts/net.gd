extends Area2D
@onready var screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@export var speed: float = 300.0
@export var windup_time: float = 0.5
@export var trap_duration: float = 2.0
@export var lifetime: float = 8.0

var target_player: Node2D = null
var target_position = Vector2.ZERO
var target_virtual_position = Vector2.ZERO
var target_offset = Vector2.ZERO
var is_moving = false
var has_hit = false
var has_woundup = false;
var distance_traveled = 0.0
var starting_scale = 1
var base_position = Vector2.ZERO
var total_trip_distance = 1.0
var current_depth = 0
var max_distance = 1200
var arc_height = 280

var visual_3d: Node3D
var camera_3d: Camera3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	screen_notifier.screen_exited.connect(_on_screen_exited)
	starting_scale = scale
	$AnimatedSprite2D.play(&"windup")
	add_to_group("spawn")

func _on_screen_exited() -> void:
	pass

func launch(start_pos, target_pos, player, cam_3d, mesh_3d, offset) -> void:
	global_position = start_pos
	target_offset = offset
	target_position = target_pos + offset
	target_position.y += 10
	target_player = player
	camera_3d = cam_3d
	visual_3d = mesh_3d
	visual_3d.hide()
	visual_3d.rotate_object_local(Vector3(1,0,0), PI/2.0)
	visible = true
	base_position = start_pos

	total_trip_distance = max(base_position.distance_to(target_position), 1.0)
	target_virtual_position = player.virtual_position + offset

	if windup_time > 0.0:
		await get_tree().create_timer(windup_time).timeout

	if is_instance_valid(self):
		is_moving = true
	
	visible = false
	has_woundup = true
	visual_3d.show()
	_start_lifetime_timer()
	update_3d_visual()
	visual_3d.play("move")
	visual_3d.pinch(true)

	$AnimatedSprite2D.play(&"move")

func _start_lifetime_timer() -> void:
	await get_tree().create_timer(lifetime).timeout
	if is_instance_valid(self) and not has_hit:
		destroy_projectile()
	elif is_instance_valid(self) and has_hit:
		_start_lifetime_timer()

func _process(delta: float) -> void:
	var progress: float = clamp(distance_traveled / 300, 0.0, 1.0)
	update_3d_visual()

func _physics_process(delta: float) -> void:
	var virtual_position = target_player.virtual_position + target_offset - target_virtual_position
	if has_woundup:
		var scaler = 0.5
		if not is_moving:
			scaler = 0.15
			
		base_position.x -= virtual_position.x * (1.0 / scaler)
		target_position.x -= virtual_position.x * (1.0 / scaler)
		target_virtual_position = target_player.virtual_position + target_offset

	if (is_moving):
		distance_traveled += speed * delta
		base_position = base_position.move_toward(target_position, speed * delta)

	var progress = clamp(distance_traveled / total_trip_distance, 0.0, 1.0)
	var y_arc_offset = -4.0 * arc_height * progress * (1.0 - progress)

	global_position = base_position + Vector2(0, y_arc_offset)
	if is_moving and global_position.is_equal_approx(target_position):
		is_moving = false
		if (not has_hit):
			$AnimatedSprite2D.play(&"idle")
			visual_3d.play("move")
		visual_3d.pinch(false)

	update_3d_visual()
	
func _on_body_entered(body: Node2D) -> void:
	if has_hit:
		return
	
	if body.is_in_group("player"):
		has_hit = true
		visual_3d.play("death")
		if body.has_method("apply_net_trap"):
			body.apply_net_trap()


func _on_body_exited(body) -> void:
	if (not has_hit):
		return

	if body.is_in_group("player"):
		has_hit = false
		visual_3d.play("move")
		if body.has_method("free_net_trap"):
			body.free_net_trap()

func update_3d_visual():
	var prev_pos = visual_3d.global_position
	var screen_pos = get_canvas_transform() * global_position
	visual_3d.global_position = camera_3d.project_position(screen_pos, 0.84)
	
func destroy_projectile() -> void:
	if (is_instance_valid(visual_3d)):
		visual_3d.queue_free()
	if (is_instance_valid(self)):
		queue_free()
