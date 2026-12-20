extends Node2D

@export var platform: PackedScene

@export var boundary := 360.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(10):
		generate()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	if Input.is_action_just_pressed("ui_cancel"):
		generate()
	

func generate():
	var pos: Vector2
	
	if get_child_count() == 0:
		pos.x = 0.0
		pos.y = 300
	else:
		pos.x = randf_range(-boundary, boundary)
		pos.y = get_children()[-1].position.y - randf_range(100, 250)
	
	var p = platform.instantiate()
	p.position = pos
	add_child(p)
	
	
