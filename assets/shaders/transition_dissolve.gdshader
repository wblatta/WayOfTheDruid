shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.0, 0.2) = 0.05;
uniform vec4 edge_color : source_color = vec4(0.83, 0.63, 0.09, 1.0);

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    // Simple noise-free dissolve based on UV distance from center
    float dist = length(UV - vec2(0.5));
    float threshold = progress * 1.2;
    float edge = smoothstep(threshold - edge_width, threshold, dist);
    float alpha = 1.0 - edge;
    vec3 final_color = mix(tex.rgb, edge_color.rgb, smoothstep(threshold - edge_width, threshold - edge_width * 0.5, dist) * (1.0 - edge));
    COLOR = vec4(final_color, tex.a * alpha);
}
