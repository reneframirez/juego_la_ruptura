shader_type spatial;
// Equipo de los personajes (0.9). UV proyeccion en metros; UV2.x material (capa de pulido.res, 15 = luz); UV2.y zona con color de equipo; COLOR.a sombra
uniform vec4 accent: source_color;
uniform bool uniforme = false;
uniform int trama = 0;
uniform sampler2DArray pulido: filter_linear_mipmap, repeat_enable;
varying flat int capa;
varying float zona;
varying float alto;
void vertex(){ capa = int(UV2.x + .5); zona = UV2.y; alto = VERTEX.y; }
void fragment(){
	vec4 r = texture(pulido, vec3(UV * (capa == 4 ? 7. : 3.), float(min(capa, 5))));
	vec3 n = NORMAL;
	vec3 t = normalize(cross(n, abs(n.y) < .9 ? vec3(0., 1., 0.) : vec3(1., 0., 0.)));
	vec2 d = (r.xy * 2. - 1.) * (capa == 4 ? .55 : .35);
	NORMAL = normalize(n + t * d.x + cross(n, t) * d.y);
	float o = COLOR.a;
	vec3 a = COLOR.rgb;
	a *= a;                                             // color guardado en sRGB
	vec3 eq = accent.rgb * accent.rgb * .62 + .02;
	if(uniforme) a = mix(a, a * (.55 + accent.rgb * .9), .5);
	float gasto = smoothstep(.58, .9, r.a);
	a = mix(a, eq * (1. - .45 * gasto), zona * .82);
	a *= .62 + .75 * r.a;
	ALBEDO = a * mix(.3, 1., o);
	AO = o; AO_LIGHT_AFFECT = .5;
	METALLIC = capa == 0 ? .6 : 0.;
	ROUGHNESS = clamp(r.z, capa == 4 ? .8 : .42, .96);
	SPECULAR = capa == 4 ? .2 : .42;
	float borde = pow(1. - clamp(dot(n, VIEW), 0., 1.), 3.);
	EMISSION = capa == 15 ? accent.rgb * 1.15 : a * .10 * o + (uniforme ? accent.rgb * borde * .16 : vec3(0.)) + eq * zona * .10;
}
