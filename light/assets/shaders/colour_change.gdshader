shader_type canvas_item;
render_mode unshaded;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

uniform vec4 dark_colour : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 light_colour : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 col = texture(SCREEN_TEXTURE, SCREEN_UV);
	COLOR = mix(dark_colour, light_colour, col.r);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
