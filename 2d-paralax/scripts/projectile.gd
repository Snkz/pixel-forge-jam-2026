extends Area2D

@export var speed: float = 500.0
var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	body_entered.connect(_on_hit)
	area_entered.connect(_on_hit)

var lifetime: float = 1.0
func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	scale = scale * 0.99
	if (lifetime < 0):
		queue_free()
	
	lifetime -= delta

func _on_hit(target: Node) -> void:
	if target.is_in_group("enemy"):
		print("Booyah!")
		queue_free()
