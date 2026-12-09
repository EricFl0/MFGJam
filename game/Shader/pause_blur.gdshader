shader_type canvas_item;

uniform sampler2D screen_texture: hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_size: hint_range(0.0, 10.0) = 2.0;
uniform float dim: hint_range(0.0, 1.0) = 0.7;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_size;
	vec4 sum = vec4(0.0);
	for (int x = -3; x <= 3; x++) {
		for (int y = -3; y <= 3; y++) {
			sum += texture(screen_texture, SCREEN_UV + vec2(float(x), float(y)) * px);
		}
	}
	COLOR = vec4((sum / 49.0).rgb * dim, 1.0);
}