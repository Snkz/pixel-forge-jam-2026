shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;

uniform sampler2D sprite_texture : source_color, filter_nearest;

void vertex() {
	
	mat4 billboard_matrix = mat4(
        INV_VIEW_MATRIX[0],
        INV_VIEW_MATRIX[1],
        INV_VIEW_MATRIX[2],
        MODEL_MATRIX[3]
    );

    MODELVIEW_MATRIX = VIEW_MATRIX * billboard_matrix;
}

void fragment() {
	
	vec4 sprite = texture(sprite_texture, UV);

    ALBEDO = sprite.rgb;
    ALPHA = sprite.a;
}