// A small path tracer. x runs right-down, y left-down, z up; the plate is 200 by 200 and its top is z=0.
precision highp float; precision highp int;
uniform vec2 uSize; uniform int uFrame; uniform sampler2D uTex;
out vec4 outColor;
#define PI 3.14159265
uint st; uint h(){st=st*747796405u+2891336453u;uint w=((st>>((st>>28u)+4u))^st)*277803737u;return (w>>22u)^w;} float rnd(){return float(h())/4294967296.;}
float h1(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+1.),f.x),f.y);}
float bx(vec3 p,vec3 b,float r){vec3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float mm(vec3 p,vec3 a,vec3 b,float r){return bx(p-(a+b)*.5,(b-a)*.5,r);}
float cap(vec3 p,vec3 a,vec3 b,float r){vec3 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.))-r;}
float cylz(vec3 p,float r,float hh){vec2 d=vec2(length(p.xy)-r,abs(p.z)-hh);return min(max(d.x,d.y),0.)+length(max(d,0.));}
float cyly(vec3 p,float r,float hh,float o){vec2 d=vec2(length(p.xz)-r,abs(p.y)-hh)+o;return min(max(d.x,d.y),0.)+length(max(d,0.))-o;}
float frame(vec3 p,vec3 b,float e){p=abs(p)-b;vec3 q=abs(p+e)-e;return min(min(length(max(vec3(p.x,q.y,q.z),0.))+min(max(p.x,max(q.y,q.z)),0.),length(max(vec3(q.x,p.y,q.z),0.))+min(max(q.x,max(p.y,q.z)),0.)),length(max(vec3(q.x,q.y,p.z),0.))+min(max(q.x,max(q.y,p.z)),0.));}
void U(inout vec2 a,float d,float m){if(d<a.x)a=vec2(d,m);}
float decal(vec2 uv,vec4 r){if(uv.x<0.||uv.y<0.||uv.x>1.||uv.y>1.)return 0.;return textureLod(uTex,(r.xy+uv*r.zw)/2048.,0.).r;}
float screw(vec3 p,float R){float d=cylz(p,R,.5);d=max(d,-bx(p-vec3(0,0,.55),vec3(R*.7,R*.16,.35),0.));return max(d,-bx(p-vec3(0,0,.55),vec3(R*.16,R*.7,.35),0.));}
//DATA
#if SCENE==0
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 float pcb=mm(p,vec3(12,12,2.),vec3(188,188,5.),.35);vec2 cc=abs(p.xy-100.)-81.;pcb=max(pcb,3.4-length(cc));U(r,pcb,4.);
 U(r,length(vec2(max(abs(length(cc)-4.)-.7,0.),max(abs(p.z-5.)-.12,0.)))-.05,5.);
 U(r,cylz(vec3(cc,p.z-1.),3.,1.2),19.);
 if(p.z<48.){vec3 q;
 float fr=mm(p,vec3(36,28,4.5),vec3(164,166,7.4),.5);fr=max(fr,-mm(p,vec3(40,32,3),vec3(160,162,9),1.));U(r,fr,6.);
 U(r,mm(p,vec3(40,32,4.5),vec3(160,162,5.8),.1),30.);
 q=p;q.x=abs(q.x-100.)+100.;q.y-=41.*clamp(round((p.y-56.)/41.),0.,2.);U(r,mm(q,vec3(149.5,38,5),vec3(157.5,74,9.),.15),31.);
 U(r,mm(p,vec3(54,36,5.5),vec3(146,158,10.5),.5),2.);
 float k=clamp(round((p.x-58.9)/2.84),0.,29.);{float x=58.9+float(SPIKE)*2.84;U(r,mm(p,vec3(x-.6,42,10),vec3(x+.6,152,13.+FIN[SPIKE]*27.),.2),2.);}
 for(float a=-1.;a<2.;a++){float n=clamp(k+a,0.,29.);float x=58.9+n*2.84;U(r,mm(p,vec3(x-.6,42,10),vec3(x+.6,152,13.+FIN[int(n)]*27.),.2),2.);}
 q=p;q.xy=abs(q.xy-vec2(100,97))-vec2(43.6,58.);U(r,screw(q-vec3(0,0,11.4),2.),19.);U(r,cylz(q-vec3(0,0,10.6),2.6,.35),22.);
 q=p;q.x-=6.4*clamp(round((p.x-29.)/6.4),0.,22.);U(r,mm(q,vec3(26.9,178,4.9),vec3(31.1,188.06,5.15),.03),5.);
 q=p;q.x-=9.6*clamp(round((p.x-32.)/9.6),0.,14.);U(r,mm(q,vec3(29.2,169.6,4.8),vec3(34.8,173.4,7.6),.4),abs(q.x-32.)<1.7?21.:22.);
 q=p;q.y-=19.6*clamp(round((p.y-46.)/19.6),0.,5.);U(r,mm(q,vec3(169,38.2,4.8),vec3(184.5,53.8,15.5),1.2),23.);U(r,mm(q,vec3(168.2,41.5,4.8),vec3(185.3,50.5,7.6),.3),22.);
 q=p;q.y-=15.*clamp(round((p.y-46.)/15.),0.,7.);vec3 e=q-vec3(25.,46,10.4);U(r,cylz(e,5.3,5.6)-.25,6.);U(r,cylz(e-vec3(0,0,-5.2),5.8,.7),3.);U(r,mm(q,vec3(20.6,43.4,15.9),vec3(23.4,48.6,16.45),.05),3.);
 }return r;}
