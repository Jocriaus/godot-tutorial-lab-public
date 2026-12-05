// A colour turned towards white: amount 0 leaves it as it is, 1 is all white.
vec3 flash_color(vec3 color, float amount) {
	return mix(color, vec3(1.0), amount);
}
