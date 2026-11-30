shader_type spatial;
render_mode world_vertex_coords, cull_disabled;

uniform vec4 base_color : source_color = vec4(1.0);
uniform vec4 foam_color : source_color = vec4(1.0);
uniform vec4 foam_shadow_color : source_color = vec4(1.0);
uniform sampler2D foam_image : source_color, repeat_enable, filter_nearest;
uniform sampler2D displacement_image : source_color, repeat_enable, filter_nearest;
uniform float foam_alpha_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float total_alpha_amount : hint_range(0.0, 1.0) = 0.6;

uniform float foam_scroll_speed : hint_range(0.0, 2.0) = 0.05;
uniform float foam_shadow_UV_offset : hint_range(0.0, 10.0) = 0.04;
uniform float foam_uv_scale : hint_range(0.0, 5.0) = 2.0;
uniform float shadow_uv_scale : hint_range(0.0, 5.0) = 1.0;
uniform float displacement_uv_scale : hint_range(0.0, 10.0) = 2.0;
uniform float displacement_uv_speed : hint_range(0.0, 2.0) = 0.15;

uniform float wave_speed : hint_range(0.0, 5.0) = 0.1;
uniform float wave_height : hint_range(0.0, 0.5) = 0.1;
uniform float wave_scale : hint_range(0.0, 10.0) = 0.5;
uniform float wave_darkening : hint_range(0.0, 1.0) = 0.5;

uniform sampler2D screen_texture : hint_screen_texture;
uniform sampler2D depth_texture : hint_depth_texture;

varying float displacement;
varying vec4 foam_alpha;

void vertex() {
	vec3 pos = VERTEX;
    displacement = sin((pos.x + pos.z) * wave_scale * TIME * 2.0f * PI * wave_speed) * wave_height;
	
	pos.y += displacement;
	
	VERTEX = pos;
}

void fragment() {
	vec2 displacement_uv = UV * displacement_uv_scale;
	displacement_uv += vec2(TIME * 0.15f, TIME * 0.15f * 0.5f);
	vec2 distortion = texture(displacement_image, displacement_uv).rg;
	
	vec2 scroll_uv = UV + TIME * (foam_scroll_speed / 2.0) + distortion * 0.1f;
	
	vec4 foam_albedo = texture(foam_image, scroll_uv * foam_uv_scale) * foam_color;
	vec4 foam_shadow_albedo = texture(foam_image, scroll_uv * shadow_uv_scale + foam_shadow_UV_offset) * foam_shadow_color;
	
	float tint = (displacement / wave_height + 1.0f) * 0.5f;
    tint = mix(1.0f - wave_darkening, 1.0f, tint);
	
	float foam_mask = step(foam_alpha_threshold, foam_albedo.a);
	float shadow_mask = step(foam_alpha_threshold, foam_shadow_albedo.a);
	vec3 combined_albedo = mix(base_color.rgb, foam_albedo.rgb, foam_mask);
	vec3 final_albedo = mix(combined_albedo.rgb, foam_shadow_albedo.rgb, shadow_mask);
	//combined_albedo += shadow_mask;
		
	ALBEDO = final_albedo.rgb * tint;
	ALPHA = mix(base_color.a * total_alpha_amount, foam_albedo.a, foam_mask);
}

