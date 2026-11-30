extends Node2D

@onready var character: CharacterBody2D = $Character
@onready var cam_3d: Camera3D = $Background/SubViewportContainer/SubViewport/Background3D/Camera3D

@export var orbit_radius: float = 8.0
@export var camera_height: float = 2
@export var orbit_sensitivity: float = 0.25

func _process(_delta: float) -> void:
	var dist_from_center: float = character.virtual_position.x - character.center_position.x
	var angle_deg: float = dist_from_center * orbit_sensitivity
	var angle_rad: float = deg_to_rad(angle_deg)

	cam_3d.position.x = sin(angle_rad) * orbit_radius
	cam_3d.position.z = cos(angle_rad) * orbit_radius
	cam_3d.position.y = camera_height
	cam_3d.look_at(Vector3(0, 0, 0), Vector3.UP)
	
func _unhandled_input(event):
	if OS.get_name() == "Web":
		return
		
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			get_tree().quit()
