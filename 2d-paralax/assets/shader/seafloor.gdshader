shader_type spatial;
render_mode depth_draw_never, world_vertex_coords, cull_back;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec4 base_color : source_color = vec4(1.0);
uniform vec4 foam_color : source_color = vec4(1.0);
uniform sampler2D floor_image : source_color, repeat_enable, filter_nearest;
uniform sampler2D foam_image : source_color, repeat_enable, filter_nearest;
uniform sampler2D displacement_image : source_color, repeat_enable, filter_nearest;
uniform float foam_alpha_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float total_alpha_amount : hint_range(0.0, 1.0) = 0.6;

uniform float foam_scroll_speed : hint_range(0.0, 2.0) = 0.05;
uniform float foam_shadow_UV_offset : hint_range(0.0, 10.0) = 0.04;
uniform float foam_uv_scale : hint_range(0.0, 50.0) = 2.0;
uniform float shadow_uv_scale : hint_range(0.0, 5.0) = 1.0;
uniform float displacement_uv_scale : hint_range(0.0, 10.0) = 2.0;
uniform float displacement_uv_speed : hint_range(0.0, 2.0) = 0.15;


varying float displacement;
varying vec4 foam_alpha;


void fragment() {
	vec4 floor_texture = texture(floor_image, UV * foam_uv_scale);
	vec3 floor_albedo = floor_texture.rgb * base_color.rgb;
	
	vec2 displacement_uv = UV * displacement_uv_scale;
	displacement_uv += vec2(TIME * 0.15f, TIME * 0.15f * 0.5f);
	vec2 distortion = texture(displacement_image, displacement_uv).rg;
	
	vec2 scroll_uv = UV + TIME * (foam_scroll_speed / 2.0) + distortion * 0.1f;
	
	vec4 foam_albedo = texture(foam_image, scroll_uv * foam_uv_scale) * foam_color;
	
	float foam_mask = step(foam_alpha_threshold, foam_albedo.a);
	//vec3 combined_albedo = mix(base_color.rgb, foam_albedo.rgb, foam_mask);
	vec3 final_albedo = mix(floor_albedo, foam_albedo.rgb, foam_mask);
	//combined_albedo += shadow_mask;
	
	
	float final_alpha = mix(base_color.a * total_alpha_amount, foam_albedo.a, foam_mask);
		
	ALBEDO = final_albedo.rgb;
	ALPHA = final_alpha;
}

