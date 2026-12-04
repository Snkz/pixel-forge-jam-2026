extends Area2D

@onready var screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@export var bg_run_speed: float = 500.0
@export var charge_speed: float = 300.0
@export var fall_speed: float = 15.0
@export var bg_scale: Vector2 = Vector2(0.01, 0.01)
@export var final_scale: Vector2 = Vector2(0.1, 0.1)

var direction: Vector2 = Vector2.RIGHT

var entering_scene = false
var run_direction: float = 1.0 # 1.0 for right, -1.0 for left
var spawn_side: Vector2 = Vector2(0.0, 0.0)
var target_player: Node2D = null

func _ready() -> void:
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)
	screen_notifier.screen_exited.connect(_on_screen_exited)
	$AnimatedSprite2D.play(&"idle")
	add_to_group("spawn")


func _on_hit(target: Node) -> void:
	if target.is_in_group("player"):
		var death_anim_duration = 0.25
		set_deferred("monitoring", false)
		if target.has_method("apply_spawn_hit"):
			target.apply_spawn_hit(death_anim_duration)

		await get_tree().create_timer(death_anim_duration).timeout
		if is_instance_valid(self):
			queue_free()

func setup_attack(spawn: Vector2, player: Node2D) -> void:
	spawn_side = spawn
	target_player = player
	
	scale = bg_scale
	run_direction = 1.0 if spawn.x > 0 else -1.0
	#$Sprite2D.flip_h = (run_direction < 0)

func _physics_process(delta: float) -> void:
	if (entering_scene):
		position.x += run_direction * bg_run_speed * delta
	else:
		position.x += run_direction * charge_speed * delta
		position.y += fall_speed * delta

func _on_screen_exited() -> void:
	if not entering_scene:
		entering_scene = true
		start_player_charge()
	else:
		queue_free()

func start_player_charge() -> void:
	scale = final_scale
	
	var target_y = target_player.center_position.y if is_instance_valid(target_player) else global_position.y
	global_position = Vector2(spawn_side.x, target_y)
	
	if is_instance_valid(target_player):
		run_direction = sign(target_player.global_position.x - global_position.x)
		if run_direction == 0:
			run_direction = -1.0	
	#$Sprite2D.flip_h = (run_direction < 0)
