shader_type spatial;
render_mode cull_disabled;
uniform sampler2D atlas:source_color,filter_linear_mipmap_anisotropic;
uniform vec3 badge:source_color=vec3(0.);
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec3 base=COLOR.rgb;
 vec2 uv=(local.xz+local.y*vec2(.37,.75))*4.;
 float lod=clamp(log2(max(.01,length(fwidth(uv))*500.)),0.,5.);
 vec2 tile=vec2(base.r>base.g*1.2?1.:0.,1.);
 vec3 tex=textureLod(atlas,(tile+.02+fract(uv)*.96)*.5,lod).rgb;
 ALBEDO=base*(.69+tex.g*3.)+tex*.085;
 float weave=sin(uv.x*175.)*sin(uv.y*198.);
 ALBEDO*=.96+weave*.069;
 ROUGHNESS=.79-.11*weave;
 float stripe=1.-smoothstep(.003,.006,abs(local.z-.14));
 float wrist=1.-smoothstep(.001,.0025,abs(local.z+.273));
 if(length(badge)>.001){
  ALBEDO=mix(ALBEDO,badge*.48,(stripe+wrist)*.8);
  ALBEDO+=badge*.025;
 }
 RIM=.12;
 if(!FRONT_FACING)NORMAL=-NORMAL;
}
