shader_type spatial;
// Escenario horneado: capas de material x carta de luz (rgb rebotes, a sol) + brillo del sol y reflejo del cielo.
render_mode unshaded, shadows_disabled;
uniform sampler2DArray color_capas : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray relieve : filter_linear_mipmap, repeat_enable;
uniform sampler2D luz : filter_linear, repeat_disable;
uniform sampler2D cielo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D manchas : filter_linear_mipmap, repeat_enable;
uniform int nivel = 1;
uniform float exposicion = 1.12;
uniform vec3 sol = vec3(.521, .455, -.722);
uniform vec3 color_sol = vec3(2.1, 1.449, .945);
uniform float brillo_neon = 2.2;
uniform vec3 relleno = vec3(.150, .165, .205);
uniform float charcos = 0.;
uniform float viveza = 1.;
uniform vec4 apagones299 = vec4(0.);
// Noche de El Ultimo Tren: oscurece el mapa horneado y le suma linterna y fogatas
global uniform float noche13;
global uniform vec4 linterna13;
global uniform vec3 mira13;
global uniform vec4 fuego13_0;
global uniform vec4 fuego13_1;
global uniform vec4 fuego13_2;
global uniform vec4 fuego13_3;
vec3 brasa13(vec4 f, vec3 p, vec3 n){ vec3 q = f.xyz - p; float d = dot(q, q); return vec3(1., .46, .15) * f.w * max(.3 + .7 * dot(n, q / sqrt(d + .01)), 0.) * max(1. - d / 324., 0.) / (1. + d * .10); }
vec3 luces13(vec3 p, vec3 n){
	vec3 r = p - linterna13.xyz; float d = length(r) + .01; r /= d;
	vec3 l = vec3(1., .94, .80) * linterna13.w * smoothstep(.885, .972, dot(r, mira13)) * max(.12 - .88 * dot(n, r), 0.) * max(1. - d / 42., 0.) / (1. + d * d * .010);
	return l + brasa13(fuego13_0, p, n) + brasa13(fuego13_1, p, n) + brasa13(fuego13_2, p, n) + brasa13(fuego13_3, p, n);
}
const vec3 LUNA13 = vec3(.150, .200, .300);
varying vec3 wp;
varying vec3 wn;
varying flat int capa;
varying vec3 tinte;
void vertex(){
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	wn = NORMAL;
	capa = int(COLOR.a * 15. + .5);
	tinte = COLOR.rgb * COLOR.rgb;
	if(noche13 > 0. && capa == 15 && wp.y < .6) VERTEX.y -= 2.; // en la historia no hay aros de punto A y B
}
void fragment(){
	float luz_on = 1.;
	if(apagones299.z + apagones299.w > 0.){ // Cortar la luz de una zona en Sabotaje
		vec2 dz = wp.zz - apagones299.xy; vec2 z2 = (1. - smoothstep(vec2(164.), vec2(430.), dz * dz + vec2(wp.x * wp.x))) * apagones299.zw; luz_on = 1. - max(z2.x, z2.y);
	}
	if(capa == 15){ ALBEDO = (tinte * .75 + .25 * tinte.g) * brillo_neon * mix(.08, 1., luz_on); }
	else {
		vec3 n = normalize(wn), V = normalize(CAMERA_POSITION_WORLD - wp);
		vec4 L = texture(luz, UV2); L *= L; vec3 ind = L.rgb * 4.; float s = L.a;
		ind = mix(ind, vec3(dot(ind, vec3(.3, .5, .2))), .18); ind += relleno * exp(-6. * dot(ind, vec3(.33)));
		vec2 uv = UV; float hierba = 0.;
		if(capa == 13){ // suelo del bosque: UV.x lleva cuanto pasto hay
			uv = wp.xz * .294; hierba = smoothstep(.36, .64, UV.x + (texture(manchas, wp.xz * .06).g - .5) * 1.1);
		}
		vec3 alb = texture(color_capas, vec3(uv, float(capa))).rgb * 3. * tinte;
		if(capa == 13) alb = mix(alb, texture(color_capas, vec3(wp.xz * .23, 14.)).rgb * vec3(.255, .30, .135), hierba);
		// variacion grande: rompe la repeticion y ensucia
		vec2 pg = abs(n.y) > .7 ? wp.xz : vec2(wp.x + wp.z, wp.y);
		float g = texture(manchas, pg * .021).r;
		alb *= .72 + .56 * g;
		if(viveza < 1.) alb = mix(vec3(dot(alb, vec3(.4, .45, .15))), alb, viveza - .22 * smoothstep(.45, .7, g));
		vec3 spec = vec3(0.);
#ifndef SIMPLE
		// en calidad Bajo el relieve solo se calcula de cerca; los charcos se ven a cualquier distancia
		bool piso = n.y > .93;
		bool moja = piso && ((capa == 2 || capa == 8) || (charcos > 0. && (capa == 4 || capa == 10) && wp.y < .12));
		float det = nivel == 0 ? 0. : (nivel == 1 ? 1. - smoothstep(9., 17., distance(CAMERA_POSITION_WORLD, wp)) : 1.);
		if(det > 0. || (nivel > 0 && moja)){
			vec4 r = texture(relieve, vec3(uv, capa == 13 && hierba > .5 ? 14. : float(capa)));
			vec2 d = (r.xy * 2. - 1.) * det;
			bool metal = capa == 3 || capa == 8 || capa == 9;
			float agua = 0.;
			if((capa == 2 || capa == 8) && n.y > .93){
				agua = smoothstep(.58, .70, texture(manchas, wp.xz * .013 + .37).g + (.5 - r.a) * .16);
				d *= 1. - agua; alb *= 1. - .5 * agua;
			} else if(charcos > 0. && (capa == 4 || capa == 10) && n.y > .93 && wp.y < .12){
				agua = smoothstep(.62 - charcos * .2, .72 - charcos * .14, texture(manchas, wp.xz * .017 + .21).g + (.5 - r.a) * .2);
				d *= 1. - agua; alb *= 1. - .45 * agua;
			}
			vec3 an = abs(n); vec3 T, U;
			if(an.y > .7){ T = vec3(1., 0., 0.); U = vec3(0., 0., -1.); }
			else if(an.x > an.z){ T = vec3(0., 0., -sign(n.x)); U = vec3(0., 1., 0.); }
			else { T = vec3(sign(n.z), 0., 0.); U = vec3(0., 1., 0.); }
			vec3 m = normalize(n * max(r.x, .75) + (T * d.x + U * d.y) * 1.15);
			float a = max(dot(n, sol), .12);
			s *= clamp(dot(m, sol) / a, 0., 2.2);
			ind *= clamp(1. + dot(m - n, vec3(.25, .9, -.35)) * .9, .35, 1.7);
			alb *= mix(1., .55 + .6 * r.a, .7 * det);
			float ru = mix(clamp(r.z, .22, 1.), .05, agua); if(metal) ru = mix(ru * .85, .05, agua);
			vec3 R = reflect(-V, m); float nv = clamp(dot(m, V), 0., 1.);
			float F = mix(metal ? .16 : .03, 1., pow(1. - nv, 5.) * (1. - ru * .8));
			float ocl = clamp(dot(ind, vec3(.5)) * 1.1, 0., 1.);
			vec2 tc = vec2(.5 + atan(R.x, -R.z) * .15915494, clamp(.9 - abs(R.y) * .869565, .01, .88));
			vec3 env = textureLod(cielo, tc, 1. + ru * 7.).rgb;
			spec = env * env * 1.6 * F * ocl * (1. - ru * .55);
			vec3 H = normalize(V + sol); float e = exp2(10. * (1. - ru) + 1.);
			spec += color_sol * s * pow(max(dot(m, H), 0.), e) * (e + 8.) * .04 * (metal ? .35 : .06 + .3 * agua);
			spec *= max(det, agua);
			if(metal) alb *= mix(1., .85, det);
		}
#else
		if(capa == 3 || capa == 8 || capa == 9) alb *= .85;
#endif
		vec3 c = (alb * (ind + color_sol * s) + spec) * exposicion;
		// hombro suave: el sol no quema la piedra clara
		float l = max(c.r, max(c.g, c.b));
		if(l > .5) c *= (.5 + .46 * (1. - exp((.5 - l) * 1.7))) / l;
		if(luz_on < 1.) c = mix(c * vec3(.20, .30, .50) + vec3(.004, .010, .018), c, luz_on);
		if(noche13 > 0.) c = c * mix(vec3(1.), LUNA13, noche13) + alb * (luces13(wp, n) + vec3(.075, .105, .165) * noche13 * (.7 + .3 * n.y));
		ALBEDO = c;
	}
}
