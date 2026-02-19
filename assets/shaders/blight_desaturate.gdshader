shader_type canvas_item;

uniform float blight_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 blight_tint : source_color = vec4(0.5, 0.5, 0.5, 1.0);

void fragment() {
    vec4 tex = texture(TEXTURE, UV);
    float gray = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
    vec3 desaturated = mix(tex.rgb, vec3(gray), blight_amount);
    vec3 tinted = mix(desaturated, blight_tint.rgb, blight_amount * 0.3);
    COLOR = vec4(tinted, tex.a);
}
