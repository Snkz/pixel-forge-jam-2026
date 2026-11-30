shader_type spatial;
render_mode world_vertex_coords, cull_disabled;

uniform vec4 base_color : source_color = vec4(1.0f);
uniform vec4 foam_color : source_color = vec4(1.0f);
uniform vec4 foam_shadow_color : source_color = vec4(1.0f);
uniform sampler2D foam_image : source_color, repeat_enable, filter_nearest;
uniform float foam_alpha_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float total_alpha_amount : hint_range(0.0, 1.0) = 0.6;

uniform float foam_scroll_speed : hint_range(0.0f, 2.0f) = 0.05f;
uniform float foam_shadow_UV_offset : hint_range(0.0f, 10.0f) = 0.04f;
uniform float UV_scale = 1.0;

uniform float wave_speed : hint_range(0.0f, 5.0f) = 0.1f;
uniform float wave_height : hint_range(0.0f, 0.5f) = 0.1f;
uniform float wave_scale : hint_range(0.0f, 10.0f) = 0.5f;
uniform float wave_darkening : hint_range(0.0f, 1.0f) = 0.5f;

varying float displacement;
varying vec4 foam_alpha;

void vertex() {
	vec3 pos = VERTEX;
    displacement = sin((pos.x + pos.z) * wave_scale * TIME * 2.0f * PI * wave_speed) * wave_height;
	
	pos.y += displacement;
	
	VERTEX = pos;
}

void fragment() {
	vec2 scroll_uv = UV + TIME * foam_scroll_speed;
	vec4 foam_albedo = texture(foam_image, scroll_uv * UV_scale) * foam_color;
	vec4 foam_shadow_albedo = texture(foam_image, scroll_uv * UV_scale + foam_shadow_UV_offset) * foam_shadow_color;
	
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

