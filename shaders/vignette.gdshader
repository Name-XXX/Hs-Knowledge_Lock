shader_type canvas_item;
render_mode unshaded;

uniform float intensity : hint_range(0.0, 1.0) = 0.42;
uniform float softness : hint_range(0.05, 1.0) = 0.78;
uniform vec4 tint : source_color = vec4(0.025, 0.04, 0.075, 1.0);

void fragment() {
	vec2 p = UV - vec2(0.5);
	p.x *= 1.04;
	p.y *= 0.94;
	float d = length(p);
	float edge = smoothstep(0.31, softness, d);
	// A very slight top-edge falloff keeps the title plaque readable without crushing
	// the centre of the room.
	float top = smoothstep(0.25, 0.0, UV.y) * 0.08;
	COLOR = vec4(tint.rgb, clamp(edge * intensity + top, 0.0, 0.7));
}
