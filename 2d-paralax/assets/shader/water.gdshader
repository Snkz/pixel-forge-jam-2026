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

uniform vec3 edge_foam_color : source_color = vec3(1.0f);
uniform float edge_foam_thickness : hint_range(0.0f, 1.0f) = 0.1f;
uniform sampler2D edge_foam_random_texture : hint_default_black;
uniform float edge_foam_random_strength : hint_range(0.0f, 1.0f) = 0.1f;
uniform vec2 edge_foam_random_tiling = vec2(1.0f);
uniform float edge_foam_random_flow : hint_range(0.0f, 1.0f) = 0.5f;

uniform float absorption_strength : hint_range(0.0f, 20.0f) = 1.0f;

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
	
	float foam_mask = step(foam_alpha_threshold, foam_albedo.a);
	float shadow_mask = step(foam_alpha_threshold, foam_shadow_albedo.a);
	vec3 combined_albedo = mix(base_color.rgb, foam_albedo.rgb, foam_mask);
	vec3 final_albedo = mix(combined_albedo.rgb, foam_shadow_albedo.rgb, shadow_mask);
	//combined_albedo += shadow_mask;
	
	//depth checking and edge foam
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0f - 1.0f, depth, 1.0f);
	vec3 view_position = upos.xyz / upos.w;

	float raw_depth_offset = abs(view_position.z - VERTEX.z);
    
	float edge_foam_texture_sample = texture(edge_foam_random_texture, UV * edge_foam_random_tiling + TIME * edge_foam_random_flow).r;
	float edge_foam_depth_offset = raw_depth_offset - edge_foam_texture_sample * edge_foam_random_strength;
	float edge_foam = 1.0f - smoothstep(edge_foam_thickness, edge_foam_thickness + 0.01f, edge_foam_depth_offset);
	
	vec3 screen_color = texture(screen_texture, SCREEN_UV).rgb;
	float depth_fade = clamp(raw_depth_offset * absorption_strength, 0.0f, 1.0f);
	final_albedo.rgb = mix(screen_color, final_albedo.rgb, depth_fade);
	
	float tint = (displacement / wave_height + 1.0f) * 0.5f;
    tint = mix(1.0f - wave_darkening, 1.0f, tint);
	
	final_albedo *= mix(1.0f - wave_darkening, 1.0f, tint);
		
	ALBEDO = mix(final_albedo.rgb, edge_foam_color, edge_foam);
	ALPHA = mix(base_color.a * total_alpha_amount, foam_albedo.a, foam_mask);
}

