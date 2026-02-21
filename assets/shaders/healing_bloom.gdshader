shader_type canvas_item;

uniform float bloom_intensity : hint_range(0.0, 2.0) = 0.0;
uniform vec4 bloom_color : source_color = vec4(0.83, 0.63, 0.09, 1.0);
uniform float pulse_speed : hint_range(0.0, 5.0) = 1.0;

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    float pulse = (sin(TIME * pulse_speed) + 1.0) * 0.5;
    vec3 bloom = bloom_color.rgb * bloom_intensity * pulse;
    COLOR = vec4(tex.rgb + bloom * tex.a, tex.a);
}