#elif SCENE==1
float bub(vec3 p,vec3 c,vec2 s){p-=c;vec2 q=abs(p.xz)-s+7.;float d=length(max(q,0.))+min(max(q.x,q.y),0.)-7.;
 vec2 t=p.xz-vec2(-s.x+12.,-s.y+1.);vec2 a=vec2(-5,0),b=vec2(6,0),e=vec2(-6,-9.);
 vec2 e0=b-a,e1=e-b,e2=a-e,v0=t-a,v1=t-b,v2=t-e;vec2 p0=v0-e0*clamp(dot(v0,e0)/dot(e0,e0),0.,1.),p1=v1-e1*clamp(dot(v1,e1)/dot(e1,e1),0.,1.),p2=v2-e2*clamp(dot(v2,e2)/dot(e2,e2),0.,1.);
 float sg=sign(e0.x*e2.y-e0.y*e2.x);vec2 m=min(min(vec2(dot(p0,p0),sg*(v0.x*e0.y-v0.y*e0.x)),vec2(dot(p1,p1),sg*(v1.x*e1.y-v1.y*e1.x))),vec2(dot(p2,p2),sg*(v2.x*e2.y-v2.y*e2.x)));
 float tr=-sqrt(m.x)*sign(m.y)-.8;d=min(d,tr);vec2 w=vec2(d,abs(p.y)-4.5)+1.6;return min(max(w.x,w.y),0.)+length(max(w,0.))-1.6;}
void bubble(inout vec2 r,vec3 p,vec3 c,vec2 s,float m){float o=bx(p-c,vec3(s.x+1.,8.,s.y+14.),0.);if(o>4.){U(r,o+1.,m);return;}
 float d=bub(p,c,s);vec3 q=p-c;q.x-=12.*clamp(round(q.x/12.),-1.,1.);d=max(d,-cyly(q-vec3(0,4.7,0),3.7,1.2,.2));U(r,d,m);U(r,cyly(q-vec3(0,3.4,0),3.6,.4,.1),3.);
 U(r,cap(p,vec3(c.xy,1.),vec3(c.xy,c.z-s.y+1.),.75),19.);U(r,cylz(p-vec3(c.xy,.7),6.5,.7)-.15,6.);}
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 float o=mm(p,vec3(8,26,0),vec3(147,185,28),0.);
 if(o>3.)U(r,o+1.,24.);else{vec3 q;
 float b=mm(p,vec3(16,30,1),vec3(144,172,25),.5);b=max(b,-mm(p,vec3(22,46,18.),vec3(138,166,30),1.5));
 b=max(b,.22-abs(p.y-41.));                                             // seam in the lid
 vec3 v=p;v.y-=8.6*clamp(round((p.y-60.)/8.6),0.,11.);v.z-=8.*clamp(round((p.z-9.)/8.),0.,1.);b=max(b,-mm(v,vec3(142.6,57.4,6.),vec3(150,62.6,12.),1.8));U(r,b,24.);
 U(r,mm(p,vec3(22,46,17),vec3(138,166,18.6),.1),30.);
 for(float l=0.;l<5.;l++){U(r,mm(p,vec3(26,49.+l*23.6,18),vec3(134,50.2+l*23.6,20.6),.2),22.);}
 for(int i=0;i<NREQ;i++){vec4 a=REQ[i];float y=49.+(a.z-42.)/25.*23.6+3.6;U(r,mm(p,vec3(a.x,y,18.2),vec3(a.y,y+16.,20.4),.7),7.);}
 U(r,mm(p,vec3(22.2,46.2,23.7),vec3(137.8,165.8,24.6),.15),14.);
 q=p;q.x=abs(p.x-80.)+80.;q.y=abs(p.y-101.)+101.;U(r,screw(q-vec3(141,168.8,24.9),1.3),19.);
 q=p;q.x-=30.*clamp(round((p.x-35.)/30.),0.,3.);q.z-=11.2*clamp(round((p.z-7.6)/11.2),0.,1.);
 U(r,mm(q,vec3(20.8,171,2.6),vec3(49.2,176.,12.9),.6),26.);U(r,mm(q,vec3(23,175.5,3.6),vec3(47,178.,6.3),.7),28.);U(r,mm(q,vec3(23.6,177.4,4.1),vec3(31.5,178.6,5.8),.3),9.);
 U(r,length(q-vec3(45.4,176.1,10.3))-1.05,29.);U(r,length(q-vec3(41.4,176.1,10.3))-1.05,7.);
 q=p;q.x=abs(p.x-80.)+80.;U(r,mm(q,vec3(140,171,1),vec3(148,174,25),.3),24.);U(r,cap(q,vec3(145,180,6),vec3(145,180,20),1.1),19.);U(r,cap(q,vec3(145,173,6),vec3(145,180,6),1.1),19.);U(r,cap(q,vec3(145,173,20),vec3(145,180,20),1.1),19.);
 }
 bubble(r,p,vec3(175,58,35),vec2(27,18),8.);bubble(r,p,vec3(172.5,150,33),vec2(24,16.5),9.);return r;}
