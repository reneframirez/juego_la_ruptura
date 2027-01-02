shader_type spatial;
// Agua quieta con ondas: refleja la foto del cielo del mapa, sin volver a dibujar la escena.
render_mode unshaded, shadows_disabled;
uniform sampler2D cielo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D manchas : filter_linear_mipmap, repeat_enable;
uniform vec3 fondo = vec3(.022, .050, .055);
uniform vec3 sol = vec3(.521, .455, -.722);
uniform vec3 color_sol = vec3(2.1, 1.449, .945);
global uniform float noche13;
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment(){
	vec3 V = CAMERA_POSITION_WORLD - wp; float dist = length(V); V /= dist;
	vec2 a = texture(manchas, wp.xz * .11 + vec2(TIME * .013, TIME * .007)).rg, b = texture(manchas, wp.zx * .047 - vec2(TIME * .006, TIME * .011)).rg;
	vec2 d = (a - .5) * .30 + (b - .5) * .34; d *= 1. / (1. + dist * .012);
	vec3 n = normalize(vec3(d.x, 1., d.y)); vec3 R = reflect(-V, n); R.y = abs(R.y);
	float F = .03 + .97 * pow(1. - clamp(dot(n, V), 0., 1.), 5.);
	vec3 e = textureLod(cielo, vec2(.5 + atan(R.x, -R.z) * .15915494, clamp(.9 - R.y * .869565, .02, .88)), 1.5).rgb;
	vec3 c = mix(fondo * (.7 + .6 * b.g), e * e * .95, clamp(F * 1.25, 0., .92));
	c += color_sol * pow(max(dot(normalize(V + sol), n), 0.), 220.) * 1.6;
	ALBEDO = c * mix(vec3(1.), vec3(.10, .15, .25), noche13);
}
