shader_type spatial;
render_mode unshaded, depth_draw_never, world_vertex_coords, cull_disabled;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec4 base_color : source_color = vec4(1.0);
uniform vec4 foam_color : source_color = vec4(1.0);
uniform vec4 foam_shadow_color : source_color = vec4(1.0);
uniform vec4 edge_color : source_color = vec4(1.0);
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

//edge detection
uniform float edge_spread = 0.4;
uniform float edge_softness = 0.6;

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
	
	float foam_mask = step(foam_alpha_threshold, foam_albedo.a);
	float shadow_mask = step(foam_alpha_threshold, foam_shadow_albedo.a);
	vec3 combined_albedo = mix(base_color.rgb, foam_albedo.rgb, foam_mask);
	vec3 final_albedo = mix(combined_albedo.rgb, foam_shadow_albedo.rgb, shadow_mask);
	//combined_albedo += shadow_mask;
	
	//edge detection
	float scene_depth = texture(depth_texture, SCREEN_UV).r * 2.0 - 1.0;
	vec4 scene_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, scene_depth, 1.0);
	scene_view.xyz /= scene_view.w;
	float gap = VERTEX.z - scene_view.z;
	float line = 1.0 - smoothstep(edge_spread * (1.0 - edge_softness), edge_spread + 0.001, gap);
	
	float tint = (displacement / wave_height + 1.0f) * 0.5f;
    tint = mix(1.0f - wave_darkening, 1.0f, tint);
	
	final_albedo *= mix(1.0f - wave_darkening, 1.0f, tint);
	float final_alpha = mix(base_color.a * total_alpha_amount, foam_albedo.a, foam_mask);
		
	ALBEDO = mix(final_albedo.rgb, edge_color.rgb, line);
	ALPHA = mix(final_alpha, edge_color.a, line);
}

