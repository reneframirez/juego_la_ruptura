shader_type spatial;
// Carteles, frisos y fachadas con dibujo: el mismo arte de antes, iluminado con la carta de luz del mapa.
render_mode unshaded, shadows_disabled;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D luz : filter_linear, repeat_disable;
uniform sampler2D manchas : filter_linear_mipmap, repeat_enable;
uniform vec3 color_sol = vec3(2.1, 1.449, .945);
uniform float exposicion = 1.12;
uniform float emite = 0.;
uniform vec3 relleno = vec3(0.);
uniform vec4 apagones299 = vec4(0.);
global uniform float noche13;
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment(){
	vec3 t = texture(atlas, UV).rgb;
	vec4 L = texture(luz, UV2); L *= L; vec3 ind = L.rgb * 4.; ind += relleno * exp(-6. * dot(ind, vec3(.33)));
	float g = texture(manchas, vec2(wp.x + wp.z, wp.y) * .09).r;
	vec3 c = mix(vec3(dot(t, vec3(.3, .5, .2))), t, .8) * (.45 + .75 * g) * .72 * (ind + color_sol * L.a) * exposicion;
	float l = max(c.r, max(c.g, c.b));
	if(l > .5) c *= (.5 + .46 * (1. - exp((.5 - l) * 1.7))) / l;
	c += t * t * emite;
	if(apagones299.z + apagones299.w > 0.){
		vec2 dz = wp.zz - apagones299.xy; vec2 z2 = (1. - smoothstep(vec2(164.), vec2(430.), dz * dz + vec2(wp.x * wp.x))) * apagones299.zw;
		c *= 1. - .84 * max(z2.x, z2.y);
	}
	ALBEDO = c * mix(vec3(1.), vec3(.34, .38, .46), noche13);
}
