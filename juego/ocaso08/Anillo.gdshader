shader_type spatial;
// Aro de metal con una veta encendida
uniform vec3 color = vec3(.1, .8, 1.);
void fragment(){
	float s = fract(UV.x * 6.);
	float veta = smoothstep(.10, .06, abs(UV.y - .5)) * step(.12, s) * step(s, .88);
	ALBEDO = vec3(.12, .135, .15); METALLIC = .6; ROUGHNESS = .38;
	EMISSION = color * veta * 1.8;
}
