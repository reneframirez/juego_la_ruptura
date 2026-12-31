shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D atlas:repeat_enable,filter_linear_mipmap;
uniform float night=0.;
uniform float mojado=0.;
uniform float nieve=0.;
varying vec3 tint;
varying vec2 uv;
varying float clase;
varying float ao;
varying float top;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 w=abs(n);
 uv=(w.y>.68?p.xz:(w.z>w.x?p.xy:p.zy))*.156;
 clase=COLOR.a;
 top=max(0.,n.y);
 ao=(.67+.4*max(0.,dot(n,vec3(-.57,.63,.51))))*(.55+.45*smoothstep(-.16,1.42,p.y));
 tint=sqrt(max(vec3(.006),COLOR.rgb));
}
void fragment(){
 vec4 a=texture(atlas,uv);
 vec3 rgb=tint*(.64+.37*a.b+.31*a.r-.23*smoothstep(.47,.78,a.g));
 if(clase>.68 && clase<.77)rgb=mix(rgb,vec3(.42,.23,.12),smoothstep(.51,.84,a.r)*.75);
 if(clase>.25 && clase<.38)rgb*=.81+.22*smoothstep(.0,.07,fract(uv.y*21.));
 if(clase>.16 && clase<.24 || clase>.79 && clase<.88)rgb=vec3(.19,.29,.36)*(.69+.45*a.r);
 if(clase>.39 && clase<.61){
  float scar=smoothstep(.44,.69,a.g+.16*(1.-ao));
  rgb=mix(rgb,rgb*vec3(1.17,.77,.56),scar*.62);
  rgb*=1.-scar*.29*smoothstep(.415,.49,abs(fract(uv.y*20.)-.5));
 }
 rgb=mix(rgb*ao*(1.-mojado*.25),vec3(.72,.8,.86),nieve*top*.74);
 rgb*=mix(vec3(1.),vec3(.24,.31,.48),night);
 if(clase>.79 && clase<.88)rgb=mix(rgb,tint*1.4,night);
 ALBEDO=(clase>.96 || (clase>.61 && clase<.66))?tint*1.3:rgb;
}
