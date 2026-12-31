shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D skyline:source_color,filter_linear_mipmap,repeat_enable;
varying vec2 uv;
varying float visible;
void vertex(){
 uv=vec2(abs(NORMAL.x)>.55?VERTEX.z:VERTEX.x,-VERTEX.y)*vec2(.043,.024);
 visible=.47+smoothstep(4.,37.,VERTEX.y)*.48;
}
void fragment(){ALBEDO=texture(skyline,uv).rgb*visible;}
