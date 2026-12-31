shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float carga = 1.;
void fragment(){
	vec2 u = UV; float n = 8.;
	float i = floor(u.x * n), f = fract(u.x * n);
	vec3 c = mix(vec3(1., .16, .06), vec3(.16, .85, .95), smoothstep(.2, .34, carga));
	float barra = step(.14, f) * step(f, .86) * step(.2, u.y) * step(u.y, .82);
	float marco = 1. - step(.03, u.x) * step(u.x, .97) * step(.06, u.y) * step(u.y, .94);
	float on = step((i + .5) / n, carga + .001);
	ALBEDO = vec3(.004, .012, .016) + c * (barra * mix(.05, 1.35, on) + marco * .35);
}