#elif SCENE==2
const float SH=1.;const vec2 PH=vec2(27,29.5);
vec3 pg(vec3 p,out vec2 id){id=clamp(round((p.xy-vec2(36,37))/vec2(64,63.5)),vec2(0),vec2(2,2));vec3 q=p-vec3(vec2(36,37)+id*vec2(64,63.5),0);float a=(h1(id+3.)-.5)*.2;if(id==vec2(1,1))a=.02;q.xy=mat2(cos(a),-sin(a),sin(a),cos(a))*q.xy;return q;}
vec3 lens(vec3 p){p-=vec3(109,109.5,10.5);float a=.045;p.xz=mat2(cos(a),sin(a),-sin(a),cos(a))*p.xz;return p;}
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 vec2 id;vec3 q=pg(p,id);float n=2.+floor(h1(id)*4.);if(id==vec2(1,1))n=3.;float m=id==vec2(1,1)?27.:13.;
 float k=clamp(floor(q.z/SH),0.,n-1.);
 for(float a=-1.;a<2.;a++){float l=clamp(k+a,0.,n-1.);vec2 f=(vec2(h1(id*7.+l),h1(id*5.-l))-.5)*(l==n-1.?1.:2.2);vec3 e=q-vec3(f,(l+.5)*SH);if(l==n-1.){float h=h1(id+9.);float w=h<.34?max(q.x/PH.x+q.y/PH.y-.9,0.):h<.67?max(q.x/PH.x-q.y/PH.y-.9,0.):max(-q.x/PH.x+q.y/PH.y-.9,0.);e.z-=w*w*3.;}U(r,bx(e,vec3(PH,SH*.42),.05)*.8,m);}
 q=lens(p)/1.42;if(length(q)<75.){vec2 z=vec2(1e3,0);float l=length(q.xy);
 vec2 d=abs(vec2(l-25.4,q.z))-vec2(1.5,2.3)+.7;U(z,length(max(d,0.))+min(max(d.x,d.y),0.)-.7,19.);
 vec3 e=q-vec3(30,0,0);vec2 c=vec2(length(e.yz)-1.9,abs(e.x)-4.)+.3;U(z,length(max(c,0.))+min(max(c.x,c.y),0.)-.3,19.);
 e=q-vec3(35.5,0,0);c=vec2(length(e.yz)-3.5,abs(e.x)-1.8)+.5;U(z,length(max(c,0.))+min(max(c.x,c.y),0.)-.5,5.);
 e=q-vec3(48,0,0);c=vec2(length(e.yz)-3.7,abs(e.x)-11.)+1.5;U(z,length(max(c,0.))+min(max(c.x,c.y),0.)-1.5,9.);
 float R=560.;float gl=max(length(q-vec3(0,0,R-1.2))-R,length(q+vec3(0,0,R-1.2))-R);U(z,max(gl,l-24.6),14.);U(r,z.x*1.42,z.y);}
 return r;}
#elif SCENE==3
const float CK=1.18;void con(inout vec2 R_,vec3 p,vec3 c,float m){p=(p-c)/CK;vec3 b=vec3(30,13,12.4);float o=bx(p,b+.8,0.);if(o>2.5){U(R_,(o+.8)*CK,m);return;}vec2 r=vec2(1e3,0);
 float w=smoothstep(-.35,.35,sin(p.x*1.16+.6)),t=smoothstep(-.35,.35,sin(p.x*.8));
 vec3 q=abs(p);float dy=q.y-(b.y-1.5+w*.95),dz=p.z-(b.z-1.1+t*.6),dx=p.x-(b.x-1.2);
 float d=max(max(max(dy,dz),dx),max(-p.x-b.x+1.,-p.z-b.z+1.));U(r,d*.55,m);
 U(r,frame(p,b,1.05)-.15,m);
 U(r,bx(q-b+vec3(1.2,1.2,1.2),vec3(1.7),.25),28.);
 vec3 e=vec3(p.x-b.x+.3,abs(p.y),p.z);U(r,cap(e,vec3(0,3.2,-10.8),vec3(0,3.2,10.8),.42),19.);U(r,cap(e,vec3(0,8.6,-10.8),vec3(0,8.6,10.8),.42),19.);
 U(r,bx(e-vec3(.4,5.4,-2.2),vec3(.3,2.4,.45),.15),19.);U(r,bx(e-vec3(-.7,0,0),vec3(.4,.25,11.),.05),3.);
 U(R_,r.x*CK,r.y);}
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 con(r,p,vec3(44,160,14.9),15.);con(r,p,vec3(95,103,14.9),16.);
 con(r,p,vec3(155,21,14.9),17.);con(r,p,vec3(154.4,54,14.9),17.);con(r,p,vec3(155.6,21.2,44.6),17.);con(r,p,vec3(154.1,53.7,44.6),17.);return r;}
