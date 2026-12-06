extends AnimatedSprite3D
var current_blend = 1.0
var should_pinch = false

func pinch(pinch):
	should_pinch = pinch
	current_blend = 0 if should_pinch else 0
		
func _process(delta: float) -> void:		
	return

	if (not should_pinch and current_blend > 0.0):
		current_blend -= 1 * delta
		self.set("blend_shapes/Pinch", current_blend)
	
	if (should_pinch and current_blend < 1.0):
		current_blend += 1 * delta
		self.set("blend_shapes/Pinch", current_blend)
