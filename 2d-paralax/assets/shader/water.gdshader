shader_type spatial;

uniform vec3 base_color : source_color;
uniform sampler2D foam_image : source_color, repeat_enable, filter_nearest;
uniform float alpha_amount : hint_range(0.0, 1.0) = 1.0;

uniform float scroll_speed : hint_range(0.0f, 5.0f) = 0.5f;
uniform float UV_scale = 1.0;

uniform float wave_speed : hint_range(0.0f, 5.0f) = 0.1f;
uniform float wave_height : hint_range(0.0f, 0.5f) = 0.1f;
uniform float wave_scale : hint_range(0.0f, 10.0f) = 0.5f;

void vertex() {
	vec3 pos = VERTEX;
    float displacement = sin((pos.x + pos.z) * wave_scale * TIME * 2.0f * PI * wave_speed) * wave_height;
	
	pos.y += displacement;
	
	VERTEX = pos;
}

void fragment() {
	vec2 scroll_uv = UV + TIME * scroll_speed;
	vec4 foam_texture = texture(foam_image, scroll_uv * UV_scale);
	ALBEDO = base_color.rgb * foam_texture.rgb;
	ALPHA = alpha_amount;
}

