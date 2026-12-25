shader_type spatial;
render_mode unshaded, cull_disabled;

// rear fog = F1 wet-weather light: soft pulse at 1 Hz
void fragment() {
	float p = smoothstep(0.2, 0.8, 0.5 + 0.5 * sin(TIME * 6.2832));
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * mix(0.10, 1.0, p);
}
