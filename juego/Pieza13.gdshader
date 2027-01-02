shader_type spatial;
// Piezas del tren, la mina y el campamento: mismas texturas del mapa, tinte en COLOR.rgb y capa en COLOR.a (15 = brilla)
uniform sampler2DArray color_capas : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray relieve : filter_linear_mipmap, repeat_enable;
uniform vec2 corte = vec2(-9999., 9999.);
uniform float encendido = 1.;
global uniform float noche13;
global uniform vec4 fuego13_0;
global uniform vec4 fuego13_1;
varying vec3 p;
varying vec3 q;
varying vec3 wp;
varying vec3 wn;
varying flat int capa;
varying vec3 tinte;
void vertex(){
	p = VERTEX; q = NORMAL; capa = int(COLOR.a * 15. + .5); tinte = COLOR.rgb * COLOR.rgb;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
vec3 brasa(vec4 f){ vec3 r = f.xyz - wp; float d = dot(r, r); return vec3(1., .46, .15) * f.w * max(.3 + .7 * dot(wn, r / sqrt(d + .01)), 0.) * max(1. - d / 324., 0.) / (1. + d * .10); }
void fragment(){
	if(wp.z < corte.x || wp.z > corte.y) discard;
	if(capa == 15){ ALBEDO = vec3(0.); EMISSION = tinte * 2.4 * encendido; ROUGHNESS = 1.; }
	else {
		vec3 a = abs(q); float esc = capa == 6 ? .55 : .42;
		vec2 u = (a.y > .7 ? p.xz : (a.x > a.z ? p.zy : p.xy)) * esc;
		if(capa == 6 && a.y > .7) u = u.yx;
		vec4 r = texture(relieve, vec3(u, float(capa)));
		vec3 t = texture(color_capas, vec3(u, float(capa))).rgb * 3.;
		ALBEDO = t * tinte * (.5 + .65 * r.a) * (.82 + .18 * clamp(p.y * .7, 0., 1.));
		vec3 n = NORMAL; vec3 T = normalize(cross(vec3(.01, 1., .02), n)); vec3 B = cross(n, T); vec2 d = r.xy * 2. - 1.;
		NORMAL = normalize(n + (T * d.x + B * d.y) * .7);
		bool metal = capa == 3 || capa == 8 || capa == 9;
		ROUGHNESS = metal ? clamp(r.z * .8, .3, 1.) : .9; METALLIC = metal ? .35 : 0.; SPECULAR = .35;
		// Rebote del cielo: que la sombra no quede negra
		EMISSION = ALBEDO * (vec3(.20, .24, .29) * (.45 + .55 * wn.y * .5 + .28) * mix(1.35, .22, noche13) + (brasa(fuego13_0) + brasa(fuego13_1)) * .6);
	}
}
