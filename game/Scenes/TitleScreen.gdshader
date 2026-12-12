shader_type canvas_item;

uniform float corner_radius : hint_range(0.0, 100.0) = 20.0;

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	// Adjust for button scale/rect using derivative of UV
	vec2 rect_size = vec2(1.0 / fwidth(UV.x), 1.0 / fwidth(UV.y));
	vec2 pos = UV * rect_size;
	vec2 half_size = rect_size * 0.5;
	float r = min(corner_radius, min(half_size.x, half_size.y));
	vec2 d = abs(pos - half_size) - (half_size - vec2(r));
	float dist = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
	float alpha = 1.0 - smoothstep(-1.0, 1.0, dist);
	COLOR.a *= alpha;
}