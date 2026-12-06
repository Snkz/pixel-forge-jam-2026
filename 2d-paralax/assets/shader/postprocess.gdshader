shader_type canvas_item;

uniform vec2 pixel_resolution = vec2(320.0, 180.0);
uniform float colors = 4.0;

void fragment() {
    vec2 pixel_uv = floor(UV * pixel_resolution) / pixel_resolution;

    vec4 col = texture(TEXTURE, pixel_uv);

    float brightness = dot(
        col.rgb,
        vec3(0.299, 0.587, 0.114)
    );

    float bands = floor(brightness * colors)
        / (colors - 1.0);

    vec3 shaded_color = col.rgb
        * (bands / max(brightness, 0.001));

    COLOR = vec4(
        clamp(shaded_color, 0.0, 1.0),
        col.a
    );
}