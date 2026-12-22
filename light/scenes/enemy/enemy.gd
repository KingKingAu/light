extends Area2D

@export var lightcast: RayCast2D
var icon

@export var static_collisionshape: CollisionShape2D

@onready var icons = [$normal, $fast, $tank]

var main: Node2D
var centre: StaticBody2D
var player: CharacterBody2D
var arena: Area2D

var speed := 100.0

var dying := false

enum Type {NORMAL, FAST, TANK}
var current_type := Type.NORMAL

var tank_max_hp := .7
var tank_hp := tank_max_hp

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if main.score < 20:
		current_type = Type.NORMAL
	elif main.score < 30:
		current_type = [Type.NORMAL, Type.NORMAL, Type.FAST].pick_random()
	else:
		current_type = [Type.NORMAL, Type.NORMAL, Type.NORMAL, Type.FAST, Type.FAST, Type.TANK].pick_random()
	
	match current_type:
		Type.NORMAL:
			speed = randf_range(125, 175)
		Type.FAST:
			speed = randf_range(225, 250)
		Type.TANK:
			speed = randf_range(50, 100)
	
	icon = icons[current_type]
	icon.show()
	icon.material = icon.material.duplicate()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	global_position = global_position.move_toward(player.global_position, speed * delta * player.speed_modifier) 
	
	if current_type == Type.FAST:
		icon.look_at(player.global_position)
		icon.rotation_degrees += 90
	
	lightcast.target_position = centre.global_position - global_position
	
	if lightcast.is_colliding() and overlaps_area(arena) and !dying:
		if current_type == Type.TANK:
			tank_hp -= delta
			var ratio = tank_hp / tank_max_hp
			icon.material.set_shader_parameter("dissolve_value", ratio)
			if ratio <= 0.15:
				main.add_score(1)
				main.add_score(1)
				queue_free()
			return
		
		dying = true
		static_collisionshape.disabled = true
		
		var t = create_tween().set_trans(Tween.TRANS_QUINT)
		t.tween_property(icon, "material:shader_parameter/dissolve_value", 0.0, 1)
		
		main.add_score(1)
		await t.finished
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body == player and !dying:
		dying = true
		var t = create_tween().set_trans(Tween.TRANS_QUINT)
		t.tween_property(icon, "material:shader_parameter/dissolve_value", 0.0, 1)
		player.damage()
		await t.finished
		queue_free()
