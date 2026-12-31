shader_type spatial;
uniform vec4 cloth:source_color;
uniform vec4 face:source_color;
uniform sampler2D skin:source_color,filter_linear_mipmap;
uniform sampler2D normal_skin:hint_normal,filter_linear_mipmap;
varying float head;
void vertex(){
 head=smoothstep(1.502,1.565,VERTEX.y)*(1.-smoothstep(.11,.18,abs(VERTEX.x)));
}
void fragment(){
 vec3 tex=texture(skin,UV).rgb;
 ALBEDO=mix(cloth.rgb*(.66+tex.r*1.2),tex*face.rgb,head);
 NORMAL_MAP=texture(normal_skin,UV).rgb;
 ROUGHNESS=.77;
}