#elif SCENE==5
// Three server racks.
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 float k=clamp(round((p.x-42.)/58.),0.,2.);vec3 q=p-vec3(42.+58.*k,117.,0);float o=bx(q-vec3(0,0,35),vec3(26,29,36),0.);if(o>4.){U(r,o+1.,24.);return r;}
 float s=bx(q-vec3(0,0,35.),vec3(25,27,33.5),1.);s=max(s,-mm(q,vec3(-22.4,22,5.6),vec3(22.4,33,65.3),.5));s=max(s,.2-abs(q.y-6.));U(r,s,24.);U(r,bx(q-vec3(0,0,35.),vec3(24.4,21,32.8),1.),3.);
 float n=clamp(floor((q.z-6.4)/5.85),0.,9.),t=h1(vec2(k*3.+5.,n+2.));vec3 u=vec3(q.x,q.y-25.4,q.z-6.4-(n+.5)*5.85);
 U(r,bx(u-vec3(0,-3.,0),vec3(21.9,3.,2.7),.3),t<.62?3.:28.);
 if(t<.62){float i=clamp(round(u.x/5.25+3.5),0.,7.);vec3 e=vec3(u.x-(i-3.5)*5.25,u.y,u.z);float c=h1(vec2(i+k*9.,n+.5));
  U(r,bx(e-vec3(0,.1,0),vec3(2.3,.7,2.25),.3),28.);U(r,bx(e-vec3(0,.9,-1.),vec3(1.8,.45,.5),.2),c<.2?7.:6.);if(c>.35)U(r,length(e-vec3(1.2,.8,1.1))-.42,c>.62?29.:7.);}
 else{U(r,length(u-vec3(18.6,.1,.4))-.75,29.);U(r,length(u-vec3(16.2,.1,.4))-.75,7.);U(r,bx(vec3(abs(u.x)-12.5+5.,u.y-.6,u.z),vec3(4.,.5,.55),.25),6.);}
 U(r,mm(q,vec3(-24.5,26.6,1.6),vec3(24.5,27.7,3.2),.3),7.);
 vec3 f=vec3(abs(q.x)-11.5,abs(q.y)-12.5,q.z-68.5);U(r,cylz(f,8.,.4),3.);U(r,max(abs(length(f.xy)-8.)-.5,abs(f.z)-.7),6.);U(r,cylz(f,2.6,.8),28.);
 return r;}
#elif SCENE==6
// A network switch and a patch panel, joined by cables. bez is the distance to a curve in the plane.
float bez(vec2 p,vec2 A,vec2 B,vec2 C){vec2 a=B-A,b=A-2.*B+C,c=a*2.,d=A-p;float kk=1./dot(b,b),kx=kk*dot(a,b),ky=kk*(2.*dot(a,a)+dot(d,b))/3.,kz=kk*dot(d,a),P=ky-kx*kx,q=kx*(2.*kx*kx-3.*ky)+kz,h=q*q+4.*P*P*P,r;
 if(h>=0.){h=sqrt(h);vec2 x=(vec2(h,-h)-q)/2.,u=sign(x)*pow(abs(x),vec2(1./3.));float t=clamp(u.x+u.y-kx,0.,1.);vec2 e=d+(c+b*t)*t;r=dot(e,e);}
 else{float z=sqrt(-P),v=acos(q/(P*z*2.))/3.,m=cos(v),n=sin(v)*1.732050808;vec2 t=clamp(vec2(m+m,-n-m)*z-kx,0.,1.);vec2 e=d+(c+b*t.x)*t.x,f=d+(c+b*t.y)*t.y;r=min(dot(e,e),dot(f,f));}return sqrt(r);}
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 float o=mm(p,vec3(14,20,0),vec3(186,150,50),0.);if(o>3.){U(r,o+1.,24.);return r;}
 float i=clamp(round((p.x-25.)/11.54),0.,13.),x=25.+i*11.54,l=p.z>25.5?1.:0.;
 for(float m=0.;m<2.;m++){vec3 b=p-vec3(0,0,m*23.);float s=mm(b,vec3(15,22,3),vec3(185,92,24.4),.8);
  for(float u=0.;u<2.;u++){vec3 c=b-vec3(x,92,8.6+u*10.2);s=max(s,-bx(c,vec3(4.3,6.,3.7),.4));U(r,bx(c-vec3(0,-5.7,0),vec3(4.1,.3,3.5),.1),5.);U(r,length(c-vec3(3.4,.1,4.75))-.6,h1(vec2(i+m*20.,u+1.))<.6?29.:7.);
   float w=m==u?1.:2.;if(h1(vec2(i+3.,w))<(w==1.?.8:.7)){float k=h1(vec2(i*1.7+2.,w+13.));float y=k<.5?9.:k<.84?8.:3.;U(r,bx(c-vec3(0,1.6,0),vec3(3.6,5.2,3.),.7),20.);U(r,bx(c-vec3(0,7.6,0),vec3(2.2,2.2,2.),.8),y);}}
  U(r,s,24.);}
 U(r,cylz(vec3(abs(p.x-100.)-76.,abs(p.y-57.)-26.,p.z-1.5),4.,1.6),20.);
 if(p.y>88.){for(float w=1.;w<3.;w++)if(h1(vec2(i+3.,w))<(w==1.?.8:.7)){float k=h1(vec2(i*1.7+2.,w+13.)),j=h1(vec2(i+1.,w+8.));float y=k<.5?9.:k<.84?8.:3.;float a=w==1.?41.8:31.6,e=w==1.?8.6:18.8;
   U(r,length(vec2(bez(p.yz,vec2(100,a),vec2(w==1.?152.+j*36.:122.+j*12.,(a+e)*.5-(w==1.?7.:3.)),vec2(100,e)),p.x-x))-1.55,y);}
  if(abs(p.x-x)<5.77)U(r,6.-abs(p.x-x),1.);}
 return r;}
