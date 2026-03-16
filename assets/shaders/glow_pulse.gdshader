// Pulsing glow overlay for interactive buildings.
// Apply as ShaderMaterial on a full-rect ColorRect overlaid on the building.
shader_type canvas_item;

uniform float pulse_speed : hint_range(0.5, 5.0) = 2.0;
uniform vec4  glow_color  : source_color = vec4(0.961, 0.784, 0.259, 1.0);   // gold

void fragment() {
	float pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);
	vec4 tex    = texture(TEXTURE, UV);
	COLOR = tex + glow_color * pulse * tex.a * 0.35;
}
