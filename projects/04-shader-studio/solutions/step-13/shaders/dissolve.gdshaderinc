// A colour as it dissolves: amount 0 leaves it whole, 1 clears it. `grain` is
// this pixel's noise value: the pixel goes when amount passes it, and takes
// the edge colour just before.
vec4 dissolve_color(vec4 color, float amount, float grain, vec3 edge_rgb) {
	// smoothstep() rises from 0 to 1 as grain goes from its first value to
	// its second.
	float edge = 1.0 - smoothstep(amount, amount + 0.1, grain);
	color.rgb = mix(color.rgb, edge_rgb, edge * step(0.001, amount));
	// step(a, b) is 0 where b is less than a, and 1 elsewhere.
	color.a *= step(amount, grain);
	return color;
}