#elif SCENE==7
// A pile of written pages with a pen on top.
const vec2 PC=vec2(101,100),PS=vec2(56,68);const float TH=1.75;
vec2 tn(vec2 p,float a){return mat2(cos(a),-sin(a),sin(a),cos(a))*p;}
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 float o=bx(p-vec3(PC,12),vec3(74,82,20),0.);if(o>5.){U(r,o+1.,13.);return r;}
 float k=clamp(floor(p.z/TH),0.,12.);
 for(float a=-1.;a<2.;a++){float l=clamp(k+a,0.,12.);vec2 f=(vec2(h1(vec2(l,3.)),h1(vec2(l,8.)))-.5)*5.;float g=l==12.?.03:(h1(vec2(l,5.))-.5)*.12;if(l==12.)f=vec2(0);if(l==11.){g=-.09;f=vec2(-2.,2.);}
  vec3 e=vec3(tn(p.xy-PC-f,g),p.z-(l+.5)*TH);if(l>10.){float w=max(e.x/PS.x-e.y/PS.y-1.25,0.);e.z-=w*w*(l==12.?14.:7.);}U(r,bx(e,vec3(PS,TH*.42),.06)*.75,l==12.?34.:l==11.?27.:13.);}
 vec3 A=vec3(70,150,26.1),B=vec3(139,121,26.1),d=normalize(B-A);U(r,cap(p,A,B,3.1),9.);U(r,cap(p,A-d*1.,A-d*3.5,2.5),19.);U(r,cap(p,A-d*6.,A-d*9.5,1.1),19.);U(r,cap(p,B+d*1.5,B+d*5.,2.7),3.);U(r,cap(p,B-d*17.,B-d*15.6,3.35),19.);U(r,cap(p+vec3(0,0,-3.4),B-d*15.,B+d*1.,.8),19.);
 return r;}
#else
void bot(inout vec2 r,vec3 p,vec2 c,float k,float m){p=(p-vec3(c,0))/k;float o=bx(p-vec3(0,0,23),vec3(19,19,24),0.);if(o>4.){U(r,(o+2.)*k,m);return;}
 vec2 a=vec2(1e3,0);vec3 s=vec3(p.x,abs(p.y),p.z);
 float bd=bx(p-vec3(0,0,8.),vec3(8.6,9.6,5.4),3.2);bd=max(bd,.16-abs(p.z-9.6));U(a,bd,33.);U(a,bx(p-vec3(0,0,8.),vec3(8.3,9.3,5.1),3.),3.);
 U(a,bx(p-vec3(8.4,0,6.6),vec3(.5,3.2,1.5),.4),11.);U(a,length((p-vec3(8.9,0,6.6))*vec3(1,1,1))-.55,29.);
 for(float i=0.;i<3.;i++)U(a,cylz(p-vec3(0,0,13.4+i*.95),4.9-.5*mod(i,2.),.36)-.1,3.);
 U(a,cyly(s-vec3(0,10.4,10.),2.7,1.1,.4),19.);U(a,cap(s,vec3(.6,12.4,9.6),vec3(3.6,12.9,5.2),1.75),33.);U(a,length(s-vec3(4.4,13.,3.9))-1.75,3.);
 U(a,bx(s-vec3(0,5.6,1.7),vec3(8.4,2.7,1.7),1.6),32.);for(float i=-1.;i<2.;i++)U(a,cyly(s-vec3(i*5.2,8.2,1.75),1.2,.35,.1),6.);
 vec3 hq=p-vec3(0,0,25.6);float hd=bx(hq,vec3(14.2,15.,10.4),4.2);hd=max(hd,.17-abs(p.x+3.));             // seam round the head
 float vs=bx(p-vec3(14,0,25.6),vec3(3,12.2,7.4),2.4);U(a,max(hd,-vs),m);U(a,bx(hq,vec3(13.7,14.5,9.9),3.9),3.);
 U(a,max(bx(hq,vec3(13.7,14.5,9.9),3.8),vs+.22),11.);
 vec3 e=s-vec3(13.65,5.1,25.8);e.x*=1.;U(a,length(vec3(max(abs(e.x)-.1,0.),max(abs(e.y)-.55,0.),max(abs(e.z)-1.5,0.)))-1.35,12.);
 U(a,length(p-vec3(13.7,0,30.4))-.8,14.5);
 vec3 er=s-vec3(0,15.,25.6);float ed=cyly(er,5.2,1.3,.35);ed=max(ed,-(cyly(er-vec3(0,1.3,0),3.7,.5,.05)));U(a,ed,19.);U(a,cyly(er-vec3(0,.6,0),3.5,.6,.2),3.);U(a,cyly(er-vec3(0,1.,0),1.1,.7,.15),6.);
 vec3 sc=vec3(abs(p.x+6.)-0.,abs(p.y)-10.,p.z-36.);U(a,screw(sc,.95),6.);
 U(a,cylz(p-vec3(-6,0,36.4),1.9,.8)-.15,3.);U(a,cap(p,vec3(-6,0,36.5),vec3(-6.4,0,41.),.8),32.);U(a,length(p-vec3(-6.4,0,41.6))-1.7,9.);
 U(r,a.x*k,a.y);}
vec2 map(vec3 p){vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);
 float i=clamp(round((p.y-25.)/47.5),0.,3.);bot(r,p,vec2(29,25.+i*47.5),1.12,9.);
 bot(r,p,vec2(136,64),1.52,10.);
 vec3 q=p-vec3(148,154,0);U(r,bx(q-vec3(.9,-.6,.5),vec3(30,32,.45),.1),13.);U(r,bx(q-vec3(0,0,1.5),vec3(30,32,.45),.1),34.);
 return r;}
