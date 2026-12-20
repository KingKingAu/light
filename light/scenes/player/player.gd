extends CharacterBody2D

signal platform_changed()

@export var max_health := 2
var health := max_health
@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0

@export var light: StaticBody2D
@export var lightcast: RayCast2D
@export var shadow_timer: Timer
@export var shadow_grave_time := 0.15

@export var coyote_time := 0.1
@export var jump_buffer_time := 0.15
@export var coyote_timer: Timer
@export var jump_buffer_timer: Timer

@export var platcast: RayCast2D
var current_platform: StaticBody2D

var in_shadow := false
var was_on_floor := false


func _physics_process(delta: float) -> void:
	
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if was_on_floor and !is_on_floor() and velocity.y >= 0.0:
		coyote_timer.start(coyote_time)
	
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start(jump_buffer_time)
	
	if (is_on_floor() or coyote_timer.time_left) and jump_buffer_timer.time_left:
		velocity.y = JUMP_VELOCITY
		coyote_timer.stop()
		jump_buffer_timer.stop()
	
	elif Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y /= 2.0
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	was_on_floor = is_on_floor()
	
	lightcast.target_position = light.global_position - global_position
	
	if (lightcast.is_colliding() or in_shadow) and shadow_timer.is_stopped():
		shadow_timer.start()
	
	if platcast.get_collider() != current_platform and platcast.get_collider():
		current_platform = platcast.get_collider()
		platform_changed.emit()
	
	
	move_and_slide()

func _on_timer_timeout() -> void:
	damage()

func damage():
	health -= 1
	if health <= 0:
		die()

func die():
	get_tree().reload_current_scene()
