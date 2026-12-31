shader_type spatial;
// Objetos moviles o que se rompen (cajas, estantes): mismos materiales, con la luz del mapa en vivo
uniform sampler2DArray color_capas : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2DArray relieve : filter_linear_mipmap, repeat_enable;
uniform float capa = 6.;
uniform float escala = .45;
uniform vec3 tinte = vec3(.2);
varying vec3 p;
varying vec3 q;
void vertex(){ p = VERTEX; q = NORMAL; }
void fragment(){
	vec3 a = abs(q); vec2 u = (a.y > .7 ? p.xz : (a.x > a.z ? p.zy : p.xy)) * escala;
	vec4 r = texture(relieve, vec3(u, capa));
	ALBEDO = texture(color_capas, vec3(u, capa)).rgb * 3. * tinte * (.55 + .6 * r.a);
	ROUGHNESS = r.z; METALLIC = capa == 3. ? .35 : 0.;
}
