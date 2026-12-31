shader_type spatial;
render_mode cull_disabled;
uniform vec3 tint:source_color;
void vertex(){
 VERTEX.z+=UV.y*UV.y*.34*sin(TIME*2.+UV.y*4.+MODEL_MATRIX[3].z)+.065*sin(UV.x*25.);
}
void fragment(){
 float x=abs(UV.x-.5);
 float diamond=x*.9+abs(UV.y-.33);
 float paint=1.-smoothstep(.01,.019,abs(diamond-.158));
 paint=max(paint,1.-smoothstep(.01,.02,abs(x-.42)));
 if(UV.y>.89+abs(x-.22)*.41)discard;
 ALBEDO=mix(tint,vec3(.89,.72,.39),paint)*(.74+.17*sin(UV.x*25.));
 EMISSION=tint*.13;
 ROUGHNESS=.85;
 if(!FRONT_FACING) NORMAL=-NORMAL;
}
