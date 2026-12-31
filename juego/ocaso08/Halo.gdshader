shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec3 color = vec3(.1, .8, 1.);
uniform float fuerza = 1.;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p = UV * 2. - 1.; float r = length(p), a = atan(p.y, p.x), t = mod(TIME, 628.);
	float g = max(0., 1. - r);
	float rayo = pow(.5 + .5 * sin(a * 7. + t * .5), 9.) + .7 * pow(.5 + .5 * sin(a * 11. - t * .3 + 1.), 14.);
	ALBEDO = color * (g * g * .55 + g * g * g * g * 1.6 + rayo * g * g * g * .55) * fuerza;
}
