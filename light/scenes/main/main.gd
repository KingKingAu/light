extends Node2D

signal game_start

static var skip_start_menu := false

@export var player: CharacterBody2D
@export var pointlight: PointLight2D
@export var arena: Area2D
@export var light: RigidBody2D
@export var generator: Node2D
@export var spawner: Node2D
@export var cam: Camera2D

var is_mouse_overlap := false

@export var game_ui: Control
@export var score_lab: Label
var score := 0

@export var heart1: TextureRect
@export var heart2: TextureRect

var playing := false

@export var menu: Control
@export var text: Label
@export var score_of_round: Label
@export var highscore_lab: Label
var highscore := 0
const SAVE_PATH := "user://highscore_lab.cfg"
@export var crown: TextureRect
@export var button: Button

@export var music: AudioStreamPlayer
@export var heal: AudioStreamPlayer

@export var cursor: Node

@export var palette: ColorRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	Engine.time_scale = 1
	playing = false
	
	music.play(Autoload.music_progress)
	score = -1
	
	load_highscore_lab()
	highscore_lab.text = "Best: " + str(highscore)
	
	if !skip_start_menu:
		game_ui.hide()
		menu.show()
		button.grab_focus()
		await button.pressed
	
	text.text = "GAME OVER"
	button.text = "Retry"
	highscore_lab.show()
	score_of_round.show()
	menu.hide()
	game_ui.show()
	
	player.show()
	light.show()
	generator.show()
	spawner.show()
	
	playing = true
	game_start.emit()
	
	score = -1
	
	heart1.material = heart1.material.duplicate()
	heart2.material = heart2.material.duplicate()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if playing:
		cam.position.y -= clamp(score / 20.0 + .25, .75, 1.75) * delta * 60.0
		player.speed_modifier = clamp(score / 20.0, 1.0, 1.25)
	cursor.global_position = get_global_mouse_position()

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
	
	var platforms = player.platforms.duplicate()
	platforms.remove_at(-1)
	
	var higher = true
	for p in platforms:
		if p:
			if p.position.y <= player.platforms[-1].position.y:
				higher = false
	if higher:
		add_score(1)

func add_score(amount):
	score += amount
	score_lab.text = str(score)
	
	if score % 25 == 0 and score > 0:
		if player.health == 1:
			player.health += 1
			var t = create_tween().set_trans(Tween.TRANS_QUINT)
			t.tween_property(heart2, "offset_transform_scale", Vector2.ONE, 1)
			heal.pitch_scale = randf_range(2.25, 2.75)
			heal.play()
	
	if score > 50:
		if pointlight.scale.x > 0.5:
			var s = clamp(1.0 - (score-50) * 0.01, 0.75, 1.0)
			
			var t = create_tween().set_trans(Tween.TRANS_SINE).set_parallel()
			t.tween_property(pointlight, "scale", Vector2(s, s), 0.1)
			t.tween_property(arena, "scale", Vector2(s, s), 0.1)
	

func load_highscore_lab():
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err == OK:
		highscore = config.get_value("stats", "highscore", 0)


func _on_player_player_death() -> void:
	Engine.time_scale = 1
	score_of_round.text = "Score: " + str(score)
	crown.hide()
	
	player.hide()
	light.hide()
	generator.hide()
	spawner.hide()
	
	if score > highscore:
		highscore = score
		var config := ConfigFile.new()
		config.set_value("stats", "highscore", highscore)
		config.save(SAVE_PATH)
		crown.show()
	
	highscore_lab.text = "Best: " + str(highscore)
	
	var tween = create_tween().set_trans(Tween.TRANS_QUINT).set_parallel()
	game_ui.modulate.a = 1.0
	menu.modulate.a = 0.0
	menu.show()
	tween.tween_property(game_ui, "modulate:a", 0.0, 0.5)
	tween.tween_property(menu, "modulate:a", 1.0, 0.5)
	await tween.finished
	game_ui.hide()
	
	button.grab_focus()
	await button.pressed
	
	skip_start_menu = true
	
	Autoload.music_progress = music.get_playback_position()
	get_tree().reload_current_scene()


func _on_fall_body_entered(body: Node2D) -> void:
	if body == player:
		player.damage()
		player.velocity.y = player.JUMP_VELOCITY * 2 * player.speed_modifier
		player.slamming = false

func hitstop(duration: float = 0.5, time_scale: float = 0.05):
	Engine.time_scale = time_scale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1
	screenshake()

func screenshake(strength: float = 5.0, duration: float = 0.1) -> void:
	cam.offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
	await get_tree().create_timer(duration, true, false, true).timeout
	cam.offset = Vector2.ZERO
