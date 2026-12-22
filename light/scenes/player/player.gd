extends CharacterBody2D

static var dust_initial_load := false

signal platform_changed
signal player_death

@export var main: Node2D

@export var max_health := 2
var health := max_health
@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0
var speed_modifier := 1.0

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

@export var icon: Sprite2D
@export var icon_initial_scale := Vector2.ONE

@export var invincible_timer: Timer

@export var jump: AudioStreamPlayer
@export var land: AudioStreamPlayer
@export var hurt: AudioStreamPlayer

@export var dust: CPUParticles2D

var in_shadow := false
var was_on_floor := false

var platforms: Array[StaticBody2D]

var dead := false

var slamming := false

func _ready() -> void:
	dead = false
	
	if !dust_initial_load:
		dust.restart()
		dust_initial_load = true

func _physics_process(delta: float) -> void:
	if !main.playing:
		return
	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED * speed_modifier
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if was_on_floor and !is_on_floor() and velocity.y >= 0.0:
		coyote_timer.start(coyote_time)
	
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer.start(jump_buffer_time)
	
	if (is_on_floor() or coyote_timer.time_left) and jump_buffer_timer.time_left:
		velocity.y = JUMP_VELOCITY * speed_modifier
		coyote_timer.stop()
		jump_buffer_timer.stop()
		
		jump.pitch_scale = randf_range(0.9, 1.1)
		jump.play()
	
	elif Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y /= 2.0
	
	if !is_on_floor():
		velocity += get_gravity() * delta
		icon.scale = icon.scale.lerp(icon_initial_scale * Vector2(0.65, 1.35), 20.0 * delta)
		
		if Input.is_action_just_pressed("down"):
			velocity.y = -JUMP_VELOCITY
			slamming = true
			icon.scale = icon.scale.lerp(icon_initial_scale * Vector2(0.55, 1.45), 20.0 * delta)
	
	if is_on_floor() and !was_on_floor:
		if slamming:
			main.hitstop(0.1, 0)
			slamming = false
			velocity.y = JUMP_VELOCITY * 1.2 * speed_modifier
			icon.scale = icon_initial_scale * Vector2(1.45, 0.55)
			dust.amount = 16
			land.pitch_scale = randf_range(0.4, 0.6)
		else:
			icon.scale = icon_initial_scale * Vector2(1.35, 0.65)
			dust.amount = 4
			land.pitch_scale = randf_range(0.7, 0.9)
		land.play()
		dust.restart()
	
	was_on_floor = is_on_floor()
	
	lightcast.target_position = light.global_position - global_position
	
	if (lightcast.is_colliding() or in_shadow) and shadow_timer.is_stopped():
		shadow_timer.start(shadow_grave_time)
		
	elif !lightcast.is_colliding() and !in_shadow:
		shadow_timer.stop()
	
	var ratio: float
	if !shadow_timer.is_stopped() and !invincible_timer.time_left:
		ratio = shadow_timer.time_left / shadow_grave_time
	else:
		ratio = move_toward(icon.material.get_shader_parameter("dissolve_value"), 1.0, delta / shadow_grave_time)
	icon.material.set_shader_parameter("dissolve_value", ratio)

	
	if platcast.get_collider() != current_platform and platcast.get_collider():
		current_platform = platcast.get_collider()
		platforms.append(current_platform)
		platform_changed.emit()
	
	icon.scale = icon.scale.lerp(icon_initial_scale * Vector2.ONE, delta * 20.0)
	
	move_and_slide()

func _on_timer_timeout() -> void:
	damage()

func damage():
	if invincible_timer.time_left or dead:
		return
	invincible_timer.start()
	health -= 1
	
	hurt.pitch_scale = randf_range(0.9, 1.1)
	hurt.play()
	
	var t = create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)
	if health == 1:
		t.tween_property(main.heart2, "offset_transform_scale", Vector2.ZERO, 0.5)
	elif health == 0:
		t.tween_property(main.heart1, "offset_transform_scale", Vector2.ZERO, 0.5)
	
	if health <= 0:
		die()
	else:
		main.hitstop(0.1)

func die():
	Engine.time_scale = 1
	dead = true
	player_death.emit()
