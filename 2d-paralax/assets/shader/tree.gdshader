shader_type spatial;
render_mode depth_draw_opaque, cull_disabled, unshaded;

uniform vec3 base_color : source_color;
uniform sampler2D leaf_image : source_color, filter_nearest;

uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.5;

uniform float sway_speed :hint_range(0.0, 5.0) = 1.0;
uniform float sway_amount :hint_range(0.0, 5.0) = 1.0;
uniform vec2 wind_direction = vec2(1.0, 0.0);

uniform float displacement_uv_scale : hint_range(0.0, 10.0) = 2.0;
uniform float displacement_uv_speed : hint_range(0.0, 2.0) = 0.15;

uniform sampler2D displacement_image : source_color, repeat_enable, filter_nearest;

varying float displacement;


void vertex() {
	// can swap UV.y to COLOR.r if we choose to use vertex colors
	float height_mask = 0.0 - UV.y; 
	
	//variation depending on world position
	float world_offset = NODE_POSITION_WORLD.x + NODE_POSITION_WORLD.z;
	float wave = cos(TIME * sway_speed * world_offset);
	
	vec2 dir = normalize(wind_direction);
	VERTEX.x += wave * sway_amount * height_mask * dir.x;
	VERTEX.y += wave * sway_amount * height_mask * dir.y;
}

void fragment() {
	vec2 displacement_uv = UV * displacement_uv_scale;
	displacement_uv += vec2(TIME * 0.15f, TIME * 0.15f * 0.5f);
	vec2 distortion = texture(displacement_image, displacement_uv).rg;
	
	vec2 distort_uv = UV + distortion * 0.05f;
	
	vec4 leaf_texture = texture(leaf_image, distort_uv);
	
	vec3 leaf_albedo = leaf_texture.rgb * base_color.rgb;
	
	// need step alpha clip to fix flicker issue
	float alpha_mask = step(alpha_threshold, leaf_texture.a);
	if (alpha_mask < 0.5) {
        discard;
    }
	
	ALBEDO = leaf_albedo;
}