shader_type spatial;
render_mode cull_back;
// Arma y manos en primera persona: capas 0 metal 1 polimero 2 goma 3 cuero 4 tela 5 nogal; recibe la luz del mapa
uniform sampler2DArray pulido : filter_linear_mipmap, repeat_enable;
uniform sampler2D ao : filter_linear_mipmap, repeat_disable;
uniform vec3 coat : source_color = vec3(.3);
uniform bool coated = false;
uniform float realce = 1.;
uniform float relleno = .16;
uniform vec3 badge : source_color = vec3(0.);
varying flat int capa;
varying vec3 tinte;
varying vec3 nl;
varying vec3 pl;
varying flat mat3 mv;
void vertex(){
	capa = int(COLOR.a * 15. + .5);
	tinte = COLOR.rgb * COLOR.rgb;
	nl = NORMAL; pl = VERTEX; mv = mat3(MODELVIEW_MATRIX);
}
void fragment(){
	vec4 r = texture(pulido, vec3(UV, float(min(capa, 5))));
	vec3 n = normalize(nl), an = abs(n), T, U;
	if(an.y > an.x && an.y > an.z){ T = vec3(1., 0., 0.); U = vec3(0., 0., -1.); }
	else if(an.x > an.z){ T = vec3(0., 0., -sign(n.x)); U = vec3(0., 1., 0.); }
	else { T = vec3(sign(n.z), 0., 0.); U = vec3(0., 1., 0.); }
	vec2 d = r.xy * 2. - 1.;
	n = normalize(n + (T * d.x + U * d.y) * (capa == 0 ? .35 : .55));
	NORMAL = normalize(mv * n);
	float o = texture(ao, UV2).r;
	vec3 a = tinte;
	if(coated && (capa < 2 || capa == 5) && a.r > .02) a = mix(a, coat * .45, .6);
	if(capa < 3 || capa == 5) a *= capa == 0 ? mix(1., realce, .6) : realce;
	a *= capa == 5 ? .30 + 1.25 * r.a : .62 + .75 * r.a;
	EMISSION = capa == 15 ? tinte * 1.6 : a * relleno * o;
	if(length(badge) > .001 && capa == 4) a = mix(a, badge * .3, smoothstep(.012, .008, abs(pl.z - .13)) * .85);
	ALBEDO = a * mix(.35, 1., o);
	AO = o; AO_LIGHT_AFFECT = .55;
	METALLIC = capa == 0 ? .55 : 0.;
	ROUGHNESS = clamp(r.z, .28, .95);
	SPECULAR = capa == 4 ? .15 : .45;
}
