extends LightOccluder2D

@export var radius := 16.0
@export var segments := 32

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate()

func generate():
	var poly = OccluderPolygon2D.new()
	var points = PackedVector2Array()
	for i in range(segments):
		var angle = (TAU * i) / segments
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	poly.polygon = points
	poly.closed = true
	occluder = poly
