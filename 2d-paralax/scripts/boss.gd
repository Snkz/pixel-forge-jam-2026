extends CharacterBody2D

@onready var behind_boss_markerA: Marker2D = $SpawnMarkerA
@onready var reentry_markerA: Marker2D = $SpawnMarkerAA
@onready var behind_boss_markerB: Marker2D = $SpawnMarkerB
@onready var reentry_markerB: Marker2D = $SpawnMarkerBB
@export var threat_scene: PackedScene

var rng := RandomNumberGenerator.new()
func _ready() -> void:
	rng.seed = 4 # Don't keep this

	add_to_group("enemy")
	$SpawnTimer.timeout.connect(_on_attack_timer_timeout)

var threat: Node2D = null
func spawn_boss_threat(active_player: Node2D) -> void:
	threat = threat_scene.instantiate()
	get_parent().add_child(threat)
	
	var rando = rng.randi() % 2 == 0

	if (rando):
		threat.global_position = behind_boss_markerA.global_position
		threat.setup_attack(reentry_markerA.global_position, active_player)
	else:
		threat.global_position = behind_boss_markerB.global_position
		threat.setup_attack(reentry_markerB.global_position, active_player)

func _on_attack_timer_timeout() -> void:
	var player = get_parent().character
	if (not threat or not is_instance_valid(threat)):
		spawn_boss_threat(player)
