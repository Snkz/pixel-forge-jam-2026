extends Area2D
@onready var screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@export var speed: float = 300.0
@export var windup_time: float = 0.6
@export var trap_duration: float = 2.0
@export var lifetime: float = 4.0

var target_player: Node2D = null
var target_position = Vector2.ZERO
var target_virtual_position = Vector2.ZERO
var is_moving = false
var has_hit = false
var has_woundup = false;
var distance_traveled = 0.0
var starting_scale = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	screen_notifier.screen_exited.connect(_on_screen_exited)
	starting_scale = scale
	scale = starting_scale * clamp(0, 0.75, 1.0)
	$AnimatedSprite2D.play(&"windup")
	add_to_group("spawn")


func _on_screen_exited() -> void:
	queue_free()

func launch(start_pos: Vector2, target_pos: Vector2, player: Node2D) -> void:
	global_position = start_pos
	target_position = target_pos
	target_player = player
	target_virtual_position = player.virtual_position
	if windup_time > 0.0:
		await get_tree().create_timer(windup_time).timeout

	if is_instance_valid(self):
		is_moving = true
	
	has_woundup = true
	_start_lifetime_timer()
	$AnimatedSprite2D.play(&"move")


func _start_lifetime_timer() -> void:
	await get_tree().create_timer(lifetime).timeout
	if is_instance_valid(self) and not has_hit:
		queue_free()

func _process(delta: float) -> void:
	var progress: float = clamp(distance_traveled / 300, 0.0, 1.0)
	scale = starting_scale * clamp(progress, 0.75, 1.0)

func _physics_process(delta: float) -> void:
	if is_instance_valid(target_player):
		var virtual_position = target_player.virtual_position - target_virtual_position
		if (has_woundup):
			global_position.x -= virtual_position.x * (1 / 0.25)
		target_position.x -= virtual_position.x * (1 / 0.25)
		target_virtual_position = target_player.virtual_position

	if (is_moving):
		distance_traveled += speed * delta
		global_position = global_position.move_toward(target_position, speed * delta)
		if global_position.is_equal_approx(target_position):
			is_moving = false
			$AnimatedSprite2D.play(&"idle")
	
func _on_body_entered(body: Node2D) -> void:
	if has_hit:
		return
	
	if body.is_in_group("player"):
		has_hit = true
		set_deferred("monitoring", false)
		if body.has_method("apply_net_trap"):
			body.apply_net_trap(trap_duration)

		await get_tree().create_timer(trap_duration).timeout
		if is_instance_valid(self):
			queue_free()
