shader_type spatial;
render_mode depth_draw_always, cull_disabled;

uniform vec4 base_color : source_color;
uniform sampler2D gradient_map : source_color, filter_nearest;

uniform float sway_speed :hint_range(0.0, 5.0) = 1.0;
uniform float sway_amount :hint_range(0.0, 5.0) = 1.0;
uniform vec2 wind_direction = vec2(1.0, 0.0);

void vertex() {
	float vertex_mask = COLOR.r; 
	
	float world_offset = NODE_POSITION_WORLD.x + NODE_POSITION_WORLD.z;
	float wave = cos(TIME * sway_speed);
	
	vec2 dir = normalize(wind_direction);
	float angle = wave * sway_amount;
	float height = VERTEX.y;
	
	float bend = sin(angle * vertex_mask);
	
	VERTEX.x += bend * dir.x * height;
	VERTEX.z += bend * dir.y * height;
}

void fragment() {
	vec4 gradient_texture = texture(gradient_map, UV);
	
	ALBEDO = gradient_texture.rgb;
	ALPHA = base_color.a;
}