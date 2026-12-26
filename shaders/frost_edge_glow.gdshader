shader_type canvas_item;
render_mode unshaded;

// 问号2 in 设置区: a breathing blue cold glow and creeping frost along the screen
// edges. The centre stays transparent so gameplay and UI remain fully readable.
uniform float intensity : hint_range(0.0, 1.5) = 1.0;
uniform vec4 glow_color : source_color = vec4(0.20, 0.60, 1.0, 1.0);
uniform vec4 edge_color : source_color = vec4(0.70, 0.94, 1.0, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	value += noise(p) * 0.55;
	value += noise(p * 2.03 + vec2(13.7, 4.1)) * 0.30;
	value += noise(p * 4.11 + vec2(3.2, 9.4)) * 0.15;
	return value;
}

void fragment() {
	vec2 uv = UV;
	// Screen-proportional edge distance (1280 x 720 aspect) so the glow has a
	// similar thickness on the left/right and top/bottom edges.
	float dx = min(uv.x, 1.0 - uv.x) * 0.888889;
	float dy = min(uv.y, 1.0 - uv.y);
	float edge = min(dx, dy);

	float breathe = 0.86 + 0.14 * sin(TIME * 1.6);
	float outer = smoothstep(0.32, 0.0, edge);
	float glow = pow(outer, 1.7) * 0.56;
	float rim = smoothstep(0.058, 0.0, edge) * 0.46;

	// A little extra cold light in the rounded corners.
	vec2 corner = abs(uv - 0.5) * 2.0;
	float corner_glow = smoothstep(1.22, 1.9, corner.x + corner.y) * 0.11;

	// Frost crystals and veins grow inward from the border; TIME makes them drift
	// almost imperceptibly so the frozen screen still feels alive.
	vec2 np = vec2(uv.x * 8.0, uv.y * 4.7);
	float n = fbm(np + vec2(TIME * 0.045, -TIME * 0.02));
	float veins = smoothstep(0.57, 0.78, n);
	float crystal_mask = smoothstep(0.235, 0.025, edge) * veins;
	float fine_veins = smoothstep(0.62, 0.84,
		fbm(vec2(uv.x * 19.0 + TIME * 0.03, uv.y * 11.0 - TIME * 0.02)))
		* smoothstep(0.19, 0.015, edge);
	float frost = crystal_mask * 0.42 + fine_veins * 0.18;

	float alpha = clamp((glow + rim + corner_glow + frost) * intensity * breathe, 0.0, 0.9);
	vec3 color = mix(glow_color.rgb, edge_color.rgb, clamp(rim * 1.8 + crystal_mask * 0.9, 0.0, 1.0));
	color += vec3(0.04, 0.11, 0.16) * rim;
	COLOR = vec4(color, alpha);
}
