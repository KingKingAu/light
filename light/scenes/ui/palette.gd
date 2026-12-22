extends ColorRect

const SAVE_PATH := "user://palette.cfg"

@export var dark: ColorPickerButton
@export var light: ColorPickerButton

var palettes := [
	[Color("000000ff"), Color("ffffffff")],
	[Color("0f380fff"), Color("9bbc0fff")],
	[Color("1a1914ff"), Color("b2b8a3ff")],
	[Color("3f4e66ff"), Color("b2b8a3ff")],
	[Color("ffffffff"), Color("000000ff")],
]
var palette_index := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		var saved_dark: Color = config.get_value("stats", "dark_colour", Color.BLACK)
		var saved_light: Color = config.get_value("stats", "light_colour", Color.WHITE)
		change_palette(saved_dark, saved_light)
		dark.color = saved_dark
		light.color = saved_light

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func save_palette():
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("stats", "dark_colour", material.get_shader_parameter("dark_colour"))
	config.set_value("stats", "light_colour", material.get_shader_parameter("light_colour"))
	config.save(SAVE_PATH)

func change_palette(dark_colour: Color, light_colour: Color):
	material.set_shader_parameter("dark_colour", dark_colour)
	material.set_shader_parameter("light_colour", light_colour)
	
	dark.get_theme_stylebox("normal").border_color = light_colour
	light.get_theme_stylebox("normal").border_color = dark_colour
	
	dark.color = dark_colour
	light.color = light_colour
	
	save_palette()


func _on_preset_pressed() -> void:
	palette_index = (palette_index + 1) % palettes.size()
	change_palette(palettes[palette_index][0], palettes[palette_index][1])


func _on_dark_color_changed(colour: Color) -> void:
	change_palette(colour, material.get_shader_parameter("light_colour"))
	

func _on_light_color_changed(colour: Color) -> void:
	change_palette(material.get_shader_parameter("dark_colour"), colour)
