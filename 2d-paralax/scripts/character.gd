extends CharacterBody2D

@export var speed: float = 100.0
@export var virtual_position = Vector2(0.0, 0.0)
@export var projectile_scene: PackedScene
@onready var spawn_point: Marker2D = $SpawnMarker

func _ready() -> void:
	virtual_position = position
# This uses the ui button thing, it wont work long term
func _process(delta: float) -> void:
	var dir_x := Input.get_axis("ui_left", "ui_right")
	virtual_position.x += dir_x * speed * delta
	position.x += dir_x * speed * delta;
	position.x = min(position.x, 840)
	position.x = max(position.x, 440)

	if Input.is_action_just_pressed("jump"):
		return
	
	if (dir_x != 0.0):
		$Sprite2D.play(&"run")
		if (dir_x > 0):
			$Sprite2D.flip_h = false
		else:
			$Sprite2D.flip_h = true
				
	else:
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
