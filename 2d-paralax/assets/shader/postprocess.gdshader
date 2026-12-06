shader_type canvas_item;

uniform sampler2D screen_texture: hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 vignette_color : source_color = vec4(0.323, 0.204, 0.213, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.88;
uniform float radius : hint_range(0.0, 20.0) = 7.6;
uniform float softness : hint_range(0.01, 1.0) = 0.7;
uniform float chroma_offset : hint_range(0.0, 8.0) = 5.0;



uniform float colors = 16.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - 0.5;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	centered.x *= aspect;
	float d = length(centered);
    vec4 col = texture(TEXTURE, uv);
	
	float r = radius * (1.0 - intensity * 0.5) * 0.15 * intensity;
	float edge = smoothstep(r, r + softness, d) * intensity;
	
	vec2 off = centered / max(d, 0.0001) * SCREEN_PIXEL_SIZE * chroma_offset * edge;
	vec3 col_vignette;
	col_vignette.r = texture(screen_texture, uv + off).r;
	col_vignette.g = texture(screen_texture, uv).g;
	col_vignette.b = texture(screen_texture, uv - off).b;

	float grey = dot(col_vignette, vec3(0.299, 0.587, 0.114));
	col_vignette = mix(col_vignette, vignette_color.rgb, clamp(edge * vignette_color.a, 0.0, 1.0));
		
	vec4 final_col = vec4(col_vignette, 1.0);

    COLOR = final_col;
}