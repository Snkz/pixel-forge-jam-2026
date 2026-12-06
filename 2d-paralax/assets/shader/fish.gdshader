shader_type spatial;
render_mode depth_draw_opaque, cull_disabled;

uniform vec4 base_color : source_color;
uniform sampler2D gradient_map : source_color, filter_nearest;

uniform float wave_speed :hint_range(0.0, 5.0) = 1.0;
uniform float wave_amount :hint_range(0.0, 20.0) = 1.0;
uniform float wave_height :hint_range(0.0, 5.0) = 0.5;

uniform float bob_speed :hint_range(0.0, 5.0) = 1.0;
uniform float bob_amount :hint_range(0.0, 20.0) = 1.0;
uniform float bob_height :hint_range(0.0, 5.0) = 0.5;

void vertex() {
	VERTEX.y += sin(VERTEX.x * bob_amount + TIME * bob_speed) * bob_height;
	VERTEX.z += sin(VERTEX.x * wave_amount + TIME * wave_speed) * wave_height;
}

void fragment() {
	vec4 gradient_texture = texture(gradient_map, UV);
	
	ALBEDO = gradient_texture.rgb;
	ALPHA = base_color.a * COLOR.a;
	
	
}