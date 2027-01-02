shader_type spatial;
// Personajes de El Ultimo Tren: fotos de frente (UV) y de espalda (UV2) mezcladas segun COLOR.r. A = lo que brilla (ojos, visera, lineas)
uniform sampler2D piel : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 brillo : source_color = vec3(1., .6, .2);
uniform float fuerza = 1.;
uniform float pulido = 0.;
uniform float falla = 0.;
void fragment(){
	float k = COLOR.r;
	vec2 e = vec2(1.2 / 2048., 1.2 / 1024.);
	vec4 t = k > .97 ? texture(piel, UV2) : texture(piel, UV);
	if(k > .03 && k < .97) t = mix(t, texture(piel, UV2), smoothstep(.2, .8, k));
	vec2 u = k > .5 ? UV2 : UV;
	float l = dot(texture(piel, u).rgb, vec3(.33)), lx = dot(texture(piel, u + vec2(e.x, 0.)).rgb, vec3(.33)), ly = dot(texture(piel, u + vec2(0., e.y)).rgb, vec3(.33));
	vec3 n = NORMAL, T = normalize(cross(vec3(0., 1., 0.) + n.zxy * .01, n)), B = cross(n, T);
	NORMAL = normalize(n - (T * (lx - l) - B * (ly - l)) * mix(2.4, 1.3, pulido) * abs(k * 2. - 1.));
	float borde = pow(1. - clamp(dot(n, VIEW), 0., 1.), 3.);
	ALBEDO = t.rgb * (1. - t.a);
	ROUGHNESS = mix(.86, .3, pulido) ;
	SPECULAR = mix(.22, .7, pulido);
	EMISSION = brillo * t.a * fuerza + t.rgb * .09 + vec3(.10, .12, .14) * borde * (.25 + pulido) + brillo * falla * .12;
}
