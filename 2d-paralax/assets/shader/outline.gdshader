shader_type spatial;
render_mode depth_draw_opaque, cull_front, unshaded;

uniform vec3 base_color : source_color;
uniform float scale : hint_range(0.0, 5.0) = 1.1;

void vertex() {
	VERTEX *= scale;
}

void fragment() {
	ALBEDO = base_color;
}