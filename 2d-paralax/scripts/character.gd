extends CharacterBody2D

@export var speed: float = 400.0
@export var virtual_position = Vector2(0.0, 0.0)

func _ready() -> void:
	virtual_position = position
# This uses the ui button thing, it wont work long term
func _process(delta: float) -> void:
	var dir_x := Input.get_axis("ui_left", "ui_right")
	virtual_position.x += dir_x * speed * delta
	position.x += dir_x * speed * delta;
	position.x = min(position.x, 840)
	position.x = max(position.x, 440)
