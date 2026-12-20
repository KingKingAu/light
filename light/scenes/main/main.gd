extends Node2D

@export var player: CharacterBody2D
@export var cam: Camera2D

var is_mouse_overlap := false

@export var score_lab: Label
var score := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	score = -1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	cam.position.y -= .5

func _on_light_collision_mouse_entered() -> void:
	is_mouse_overlap = true


func _on_light_collision_mouse_exited() -> void:
	is_mouse_overlap = false


func _on_arena_body_exited(body: Node2D) -> void:
	if body == player:
		player.in_shadow = true


func _on_arena_body_entered(body: Node2D) -> void:
	if body == player:
		player.in_shadow = false


func _on_player_platform_changed() -> void:
	score += 1
	score_lab.text = str(score)
