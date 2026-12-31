shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D manchas : repeat_enable, filter_linear_mipmap;
void vertex(){
	vec3 c = MODEL_MATRIX[3].xyz, d = normalize(vec3(INV_VIEW_MATRIX[3].x - c.x, 0., INV_VIEW_MATRIX[3].z - c.z));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(c + vec3(d.z, 0., -d.x) * VERTEX.x * length(MODEL_MATRIX[0].xyz) + vec3(0., VERTEX.y * length(MODEL_MATRIX[1].xyz), 0.), 1.)).xyz;
}
void fragment(){
	float t = mod(TIME, 500.), k = 1. - UV.y; float s = fract(MODEL_MATRIX[3].x * .37 + MODEL_MATRIX[3].z * .13);
	float a = texture(manchas, vec2(UV.x * .35 + s, UV.y * .4 + t * .55)).r, b = texture(manchas, vec2(UV.x * .8 - s, UV.y * .7 + t * .9)).g;
	float x = abs(UV.x - .5 + (a - .5) * .45 * k) * 2.;
	float f = clamp((1. - x) * 1.5 - k * 1.25 + (a + b - .85) * .9, 0., 1.) * smoothstep(0., .08, k);
	ALBEDO = vec3(1.5, .52, .10) * f + vec3(1., .8, .35) * f * f * f;
}
