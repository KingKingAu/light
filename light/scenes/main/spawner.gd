extends Node2D

@export var main: Node2D

@export var enemy: PackedScene

@export var spawn_distance := 700.0 

@export var player: CharacterBody2D
@export var centre: StaticBody2D
@export var arena: Area2D

@export var timer: Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await main.game_start
	timer.start(randf_range(1.0, 10.0))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func spawn():
	var e = enemy.instantiate()
	e.main = main
	e.player = player
	e.centre = centre
	e.arena = arena
	
	var rand_ang = randf() * TAU
	
	add_child(e)
	e.global_position = centre.global_position + Vector2.from_angle(rand_ang) * spawn_distance

func _on_timer_timeout() -> void:
	spawn()
	var max_time = 10.0 - main.score / 4.0
	max_time = clamp(max_time, 1.5, 10.0)
	timer.start(randf_range(1.0, max_time))
