extends RigidBody2D

@export var main: Node2D

@export var occluder: LightOccluder2D
@export var collider: CollisionShape2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	collider.shape.radius = occluder.radius

func _physics_process(delta: float) -> void:
	if !main.is_mouse_overlap and delta != 0:
		linear_velocity = (get_global_mouse_position() - global_position) / delta / 5.0
	else:
		linear_velocity = Vector2.ZERO
