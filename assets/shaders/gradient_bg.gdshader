// Vertical gradient background shader.
// Apply to a full-viewport ColorRect.
shader_type canvas_item;

uniform vec4 color_top    : source_color = vec4(0.529, 0.808, 0.921, 1.0);   // #87CEEB
uniform vec4 color_mid    : source_color = vec4(0.722, 0.894, 0.969, 1.0);   // #b8e4f7
uniform vec4 color_bottom : source_color = vec4(0.831, 0.941, 0.627, 1.0);   // #d4f0a0

void fragment() {
	float t = UV.y;
	vec4 col;
	if (t < 0.4) {
		col = mix(color_top, color_mid, t / 0.4);
	} else {
		col = mix(color_mid, color_bottom, (t - 0.4) / 0.6);
	}
	COLOR = col;
}
