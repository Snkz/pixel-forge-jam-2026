extends CharacterBody2D

@onready var behind_boss_markerA: Marker2D = $SpawnMarkerA
@onready var reentry_markerA: Marker2D = $SpawnMarkerAA
@onready var behind_boss_markerB: Marker2D = $SpawnMarkerB
@onready var reentry_markerB: Marker2D = $SpawnMarkerBB
@onready var web_marker: Marker2D = $WebMarker

@export var urchin_scene: PackedScene
@export var web_scene: PackedScene

var rng := RandomNumberGenerator.new()
func _ready() -> void:
	rng.seed = 4 # Don't keep this

	add_to_group("enemy")
	$SpawnTimer.timeout.connect(_on_urchin_timer_timeout)
	$WebTimer.timeout.connect(_on_web_timer_timeout)


var urchin: Node2D = null
func spawn_urchin(player: Node2D) -> void:
	urchin = urchin_scene.instantiate()
	get_parent().add_child(urchin)
	
	var rando = rng.randi() % 2 == 0

	if (rando):
		urchin.global_position = behind_boss_markerA.global_position
		urchin.setup_attack(reentry_markerA.global_position, player)
	else:
		urchin.global_position = behind_boss_markerB.global_position
		urchin.setup_attack(reentry_markerB.global_position, player)

func _on_urchin_timer_timeout() -> void:
	var player = get_parent().character
	if (not urchin or not is_instance_valid(urchin)):
		print("URCHIN")
		spawn_urchin(player)
		
var web: Node2D = null
func spawn_web(player: Node2D) -> void:
	web = web_scene.instantiate()
	get_parent().add_child(web)
	web.launch(web_marker.global_position, player.global_position, player)

func _on_web_timer_timeout() -> void:
	var player = get_parent().character
	if (not web or not is_instance_valid(web)):
		print("WEB")
		spawn_web(player)
