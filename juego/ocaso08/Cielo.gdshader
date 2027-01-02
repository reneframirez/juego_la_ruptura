shader_type sky;
uniform sampler2D fondo : source_color, filter_linear, repeat_enable;
global uniform float noche13;
void sky(){
	vec3 d = EYEDIR;
	COLOR = texture(fondo, vec2(.5 + atan(d.x, -d.z) * .15915494, clamp(.9 - d.y * .869565, .035, .999))).rgb;
	if(noche13 > 0.){
		vec3 c = COLOR * mix(vec3(1.), vec3(.055, .085, .15), noche13);
		vec3 q = floor(d * 190.); float h = fract(sin(dot(q, vec3(12.99, 78.23, 37.72))) * 43758.5);
		c += vec3(.75, .82, 1.) * step(.9975, h) * fract(h * 917.) * smoothstep(.12, .5, d.y) * smoothstep(.5, 1., noche13);
		COLOR = c;
	}
}
