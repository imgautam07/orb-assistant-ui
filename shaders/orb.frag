// Your Guide orb — fragment shader (Flutter runtime effect).
// Uniform order matters: OrbPainter sets them by index.
#version 460 core
#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;   // 0,1
uniform float T;      // 2  time (already multiplied by speed)
uniform float A;      // 3  speech level 0..1
uniform vec4 W;       // 4..7   state weights: idle, listening, thinking, speaking
uniform vec4 E;       // 8..11  emotion weights: calm, joy, empathy, curious
uniform vec4 PH;      // 12..15 integrated phases

out vec4 fragColor;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float h1(float x){return fract(sin(x*91.3458)*47453.5453);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int i=0;i<4;i++){v+=a*n(p);p=p*2.03+7.1;a*=.5;}return v;}
mat3 rx(float a){float c=cos(a),s=sin(a);return mat3(1,0,0,0,c,s,0,-s,c);}
mat3 ry(float a){float c=cos(a),s=sin(a);return mat3(c,0,-s,0,1,0,s,0,c);}
mat3 rz(float a){float c=cos(a),s=sin(a);return mat3(c,s,0,-s,c,0,0,0,1);}
vec3 emo(vec3 c){c=mix(c,vec3(.55,.90,1.),E.y*.30);c=mix(c,vec3(.72,.36,.95),E.z*.26);c=mix(c,vec3(.36,.96,.92),E.w*.30);return c;}
vec3 sat(vec3 c,float k){return clamp(mix(vec3(dot(c,vec3(.333))),c,k),0.,1.);}
vec3 pal(int k){
 // 0 magenta-pink, 1 cobalt blue, 2 cyan, 3 violet
 vec3 m= k==0?vec3(.92,.34,.86):k==1?vec3(.26,.40,1.):k==2?vec3(.30,.84,.98):vec3(.56,.46,1.);
 return emo(m);}
