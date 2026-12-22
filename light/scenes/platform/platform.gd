extends StaticBody2D

enum Type {NORMAL, FRAGILE, MOVING}
var current_type := Type.NORMAL

@export var icon: ColorRect
@export var fragile_icon: ColorRect

@export var fragile: Node2D
var disappearing := false

var speed := randf_range(40, 100)
var move_range := 100.0
var direction := 1
var original_pos_x: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	disappearing = false
	original_pos_x = position.x
	current_type = Type.values().pick_random()
	if get_parent().get_child_count() >= 2:
		if get_parent().get_children()[-2]:
			match get_parent().get_children()[-2].current_type:
				Type.NORMAL:
					pass
				Type.FRAGILE:
					icon.material = icon.material.duplicate()
					current_type = Type.NORMAL
				Type.MOVING:
					var list = Type.values().duplicate()
					list.erase(Type.FRAGILE)
					current_type = list.pick_random()
	match current_type:
		Type.NORMAL:
			pass
		Type.FRAGILE:
			fragile.show()
		Type.MOVING:
			pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	match current_type:
		Type.NORMAL:
			pass
		Type.FRAGILE:
			if get_parent().player.platforms.has(self) and !disappearing:
				disappearing = true
				var t = create_tween().set_trans(Tween.TRANS_SINE).set_parallel()
				t.tween_property(icon, "material:shader_parameter/dissolve_value", 0.0, 1.5)
				t.tween_property(fragile_icon, "material:shader_parameter/dissolve_value", 0.0, 1.5)
				await t.finished
				get_parent().player.platforms.erase(self)
				get_parent().generate()
				queue_free()
		Type.MOVING:
			position.x += speed * direction * delta
			
			if position.x > original_pos_x + move_range:
				position.x = original_pos_x + move_range
				direction = -1
			elif position.x < original_pos_x - move_range:
				position.x = original_pos_x - move_range
				direction = 1

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	get_parent().player.platforms.erase(self)
	
	get_parent().generate()
	queue_free()
