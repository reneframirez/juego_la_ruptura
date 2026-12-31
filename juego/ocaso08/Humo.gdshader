shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D manchas : repeat_enable, filter_linear_mipmap;
uniform float semilla = 0.;
void vertex(){
	// gira solo sobre el eje vertical
	vec3 c = MODEL_MATRIX[3].xyz, d = normalize(vec3(INV_VIEW_MATRIX[3].x - c.x, 0., INV_VIEW_MATRIX[3].z - c.z));
	vec3 l = vec3(d.z, 0., -d.x);
	float k = 1. - UV.y;
	vec3 w = c + l * (VERTEX.x * (.35 + k * 1.1)) + vec3(0., VERTEX.y, 0.) + vec3(9., 0., 4.) * k * k;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.)).xyz;
}
void fragment(){
	float t = mod(TIME, 1000.) + semilla, k = 1. - UV.y;
	vec2 u = vec2((UV.x - .5) * .22, UV.y * .42);
	float a = texture(manchas, u + vec2(semilla, t * .018)).r, b = texture(manchas, u * 2.3 + vec2(-semilla, t * .031)).g;
	float n = a * .65 + b * .45;
	float borde = smoothstep(.5, .12, abs(UV.x - .5 + (b - .5) * .25));
	float d = borde * smoothstep(.36, .72, n + .12) * smoothstep(0., .06, k) * smoothstep(1., .45, k);
	vec3 c = mix(vec3(.035, .030, .034), vec3(.30, .19, .19), smoothstep(.3, .75, a) * (.35 + k * .65));
	c += vec3(1., .33, .08) * smoothstep(.16, 0., k) * n * .9;
	ALBEDO = c; ALPHA = d * .88;
}