#endif
struct Mat{vec3 a;float metal,rough,coat;vec3 e;};
const vec3 OR=vec3(.74,.125,.02),YE=vec3(.78,.36,.055);
float fbm(vec2 p){return noise(p)*.5+noise(p*2.1+7.)*.27+noise(p*4.3+3.)*.15+noise(p*8.7)*.08;}
float scr(vec2 p){float s=0.;for(float i=0.;i<4.;i++){float a=h1(vec2(i,2.))*3.14;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float r=floor(q.y*1.3);float c=abs(fract(q.y*1.3)-.5-.2*sin(q.x*.03+r));s+=smoothstep(.03,.0,c)*step(.8,h1(vec2(r,i)))*smoothstep(.45,.7,noise(vec2(q.x*.05,r)));}return min(s,1.);}
Mat mat(float id,vec3 p,inout vec3 n,float edge){int i=int(id+.5);Mat m=Mat(vec3(.5),0.,.5,0.,vec3(0));vec3 b=vec3(0);
 vec2 s=abs(n.z)>.6?p.xy:abs(n.x)>.6?p.yz:p.xz;float g=fbm(s*.16),f=fbm(s*1.3);
 if(i==1){m.a=vec3(.011);m.rough=.24;float w=smoothstep(.1,.3,edge);m.a=mix(m.a,vec3(.42),w);m.metal=w*.8;}
 else if(i==2){m.a=mix(vec3(.96,.33,.13),vec3(.92,.27,.095),g);m.metal=.6;m.rough=.22+.05*g;}
 else if(i==3){m.a=vec3(.02);m.rough=.34+.1*f;}
 else if(i==4){m.a=vec3(.008,.04,.024);m.rough=.26+.08*g;if(n.z>.5){vec2 q=p.xy;float l=0.;vec2 cel=floor(q/16.);float dr=h1(cel);vec2 u=dr>.5?q:q.yx;if(dr>.8)u.x+=u.y;l=smoothstep(.62,.7,fract(u.x*.3))*step(.3,h1(vec2(floor(u.x*.3),dr)));m.a=mix(m.a,vec3(.02,.09,.055),l);vec2 vq=p.xy/3.4;vec2 vi=floor(vq);vec2 vf=fract(vq)-.5;float rr=length(vf);if(false){if(rr<.13)m.a=vec3(.004);else if(rr<.22){m.a=vec3(.85,.6,.28);m.metal=1.;}}float t=decal((p.xy-vec2(12))/176.,vec4(0,1024,1024,1024));m.a=mix(m.a,vec3(.62),t*.85);}
   else {m.a=vec3(.1,.085,.04);m.rough=.6;}}
 else if(i==5){m.a=vec3(1.,.74,.36);m.metal=1.;m.rough=.2+.12*f;}
 else if(i==6){m.a=vec3(.55,.54,.53);m.metal=1.;m.rough=.26+.14*g;b=vec3(1,0,0)*(noise(vec2(p.x*9.,p.y*.25))-.5)*.05;}
 else if(i==7){m.a=vec3(.5,.06,.005);m.e=vec3(1.,.13,.004)*1.15;}
 else if(i==8){m.a=vec3(.87,.86,.83);m.rough=.28+.08*g;}
 else if(i==9||i==10){m.a=(i==9?OR:YE)*(.93+.14*g);m.rough=.33+.1*g;b=(vec3(noise(p.yz*7.+p.x*5.),noise(p.xz*7.+p.y*5.),noise(p.xy*7.+p.z*5.))-.5)*.035;m.a=mix(m.a,m.a*1.35+.03,smoothstep(.2,.38,edge)*.4);}
 else if(i==11){m.a=vec3(.006);m.rough=.05+.05*smoothstep(.5,.8,g);}
 else if(i==12){m.a=vec3(.6);m.e=vec3(.95,.97,1.)*1.9;}
 else if(i==13||i==27||i==34){m.a=i==27?vec3(.95,.36,.07):vec3(.7,.685,.65);m.a*=.95+.07*f;m.rough=.95;
#if SCENE==2
  if(n.z>.7){vec2 id;vec3 q=pg(p,id);float v=floor(h1(id+1.)*3.999);vec2 uv=(q.xy+PH)/(PH*2.);float t=decal(uv,vec4(1024.+256.*v,0,256,280));m.a*=1.-.93*t;}
#elif SCENE==4
  if(i==34&&n.z>.7){vec2 uv=(p.xy-vec2(118,122))/vec2(60,64);m.a*=1.-.93*decal(uv,vec4(1024,512,434,512));float t=decal(uv,vec4(1480,512,434,512));m.a=mix(m.a,vec3(.8,.12,.015),t*.95);}
#elif SCENE==7
  if(i==34&&n.z>.7){vec2 uv=(tn(p.xy-PC,.03)+PS)/(PS*2.);m.a*=1.-.93*decal(uv,vec4(1024,512,434,512));}
#endif
 }
 else if(i==15||i==16||i==17){m.a=i==15?vec3(.15,.165,.18):i==16?vec3(.82,.42,.05):vec3(.8,.15,.018);
  float fade=fbm(vec2(p.x+p.y,p.z*.6)*.12);m.a=mix(m.a,vec3(dot(m.a,vec3(.33)))*1.3,.04+.12*smoothstep(.4,.7,fade));m.a*=.78+.4*g;
#if SCENE==3
  {vec3 c=i==15?vec3(44,160,14.9):i==16?vec3(95,103,14.9):vec3(154.3,54,p.z>29.8?44.6:14.9);if(p.y>c.y+10.){vec2 uv=vec2((p.x-c.x+33.)/66.,(c.z+10.-p.z)/20.);float t=decal(uv,vec4(0,float(i-15)*210.,1024,208));m.a=mix(m.a,i==16?vec3(.03):vec3(.86,.84,.8),t*(.82+.18*smoothstep(.3,.45,f)));}}
#endif
  m.rough=.38+.25*g;float strk=smoothstep(.55,.8,noise(vec2((p.x+p.y)*1.1,p.z*.07)))*smoothstep(.35,.65,g);m.a*=1.-.22*strk;
  float ru=smoothstep(.2,.42,edge)*smoothstep(.5,.68,f)*.8+smoothstep(.71,.78,fbm(s*.55+20.));ru=clamp(ru,0.,1.)*.3;m.a=mix(m.a,mix(vec3(.16,.055,.022),vec3(.07,.03,.018),f),ru*.9);m.rough=mix(m.rough,.85,ru);b=vec3(0,0,1)*0.+(vec3(f,g,noise(s*3.))-.5)*.05*(1.+2.*ru);}
 else if(i==19){m.a=vec3(.66,.655,.65);m.metal=1.;m.rough=.13+.14*g;}
 else if(i==20){m.a=vec3(.03);m.rough=.4;}
 else if(i==21){m.a=vec3(.3,.2,.12);m.rough=.45;}
 else if(i==22){m.a=vec3(.72,.71,.69);m.metal=1.;m.rough=.28;}
 else if(i==23){m.a=vec3(.085,.085,.09)*(.8+.4*f);m.rough=.55;b=(vec3(noise(s*6.),noise(s*6.+4.),noise(s*6.+9.))-.5)*.12;}
 else if(i==24){m.a=vec3(.2,.2,.21);m.metal=.85;m.rough=.36+.12*g;b=(vec3(noise(s*9.),noise(s*9.+4.),noise(s*9.+9.))-.5)*.06;float w=smoothstep(.2,.4,edge);m.a=mix(m.a,vec3(.5),w*.5);}
 else if(i==26){m.a=vec3(.05);m.metal=.2;m.rough=.45;if(n.y>.7){vec2 q=p.xz/2.3;q.x+=.5*mod(floor(q.y),2.);vec2 h=fract(q)-.5;float zz=mod(p.z-2.6,11.2);if(length(h)<.32&&zz>4.4&&zz<9.6&&mod(p.x-20.,30.)<18.)m.a=vec3(.001);}}
 else if(i==28){m.a=vec3(.16);m.metal=.7;m.rough=.42;}
 else if(i==29){m.a=vec3(.1,.5,.2);m.e=vec3(.08,1.,.3)*1.1;}
 else if(i==30){m.a=vec3(.014,.02,.018);m.rough=.22;}
 else if(i==31){m.a=vec3(.045,.045,.055);m.metal=.5;m.rough=.09+.05*g;}
 else if(i==32){m.a=vec3(.022);m.rough=.62;b=(vec3(noise(s*5.),noise(s*5.+4.),noise(s*5.+9.))-.5)*.1;}
 else if(i==33){m.a=vec3(.56,.55,.53)*(.95+.1*g);m.rough=.36+.1*g;b=(vec3(noise(p.yz*7.+p.x*5.),noise(p.xz*7.+p.y*5.),noise(p.xy*7.+p.z*5.))-.5)*.035;}

 n=normalize(n+b);return m;}
