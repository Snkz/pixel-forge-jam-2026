extends MeshInstance3D

var sprite_material: ShaderMaterial

@export var idle_frames: Array[Texture2D]
@export var attack_frames: Array[Texture2D]

var current_frames: Array[Texture2D] = []

var current_frame : int = 0
var animation_speed : float = 2.0
var timer : float = 0.0
var playing : bool = false;
var looping: bool = true;

func play_animation(animation: Array[Texture2D], speed: float = 10.0, loop: bool = true) -> void:
	if animation.is_empty():
		return
	
	current_frames = animation
	animation_speed = speed
	looping = loop
	
	current_frame = 0
	timer = 0.0
	playing = true
	
	update_frame()


func _ready() -> void:
	play_animation(idle_frames, animation_speed)


func _process(delta: float) -> void:
	if not playing or current_frames.is_empty():
		return
		
	timer += delta
	
	if timer >= 1.0 / animation_speed:
		timer -= 1.0
		
		if current_frame + 1 >= current_frames.size():
			if looping:
				current_frame = 0
			else:
				playing = false
				play_animation(idle_frames, animation_speed, true)
				assert(false)
				return
		else:
			current_frame += 1
			
		update_frame()

func update_frame() -> void:
	var material = get_active_material(0) as ShaderMaterial
	
	if material:
		material.set_shader_parameter("sprite_texture", current_frames[current_frame])
