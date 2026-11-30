extends CharacterBody2D

@export var speed: float = 100.0
@export var virtual_position = Vector2(0.0, 0.0)
@export var projectile_scene: PackedScene
@export var center_position = Vector2(0.0, 0.0)
@export var max_distance_from_center: float = 200.0
@onready var spawn_point: Marker2D = $SpawnMarker

func _ready() -> void:
	virtual_position = position
	center_position = position
	$Sprite2D.play(&"default")

	
	
# This uses the ui button thing, it wont work long term
func _process(delta: float) -> void:
	var movement_axis := Input.get_axis("left", "right")
	virtual_position.x += movement_axis * speed * delta
	position.x += movement_axis * speed * delta;
	position.x = min(position.x, center_position.x + max_distance_from_center)
	position.x = max(position.x, center_position.x - max_distance_from_center)

	if Input.is_action_just_pressed("jump"):
		return
	
	if (movement_axis != 0.0):
		$Sprite2D.play(&"run")
		$Sprite2D.flip_h = (movement_axis < 0.0)
	elif $Sprite2D.is_playing() and $Sprite2D.animation == &"run":
		$Sprite2D.play(&"default")
	
		
func _unhandled_input(event: InputEvent) -> void:
	# Check if the left mouse button was just clicked
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		fire_at_mouse()

func fire_at_mouse() -> void:
	if not projectile_scene:
		return

	# 1. Spawn the projectile into the main scene
	var projectile := projectile_scene.instantiate()
	get_parent().add_child(projectile)

	projectile.global_position = global_position

	var mouse_pos := get_global_mouse_position()
	projectile.direction = global_position.direction_to(mouse_pos)
	projectile.rotation = projectile.direction.angle()