float lobe(vec3 d,vec3 c,float a,float b){return smoothstep(a,b,dot(d,normalize(c)));}
const vec3 KD=vec3(-.12,.8,.95);const float KC=.85;mat3 basis(vec3 n);
float soft(vec3 d,vec3 c,vec2 h,float e){mat3 B=basis(normalize(c));vec3 q=transpose(B)*d;if(q.z<=.05)return 0.;vec2 u=abs(q.xy/q.z)-h;return smoothstep(e,-e,u.x)*smoothstep(e,-e,u.y);}
vec3 key(vec3 d){return vec3(1.,.95,.88)*10.5*soft(d,KD,vec2(.4,.36),.05);}
vec3 env(vec3 d,bool k){vec3 c=mix(vec3(.07,.066,.066),vec3(.42,.43,.46),smoothstep(-.1,1.,d.z));
 if(k)c+=key(d);
 c+=vec3(.84,.92,1.)*4.2*soft(d,vec3(1.,-.3,.42),vec2(.13,.5),.05);
 c+=vec3(1.,.97,.92)*.22*soft(d,vec3(-1.,-.75,.62),vec2(.75,.24),.16);
 c+=vec3(1.,.9,.8)*.35*smoothstep(.3,.95,dot(d,normalize(vec3(.8,.9,.25))));
 return c;}
