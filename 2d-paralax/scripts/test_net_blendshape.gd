extends MeshInstance3D
var current_blend: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_blend = 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_key_pressed(KEY_1):
		if current_blend <= 0.0:
			return
		current_blend -= 1 * delta
		self.set("blend_shapes/Pinch", current_blend)
		
	if Input.is_key_pressed(KEY_2):
		if current_blend >= 1.0:
			return
		current_blend += 1 * delta
		self.set("blend_shapes/Pinch", current_blend)
