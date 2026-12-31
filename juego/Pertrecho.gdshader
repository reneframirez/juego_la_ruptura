shader_type spatial;
// Piezas rigidas de los personajes (casco, arnes, mochila): color por vertice con metal y polimero gastados
uniform sampler2DArray pulido: filter_linear_mipmap, repeat_enable;
varying vec3 p;
varying flat vec3 eje;
void vertex(){ p = VERTEX; eje = abs(NORMAL); }
void fragment(){
	vec2 q = eje.y > .7 ? p.xz : (eje.x > eje.z ? p.zy : p.xy);
	vec3 a = COLOR.rgb * COLOR.rgb;
	float claro = max(a.r, max(a.g, a.b)), gris = dot(a, vec3(.3, .55, .15));
	bool cuero = a.r > a.b * 1.9 && claro < .3;
	vec4 r = texture(pulido, vec3(q * 3.2, cuero ? 3. : (claro > .3 ? 0. : 1.)));
	a = mix(vec3(gris), a, .72) * (claro > .3 ? .6 : 1.) * (.62 + .75 * r.a);
	vec3 n = NORMAL, t = normalize(cross(n, abs(n.y) < .9 ? vec3(0., 1., 0.) : vec3(1., 0., 0.)));
	vec2 d = (r.xy * 2. - 1.) * .35;
	NORMAL = normalize(n + t * d.x + cross(n, t) * d.y);
	ALBEDO = a;
	METALLIC = claro > .3 ? .35 : 0.;
	ROUGHNESS = clamp(r.z, .42, .95);
	EMISSION = a * .10;
}
