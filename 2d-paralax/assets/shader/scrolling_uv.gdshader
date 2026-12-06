shader_type spatial;
render_mode blend_add, depth_draw_opaque, unshaded, cull_back;


uniform vec4 base_color : source_color = vec4(1.0);
uniform sampler2D texture_image : source_color, repeat_enable, filter_nearest;


uniform vec2 direction = vec2(1.0, 0.0);
uniform float scroll_speed : hint_range(0.0, 2.0) = 0.05;
uniform float uv_scale : hint_range(0.0, 5.0) = 1.0;

void fragment() {
	vec2 displacement_uv = UV * uv_scale;
	vec2 scroll_uv = UV + direction * scroll_speed * TIME;
	vec4 texture_scroll = texture(texture_image, scroll_uv);
	

	
		
	ALBEDO = texture_scroll.rgb * base_color.rgb;
	ALPHA = texture_scroll.a * base_color.a;
}