vec4 over(vec4 a,vec4 b){return a+b*(1.-a.a);}
void main(){
 vec2 fc=FlutterFragCoord().xy;
 vec2 p=(fc-.5*uSize)/min(uSize.x,uSize.y);
 p.y=-p.y; // Flutter is y-down
 float idle=W.x,lis=W.y,thk=W.z,spk=W.w,joy=E.y,emp=E.z,cur=E.w;
 float r=length(p);
 float br=.5+.5*sin(PH.z);
 float Rb=.25*(1.+(.022+.02*joy+.02*emp)*(br-.5)*(idle+thk+.5*lis)-.05*lis+.11*spk*A+.04*thk*sin(T*1.9)+.035*joy-.03*emp);
 vec2 q=p*3.;vec2 w=vec2(fbm(q+T*.08),fbm(q+4.3-T*.07));
 vec4 O=vec4(0.);
 float fa=atan(p.y,p.x)+T*.05+1.6*(fbm(p*1.6+T*.04)-.5);
 vec3 fw=vec3(.5+.5*cos(fa),.5+.5*cos(fa-2.094),.5+.5*cos(fa-4.189));fw=fw*fw;fw/=fw.x+fw.y+fw.z;
 vec3 field=pal(0)*fw.x+pal(2)*fw.y+pal(3)*fw.z;
 field=mix(field,pal(1),smoothstep(.15,.45,r)*.25);
 field=sat(field,1.05);
 mat3 G=rz(PH.x*.11+.4*sin(T*.07))*ry(.9*sin(PH.x*.083)+.3)*rx(.7*sin(PH.x*.061+1.)+.5);
 float wob=1.+1.6*cur+.8*thk;
 vec4 RB=vec4(0),RF=vec4(0);
 vec3 tAcc=vec3(0);float wAcc=0.;
 float Rc=Rb*.80;
 for(int i=0;i<5;i++){float fi=float(i);
  float L=9.+6.*h1(fi*3.1);float tl=T+h1(fi*7.7)*L;float gen=floor(tl/L);float u=fract(tl/L);
  float life=smoothstep(0.,.2,u)*(1.-smoothstep(.72,1.,u));
  float g1=h1(gen*1.7+fi*13.1),g2=h1(gen*2.9+fi*5.3),g3=h1(gen*4.1+fi*7.9);
  float zz=1.-(fi+.5)/5.;float s=sqrt(1.-zz*zz);float ph=fi*2.39996;
  vec3 nb=vec3(s*cos(ph),s*sin(ph),zz);
  vec3 nn=G*(rz((g2-.5)*1.1+.12*wob*sin(T*.31+fi*1.7))*rx((g1-.5)*.6+.10*wob*sin(T*.27+fi*2.3))*nb);
  vec3 uu=normalize(vec3(-nn.y,nn.x,0.)+1e-5);vec3 v=cross(nn,uu);
  float rr=Rb*(.98+.32*g3+.025*sin(T*.5+fi*1.3)-.06*lis+.16*spk*A*(.5+.5*sin(PH.y*4.+fi*1.05)))
          *mix(.86,1.,smoothstep(0.,.3,u))*mix(1.,1.08,smoothstep(.72,1.,u));
  float wa=.003+.003*thk+.008*spk*A+.003*cur;
  vec2 oc=Rb*.12*vec2(h1(gen*3.3+fi*2.7)-.5,h1(gen*5.1+fi*1.9)-.5)+Rb*.04*vec2(sin(T*.21+fi),cos(T*.17+fi*1.3));
  vec2 pw=p-oc+wa*vec2(sin(p.y*7.+T*.6+fi*1.3),cos(p.x*6.-T*.5+fi*2.1));
  float bl=max(length(v.xy),.06);vec2 vn=v.xy/bl;
  vec2 qq=vec2(dot(pw,uu.xy),dot(pw,vn));
  vec2 ab=vec2(rr,rr*bl);
  vec2 e=qq/ab;float Le=length(e);
  vec2 g=e/ab/max(Le,1e-4);float d=abs(Le-1.)/max(length(g),1e-4);
  float th=atan(e.y,e.x);
  float dep=sin(th)*sign(v.z)*min(abs(v.z)*3.,1.);
  float edgeOn=smoothstep(.10,.5,bl);
  float clip=smoothstep(rr*1.12,rr*.98,abs(qq.x))*smoothstep(rr*1.2,rr*.9,length(pw));
  float ea=PH.y*(.45+.3*h1(fi+2.))+fi*2.1;
  float glowT=clamp(pow(.5+.5*cos(th-ea),3.)+pow(.5+.5*cos(th-ea*1.37+2.),6.)*(.3+.5*joy+.4*spk*A),0.,1.3);
  float cf=.5+.5*sin(th+T*.45+fi*1.3);
  vec3 hu=mix(field,pal(int(mod(fi,4.))),.12+.06*cf);
  float wv=.9+.2*sin(th*2.+T*.4+fi);
  float wl=(mix(.017,.013,lis)+.003*idle+.004*emp)*wv*(1.+.2*glowT);
  float wg=.055+.015*spk*A+.01*emp;
  float line=(exp(-d*d/(wl*wl))*(.34+.18*glowT)+exp(-d*d/(wg*wg))*(.14+.12*glowT))*clip;
  float vis=mix(.35,1.,.5+.5*dep)*edgeOn*life*(1.+.3*spk*A+.15*joy-.1*emp);
  float al=clamp(line*vis,0.,1.);
  vec3 lc=mix(sat(hu,.8),vec3(.97,.97,1.),.22+glowT*.12); // softer, pastel rings
  vec4 RR=vec4(lc*al,al);
  float fw2=smoothstep(-.2,.2,dep);
  RF=over(RR*fw2,RF);RB=over(RR*(1.-fw2),RB);
  float sw=exp(-d*d/(.05*.05))*clip*life*edgeOn*(.5+.5*glowT);
  tAcc+=hu*sw;wAcc+=sw;
 }
 O=over(RB,O);
 float cs=1.+.05*(br-.5)+.13*spk*A-.06*lis+.05*joy+.04*emp;
 float rc=r/(Rc*cs);
 float sw2=PH.w*.12+.8*exp(-rc*1.5);mat2 m2=mat2(cos(sw2),-sin(sw2),sin(sw2),cos(sw2));
 vec2 cp=m2*p/(Rc*cs);
 float plasma=fbm(cp*1.2+vec2(0.,-PH.w*.15)+w*.4);
 float body=exp(-rc*rc*1.15);
 float hot=exp(-rc*rc*2.6);
 float corona=exp(-rc*1.2)*smoothstep(.1,.9,rc)*.55*1.;
 float bodyCut=1.;
 vec3 tint=wAcc>1e-4?tAcc/wAcc:vec3(1.);
 float tk=clamp(wAcc*1.1,0.,.55);
 // iridescent glass core instead of a white sun
 float sweep=.5+.5*sin(atan(cp.y,cp.x)*1.+PH.x*.35+plasma*2.2);
 vec3 core=mix(pal(1),pal(0),smoothstep(.15,.85,sweep));
 core=mix(core,pal(2),smoothstep(.45,1.,plasma)*.55);
 core=sat(core,.8);
 core=mix(core,vec3(.97,.97,1.),.32); // pastel, softer
 vec3 sc=mix(core,vec3(1.),hot*.5);
 float rim=smoothstep(.45,1.05,rc)*(1.-smoothstep(1.05,1.6,rc));
 sc=mix(sc,pal(3),rim*.18);
 vec2 hp=cp-vec2(-.34,.40);float spec=exp(-dot(hp,hp)*9.)*.35+exp(-dot(hp,hp)*2.2)*.08;
 sc+=vec3(spec);
 float ca=bodyCut*clamp(body*(.80+.15*plasma)+corona,0.,1.)*(.92+.12*spk*A+.05*thk+.06*joy-.08*emp);
 
 vec4 SUN=vec4(sc*ca,ca);
 O=over(SUN,O);
 O=over(RF,O);
 O*=smoothstep(.5,.36,r);
 fragColor=O;

}
