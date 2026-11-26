shader_type canvas_item;
uniform float contrast = 1.3;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	c.rgb = (c.rgb - 0.5) * contrast + 0.5;
	COLOR = c;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
