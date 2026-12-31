shader_type sky;
uniform sampler2D fondo:source_color,filter_linear,repeat_enable;
uniform vec4 ambiente :source_color=vec4(1.);
void sky(){
 vec3 d=EYEDIR;
 vec2 tex=vec2(.5+atan(d.x,-d.z)*.15915494,clamp(.9-d.y*.869565,.001,.999));
 COLOR=texture(fondo,tex).rgb*ambiente.rgb;
}
