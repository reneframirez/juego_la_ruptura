shader_type spatial;
// Cuerpo de los personajes (0.9): cara con su textura, ropa de tela con pliegues y guantes. COLOR = (camuflaje, guante, cara, sombra)
uniform vec4 cloth:source_color;
uniform vec4 face:source_color;
uniform sampler2D skin:source_color,filter_linear_mipmap;
uniform sampler2D normal_skin:hint_normal,filter_linear_mipmap;
uniform sampler2DArray pulido: filter_linear_mipmap, repeat_enable;
void fragment(){
	vec3 piel = texture(skin, UV).rgb;
	float g = COLOR.g, c = COLOR.b, o = COLOR.a;
	vec4 r = texture(pulido, vec3(UV2 * mix(6., 4., step(.5, g)), g > .5 ? 3. : 4.));
	float gris = dot(cloth.rgb, vec3(.3, .55, .15));
	vec3 t = mix(vec3(gris), cloth.rgb, .55) * 1.7 + .012;
	t *= mix(.62, 1.25, smoothstep(.44, .5, COLOR.r)) * mix(.8, 1., smoothstep(.6, .66, COLOR.r));
	t = mix(t, vec3(.022, .021, .020), g) * (.55 + .85 * r.a);
	ALBEDO = mix(t, piel * face.rgb * .8, c) * mix(.3, 1., o);
	vec3 n = NORMAL;
	vec3 e = normalize(cross(n, abs(n.y) < .9 ? vec3(0., 1., 0.) : vec3(1., 0., 0.)));
	vec2 d = (r.xy * 2. - 1.) * .55 * (1. - c);
	NORMAL = normalize(n + e * d.x + cross(n, e) * d.y);
	AO = o; AO_LIGHT_AFFECT = .5;
	ROUGHNESS = mix(clamp(r.z, .75, .97), .62, c);
	SPECULAR = mix(.2, .4, c);
	EMISSION = ALBEDO * .10;
}
