shader_type spatial;
render_mode depth_draw_always, world_vertex_coords, cull_disabled;

uniform vec4 base_color : source_color = vec4(1.0);

uniform sampler2D gradient_image : source_color, repeat_enable, filter_nearest;

uniform float wave_speed : hint_range(0.0, 5.0) = 0.1;
uniform float wave_height : hint_range(0.0, 0.5) = 0.1;
uniform float wave_scale : hint_range(0.0, 10.0) = 0.5;
uniform float wave_darkening : hint_range(0.0, 1.0) = 0.5;

varying float displacement;

void vertex() {
	vec3 pos = VERTEX;
    displacement = sin((pos.x + pos.z) * wave_scale * TIME * 2.0f * PI * wave_speed) * wave_height;
	
	pos.y += displacement;
	
	VERTEX = pos;
}

void fragment() {
		
	vec4 gradient_texture = texture(gradient_image, UV);
		
	ALBEDO = gradient_texture.rgb;
	ALPHA = gradient_texture.a;
}

