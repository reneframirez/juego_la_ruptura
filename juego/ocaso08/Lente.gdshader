shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
void fragment(){
	vec2 p = (UV - .5) * vec2(1., .98);
	float r = length(p);
	float punto = smoothstep(.028, .014, r);
	float aro = smoothstep(.016, .006, abs(r - .24)) * step(.05, min(abs(p.x), abs(p.y)) + .032 * step(.1, r));
	float brillo = smoothstep(.0, .9, UV.x + UV.y * .5 - .5) * .035;
	ALBEDO = vec3(1., .10, .05) * (punto * 1.6 + aro * .8) + vec3(.35, .5, .75) * brillo;
}
