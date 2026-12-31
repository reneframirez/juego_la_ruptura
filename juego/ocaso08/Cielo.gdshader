shader_type sky;
uniform sampler2D fondo : source_color, filter_linear, repeat_enable;
void sky(){
	vec3 d = EYEDIR;
	COLOR = texture(fondo, vec2(.5 + atan(d.x, -d.z) * .15915494, clamp(.9 - d.y * .869565, .035, .999))).rgb;
}
