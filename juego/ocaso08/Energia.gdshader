shader_type spatial;
// Nucleo: esfera de plasma
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform vec3 color = vec3(.1, .8, 1.);
uniform sampler2D manchas : repeat_enable, filter_linear_mipmap;
void fragment(){
	float t = mod(TIME, 400.);
	float a = texture(manchas, UV * vec2(1.2, .7) + vec2(t * .07, t * -.045)).r, b = texture(manchas, UV * vec2(2.1, 1.3) - vec2(t * .09, t * .03)).g;
	float v = pow(clamp(1. - abs(a - b) * 5., 0., 1.), 3.);
	float f = 1. - clamp(dot(NORMAL, VIEW), 0., 1.);
	ALBEDO = color * (.35 + v * 1.5 + f * f * 1.4) + vec3(1.) * v * (1. - f) * .7;
}