#if SCENE>=4
bool above(vec3 o,vec3 d){return false;}
#else
bool above(vec3 o,vec3 d){if(d.z<=0.)return false;vec3 q=o+d*(94.-o.z)/d.z;return q.x>0.&&q.x<200.&&q.y>0.&&q.y<200.;}
#endif
vec3 nrm(vec3 p){vec2 e=vec2(.012,-.012);return normalize(e.xyy*map(p+e.xyy).x+e.yyx*map(p+e.yyx).x+e.yxy*map(p+e.yxy).x+e.xxx*map(p+e.xxx).x);}
mat3 basis(vec3 n){vec3 u=normalize(abs(n.z)<.9?cross(n,vec3(0,0,1)):cross(n,vec3(1,0,0)));return mat3(u,cross(n,u),n);}
bool hitBox(vec3 o,vec3 d,out float a,out float b){vec3 i=1./d,t0=(vec3(-1,-1,-9.5)-o)*i,t1=(vec3(206,201,70)-o)*i,lo=min(t0,t1),hi=max(t0,t1);a=max(max(lo.x,lo.y),max(lo.z,0.));b=min(hi.x,min(hi.y,hi.z));return b>a;}
void main(){
 st=uint(gl_FragCoord.x)*1973u+uint(gl_FragCoord.y)*9277u+uint(uFrame)*26699u;h();st^=h();
 vec2 px=(gl_FragCoord.xy+vec2(rnd()+rnd(),rnd()+rnd())-.5)/uSize; vec2 s=vec2(px.x*360.-180.,(1.-px.y)*180.-44.);
 float sc=.85*sqrt(2.),se=.305/.85,ce=sqrt(1.-se*se);
 vec3 R=vec3(1,-1,0)/sqrt(2.),C=vec3(ce/sqrt(2.),ce/sqrt(2.),se),Up=vec3(-se/sqrt(2.),-se/sqrt(2.),ce);
 vec3 o=R*s.x/sc-Up*s.y/sc+C*400.,d=-C; vec3 T=vec3(1),L=vec3(0);bool wk=true;float alpha=1.,sg=1.;
 for(int b=0;b<7;b++){
  float ta,tb;bool ok=hitBox(o,d,ta,tb);float t=ta;vec2 m=vec2(0);bool hit=false;
  if(ok)for(int i=0;i<170;i++){m=map(o+d*t);m.x*=sg;if(m.x<.006){hit=true;break;}t+=m.x*.95;if(t>tb)break;}
  if(!hit){if(b==0){alpha=0.;break;}{vec3 e=above(o,d)?vec3(.012):env(d,wk);L+=b>1?min(T*e,vec3(2.)):b==1?min(T*e,vec3(5.)):T*e;}break;}
  vec3 p=o+d*t,n=nrm(p)*sg;
  if(int(m.y+.5)==14){float eta=sg>0.?1./1.35:1.35;float c=clamp(-dot(d,n),0.,1.);float f0=.02,F=f0+(1.-f0)*pow(1.-c,5.);vec3 q=refract(d,n,eta);
   if(dot(q,q)<.1||rnd()<F){d=reflect(d,n);o=p+n*.04;}else{d=q;o=p-n*.04;sg=-sg;T*=vec3(.985,.995,.99);}continue;}
  float eg=map(p-n*.45*sg).x+.45;Mat k=mat(m.y,p,n,eg);L+=T*k.e;vec3 v=-d;float nv=max(dot(n,v),1e-3);
  vec3 F0=mix(vec3(.045),k.a,k.metal);float a=k.rough*k.rough;mat3 B=basis(n);
  float u1=rnd(),u2=rnd(),ct=sqrt((1.-u1)/(1.+(a*a-1.)*u1)),sn=sqrt(max(0.,1.-ct*ct));vec3 hv=B*vec3(sn*cos(2.*PI*u2),sn*sin(2.*PI*u2),ct);
  float vh=max(dot(v,hv),0.);vec3 F=F0+(1.-F0)*pow(1.-vh,5.);float pr=clamp(max(F.x,max(F.y,F.z)),.12,1.);if(k.metal>.99)pr=1.;
  if(rnd()<pr){d=reflect(-v,hv);float nl=dot(n,d);if(nl<=0.)break;float aa=a*a;float gv=2.*nv/(nv+sqrt(aa+(1.-aa)*nv*nv)),gl=2.*nl/(nl+sqrt(aa+(1.-aa)*nl*nl));wk=true;T*=F/pr*min(gv*gl*vh/(nv*max(ct,1e-3)),4.);}
  else{float r=sqrt(rnd()),f=2.*PI*rnd();d=B*vec3(r*cos(f),r*sin(f),sqrt(1.-r*r));T*=k.a*(1.-F)*(1.-k.metal)/(1.-pr);wk=false;
   float cz=mix(KC,1.,rnd()),ph=2.*PI*rnd(),sz=sqrt(1.-cz*cz);vec3 l=basis(normalize(KD))*vec3(sz*cos(ph),sz*sin(ph),cz);float nl=dot(n,l);
   if(nl>0.){vec3 q=p+n*.04;float x0,x1,tt=.02;bool sh=false;float sf=above(q,l)?.42:1.;if(hitBox(q,l,x0,x1))for(int i=0;i<90;i++){vec2 w=map(q+l*tt);if(w.x<.006){sh=int(w.y+.5)!=14;break;}tt+=w.x*.95;if(tt>x1)break;}if(!sh)L+=sf*T*key(l)*nl*2.*(1.-KC);}}
  o=p+n*.03;if(b>2){float q=min(max(T.x,max(T.y,T.z)),.95);if(rnd()>q)break;T/=q;}
 }
 L=min(L,vec3(9.));if(any(isnan(L)))L=vec3(0);outColor=vec4(L*alpha,alpha);}
