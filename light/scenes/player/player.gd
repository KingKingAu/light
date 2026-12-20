extends CharacterBody2D

@export var max_health := 2
var health := max_health
@export var SPEED = 300.0

@export var raycast: RayCast2D
@export var shadow_timer: Timer
@export var shadow_grave_time := 0.15

var in_shadow := false

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("left", "right", "up", "down")
	if direction:
		velocity = direction * SPEED
	else:
		velocity = velocity.move_toward(Vector2.ZERO, SPEED)
	
	raycast.target_position = Vector2.ZERO - global_position
	
	if (raycast.is_colliding() or in_shadow) and shadow_timer.is_stopped():
		shadow_timer.start()
	
	move_and_slide()


func _on_timer_timeout() -> void:
	damage()

func damage():
	health -= 1
	if health <= 0:
		die()

func die():
	print("die")
