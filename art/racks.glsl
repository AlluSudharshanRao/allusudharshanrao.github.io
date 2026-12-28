// A row of server racks in perspective. The racks' fronts face +x, the row runs along y, z is up. Units are about 1 cm.
precision highp float; precision highp int;
uniform vec2 uSize; uniform int uFrame; out vec4 outColor;
#ifdef LIGHT
#define LT 1.
#else
#define LT 0.
#endif
uint st; uint h(){st=st*747796405u+2891336453u;uint w=((st>>((st>>28u)+4u))^st)*277803737u;return (w>>22u)^w;} float rnd(){return float(h())/4294967296.;}
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float bx(vec3 p,vec3 b,float r){vec3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
void U(inout vec2 a,float d,float m){if(d<a.x)a=vec2(d,m);}
const float RW=64.,RH=214.,UH=9.6;   // rack pitch, rack height, height of one server
float hex(vec2 p,float s){p/=s;vec2 r=vec2(1.,1.732),a=mod(p,r)-r*.5,b=mod(p-r*.5,r)-r*.5;vec2 g=dot(a,a)<dot(b,b)?a:b;g=abs(g);return (max(dot(g,vec2(.5,.866)),g.x)-.36)*s;}
vec2 map(vec3 p){
 vec2 r=vec2(p.z,1.);                                                              // floor
 float o=max(p.x-3.,p.z-RH-4.);if(o>3.){U(r,o,2.);return r;}
 float k=floor(p.y/RW),y=p.y-k*RW-RW*.5;vec3 q=vec3(p.x,y,p.z);
 U(r,bx(q-vec3(-50.,0,RH*.5+2.),vec3(46.,RW*.5-.4,RH*.5-2.),.5),2.);               // body behind the servers
 vec3 s=vec3(q.x,abs(q.y),q.z);
 U(r,bx(s-vec3(-1.5,RW*.5-2.6,RH*.5+2.),vec3(3.5,2.1,RH*.5-1.),.6),3.);            // posts
 U(r,bx(q-vec3(-1.5,0,RH-1.),vec3(3.5,RW*.5-.5,4.5),.6),3.);U(r,bx(q-vec3(-1.5,0,5.),vec3(3.5,RW*.5-.5,4.),.6),3.);
 float n=clamp(floor((p.z-11.)/UH),0.,19.),z=p.z-11.-(n+.5)*UH,t=h1(vec2(k+3.,n+1.)),hw=RW*.5-5.6;
 vec3 u=vec3(q.x,y,z);float fr=t<.14?-3.:-1.6;
 float b=bx(u-vec3(fr-3.,0,0),vec3(3.,hw,UH*.5-.28),.35);
 if(b<2.){
  if(t<.5){float c=(y+hw-3.2)/5.55,ci=clamp(round(c-.5),0.,7.);vec3 e=vec3(u.x-fr,(c-ci-.5)*5.55,u.z);   // drive bays
   b=max(b,-bx(vec3(u.x-fr,y+hw-3.2-22.2,u.z),vec3(1.2,22.6,UH*.5-1.),.3));
   U(r,bx(e-vec3(-.5,0,0),vec3(.8,2.5,UH*.5-1.25),.25),4.);U(r,bx(e-vec3(.45,0,-1.9),vec3(.45,1.9,.65),.25),h1(vec2(k*7.+n,ci))<.13?7.:5.);
   if(h1(vec2(ci+n*9.,k+.5))<.42)U(r,length(e-vec3(.3,-1.5,2.4))-.3,8.);}
  else if(t<.86){float w=hex(vec2(y,u.z),1.55);float a=max(abs(y+3.)-hw+7.,abs(u.z)-UH*.5+1.5);b=max(b,-max(max(w,a),-(u.x-fr+1.6)));
   U(r,bx(u-vec3(fr+.1,hw-2.,1.6),vec3(.3,1.2,.5),.15),9.);U(r,length(u-vec3(fr+.05,hw-2.,-1.4))-.42,8.);}
  else {U(r,bx(vec3(u.x-fr-.5,abs(y)-hw+6.,u.z),vec3(.8,.5,UH*.32),.35),5.);b=max(b,.14-abs(abs(u.z)-UH*.2));U(r,bx(u-vec3(fr+.05,0,0),vec3(.2,4.5,.32),.1),5.);}
 }
 U(r,b,3.5);
 return r;}
vec3 nor(vec3 p){vec2 e=vec2(.012,-.012);return normalize(e.xyy*map(p+e.xyy).x+e.yyx*map(p+e.yyx).x+e.yxy*map(p+e.yxy).x+e.xxx*map(p+e.xxx).x);}
float march(vec3 o,vec3 d,float tm,out float id){float t=.02;for(int i=0;i<230;i++){vec3 p=o+d*t;vec2 m=map(p);float e=.0009*t+.004;if(m.x<e){id=m.y;return t;}t+=m.x*.74;if(t>tm)break;}id=0.;return tm;}
const vec3 OR=vec3(1.,.24,.03);
const float LX=128.,LZ=236.;
vec3 top(){return mix(vec3(.85,.93,1.)*1.5,vec3(1.,.985,.96)*2.4,LT);}
vec3 sky(vec3 o,vec3 d,bool spec){vec3 c=mix(vec3(.0035,.0032,.0036),vec3(.93,.91,.88)*.72,LT);
 if(spec&&d.z>0.){float t=(LZ-o.z)/d.z;float x=o.x+d.x*t;c+=top()*2.6*smoothstep(16.,10.,abs(x-LX))*exp(-t/900.);}return c;}
vec3 cosd(vec3 n){float a=6.2831853*rnd(),z=2.*rnd()-1.;return normalize(n*1.0001+vec3(sqrt(1.-z*z)*vec2(cos(a),sin(a)),z));}
vec3 direct(vec3 p,vec3 n){float a=1.25,th=(rnd()*2.-1.)*a;float id;vec3 c=vec3(0);
 {vec2 l=vec2(LX+(rnd()-.5)*24.,LZ)-p.xz;float hh=length(l);vec3 d=vec3(l.x,hh*tan(th),l.y);float L=length(d);d/=L;float g=dot(n,d);if(g>0.&&march(p+n*.03,d,L-1.,id)>=L-1.)c+=top()*mix(120.,30.,LT)*g*d.z*2.*a/hh;}
 {th=(rnd()*2.-1.)*a;vec2 l=vec2(5.5,1.6)-p.xz;float hh=max(length(l),1.5);vec3 d=vec3(l.x,hh*tan(th),l.y);float L=length(d);d/=L;float g=dot(n,d);if(g>0.&&march(p+n*.03,d,L-.8,id)>=L-.8)c+=OR*mix(1.7,.8,LT)*g*2.*a/hh;}
 return c;}
void main(){st=uint(gl_FragCoord.x)*1973u+uint(gl_FragCoord.y)*9277u+uint(uFrame)*26699u|1u;for(int i=0;i<4;i++)h();
 vec2 px=(gl_FragCoord.xy+vec2(rnd(),rnd())-.5)/uSize;vec2 s=(px*2.-1.)*vec2(1.,uSize.y/uSize.x);
 vec3 o=vec3(118.,-64.,112.),f=normalize(vec3(-.12,1.,-.05)),rt=normalize(cross(f,vec3(0,0,1))),up=cross(rt,f);
 vec3 d=normalize(f+rt*s.x*.74+up*s.y*.74);
 vec3 T=vec3(1),C=vec3(0);bool spec=true,fl=false;float fog=1.;
 for(int b=0;b<5;b++){float id;float t=march(o,d,1500.,id);
  if(id<.5){C+=T*sky(o,d,spec&&b>0&&!fl);break;}
#ifdef GLOSS
  // Glass doors: some of the light bounces off, the rest goes through to the servers.
  if(d.x<0.&&o.x>4.2){float g=(4.-o.x)/d.x;vec3 q=o+d*g;float y=abs(fract(q.y/RW)-.5)*RW;if(g<t&&q.z>9.&&q.z<RH-5.&&y<RW*.5-3.4){float c=1.+d.x,F=.05+.95*c*c*c*c*c;
    vec3 m=vec3(-d.x,d.yz);float w=m.z>0.?q.x+m.x*(LZ-q.z)/m.z:-1e3;
    F*=mix(1.,.55,LT);C+=T*F*(sky(q,m,false)+top()*mix(1.75,1.7,LT)*(.8*smoothstep(17.,8.,abs(w-LX))+.07*smoothstep(60.,10.,abs(w-LX)))*exp(-g/700.));T*=1.-F;}}
#endif
  vec3 p=o+d*t;if(b==0)fog=exp(-pow(t/mix(520.,640.,LT),1.9));
  vec3 n=nor(p);if(dot(n,d)>0.)n=-n;int i=int(id*2.+.5);
  fl=i==2;vec3 a=vec3(.03);float ro=.3,f0=.04,met=0.;
  if(i==2){vec2 g=abs(fract(p.xy/60.+vec2(.13,.4))-.5)*60.;float l=smoothstep(29.55,29.75,max(g.x,g.y));a=mix(vec3(.018),vec3(.5,.49,.475),LT)*(1.-.75*l);ro=mix(.1,.16,LT)+.06*h1(floor(p.xy/60.+vec2(.13,.4)))+.4*l;
   if(p.x<7.2&&p.x>4.&&spec){C+=T*OR*mix(.8,.85,LT);break;}}
  else if(i==4){a=mix(vec3(.016),vec3(.5,.49,.475),LT);ro=.4;}
  else if(i==6){a=mix(vec3(.05,.052,.056),vec3(.6,.59,.575),LT);ro=.3;met=mix(.6,0.,LT);}
  else if(i==7){a=mix(vec3(.075,.077,.082),vec3(.56,.55,.535),LT);ro=.33;met=mix(.7,0.,LT);}
  else if(i==8){a=mix(vec3(.028),vec3(.3,.29,.28),LT);ro=.36;}
  else if(i==10){a=mix(vec3(.24,.245,.25),vec3(.6,.59,.58),LT);ro=.24;met=.85;}
  else if(i==14){a=mix(vec3(.75,.17,.025),vec3(.85,.25,.05),LT);ro=.35;}
  else if(i==16){if(spec)C+=T*mix(OR*1.05,OR*.8,LT);break;}
  else if(i==18){if(spec)C+=T*mix(vec3(1.,.25,.035)*.6,vec3(1.,.3,.05)*.7,LT);break;}
#ifdef GLOSS
  if(i==2){ro=.05;f0=mix(.2,.12,LT);}else if(i>=4&&i<=10){ro*=.45;f0=.07;}
#endif
  vec3 F0=mix(vec3(f0),a,met);float c=1.-max(dot(n,-d),0.);vec3 F=F0+(1.-F0)*c*c*c*c*c*(1.-ro*.7);float ps=clamp(max(F.x,max(F.y,F.z))*1.4+.08,.1,.92);
  vec3 q=p+n*.02;
  if(met<.99){vec3 dl=direct(p,n);C+=T*(1.-F)*a*mix(1.-met,1.,.6)*dl*.32;}
  if(rnd()<ps){T*=F/ps;vec3 r=reflect(d,n);float z=2.*rnd()-1.,w=6.2831853*rnd();vec3 u=vec3(sqrt(1.-z*z)*vec2(cos(w),sin(w)),z)*pow(rnd(),.333);d=normalize(r+u*ro*ro*1.6);if(dot(d,n)<=0.)break;spec=true;}
  else{T*=(1.-F)*a*(1.-met)/(1.-ps);d=cosd(n);spec=false;if(max(T.x,max(T.y,T.z))<.01)break;}
  o=q;}
 C=min(C,vec3(6.));C=mix(mix(vec3(.0035,.0032,.0036),vec3(.93,.91,.88)*.72,LT),C,fog);outColor=vec4(C,1.);}
