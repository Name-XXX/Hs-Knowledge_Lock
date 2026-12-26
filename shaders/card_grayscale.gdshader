shader_type canvas_item;

// The mural's left-hand reference card is drawn by a TextureRect. One placed card in
// the right-hand slot switches this uniform to 1.0, draining its colours to grayscale.
uniform float grayscale : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// In a canvas_item fragment shader COLOR already contains the TextureRect's
	// sampled texture multiplied by its modulate colour. Multiplying by TEXTURE again
	// squares the RGB values and made the original card far too dark.
	float luminance = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb = mix(COLOR.rgb, vec3(luminance), grayscale);
}
