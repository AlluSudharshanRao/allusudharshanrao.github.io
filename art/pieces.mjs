/** Renders the objects beside the headlines, one picture per moving piece: node art/pieces.mjs <objects> <width> <samples> <folder> [only names that match]
    It takes art/scene.glsl, brightens the light and teaches it to draw one piece at a time. art/pieces.py turns the result into the files the site uses. */
import fs from 'fs';import {pathToFileURL} from 'url';
const A='art/',[,,names,W,N,out,pick]=process.argv,tmp=out+'/_'+names,rd=f=>fs.readFileSync(A+f,'utf8').replace(/\r/g,'');
let src=rd('scene.glsl');const r=(a,b,all)=>{const n=src.split(a).length-1;if(!n||(!all&&n!=1))throw Error(n+' × '+a);src=src.split(a).join(b);};
// only: which piece the camera sees. -1 is everything, 0 the plate. uLit turns the lights on.
r('uniform vec2 uSize;','uniform vec2 uSize; uniform int uOnly; uniform int uUpto; uniform float uLit; uniform int uBare; int only=-1,upto=99;bool V(int k){return only<0?upto>=k:only==k;}');
r('vec2 r=vec2(mm(p,vec3(0,0,-8),vec3(200,200,0),1.2),1);','vec2 r=vec2(only<=0?mm(p,vec3(0,0,-8),vec3(200,200,0),1.2):1e3,1);',true);
r('float i=clamp(round((p.y-25.)/47.5),0.,3.);bot(r,p,vec2(29,25.+i*47.5),1.12,9.);\n bot(r,p,vec2(136,64),1.52,10.);\n','float i=clamp(round((p.y-25.)/47.5),0.,3.);if(only>0)i=float(only-1);else i=min(i,float(min(upto,4)-1));if(only<0||only>0&&only<5)bot(r,p,vec2(29,25.+i*47.5),1.12,9.);\n if(only<0&&upto>4||only==5)bot(r,p,vec2(136,64),1.52,10.);\n if(only>=0&&only!=6||only<0&&upto<6)return r;\n');
r('float k=clamp(round((p.x-42.)/58.),0.,2.);vec3 q','if(only==0)return r;float k=clamp(round((p.x-42.)/58.),0.,2.);if(only>0)k=float(only-1);else k=min(k,float(min(upto,3)-1));vec3 q');
['44,160,14.9),15','95,103,14.9),16','155,21,14.9),17','154.4,54,14.9),17','155.6,21.2,44.6),17','154.1,53.7,44.6),17'].forEach((c,i)=>r(`con(r,p,vec3(${c}.);`,`if(only<0&&upto>${i}||only==${i+1})con(r,p,vec3(${c}.);`));
r('for(int b=0;b<7;b++){','for(int b=0;b<8;b++){upto=uUpto;only=uBare==1?0:b==0?uOnly:-1;');
r('L+=T*k.e;vec3 v=-d;','only=uBare==1?0:-1;L+=T*k.e;vec3 v=-d;');
r('m.a=vec3(.6);m.e=vec3(.95,.97,1.)*1.9;','m.a=vec3(.6*uLit+.01);m.e=vec3(.95,.97,1.)*1.9*uLit;');
r('vec3(.8,.12,.015),t*.95)','vec3(.8,.12,.015),t*.95*uLit)');
r('m.a=vec3(.5,.06,.005);m.e=vec3(1.,.13,.004)*1.15;','m.a=vec3(.5,.06,.005)*(.12+.88*uLit);m.e=vec3(1.,.13,.004)*1.3*uLit;');
r('m.a=vec3(.1,.5,.2);m.e=vec3(.08,1.,.3)*1.1;','m.a=vec3(.1,.5,.2)*(.08+.92*uLit);m.e=vec3(.08,1.,.3)*1.3*uLit;');
// clearer: smooth metal, brighter edges, nothing hanging above
r('#if SCENE>=4\nbool above','#if 1\nbool above');
r('m.a=vec3(.2,.2,.21);m.metal=.85;m.rough=.36+.12*g;','m.a=vec3(.27,.275,.29);m.metal=.85;m.rough=.3+.05*g;');
r('noise(s*9.+9.))-.5)*.06;float w','noise(s*9.+9.))-.5)*.0;float w');r('m.a=mix(m.a,vec3(.5),w*.5);}','m.a=mix(m.a,vec3(.8),w*.8);}');
r('vec3(.84,.92,1.)*4.2','vec3(.84,.92,1.)*6.');r('vec3(1.,.9,.8)*.35','vec3(1.,.9,.8)*.8');
r('m.a=vec3(.011);m.rough=.24;','m.a=vec3(.012);m.rough=.2;');
r('s=max(s,.2-abs(q.y-6.));','s=max(s,.2-abs(q.y-6.));float vz=clamp(round((q.z-35.)/3.2),-8.,8.);s=max(s,-bx(q-vec3(25,-7.5,35.+vz*3.2),vec3(1.,8.5,.85),.3));s=max(s,-bx(q-vec3(25,15.,35.),vec3(.7,1.,6.),.3));');
r('m.a=i==27?vec3(.95,.36,.07)','m.a=i==27?vec3(.88,.2,.025)');
// the other five: V(k) says whether piece k is there
const at=(n,pairs)=>{const a=src.indexOf(`SCENE==${n}\n`),b=src.indexOf('\n#el',a);let t=src.slice(a,b);for(const [x,y] of pairs){const c=t.split(x).length-1;if(!c)throw Error(n+' has no '+x);t=t.split(x).join(y);}src=src.slice(0,a)+t+src.slice(b);};
at(0,[['U(r,pcb,4.);','if(V(1)){U(r,pcb,4.);'],['3.,1.2),19.);','3.,1.2),19.);}'],['if(p.z<48.){vec3 q;','if(p.z>=48.)U(r,p.z-44.,6.);else{vec3 q;if(V(1)){'],[',.15),31.);',',.15),31.);}'],[' U(r,mm(p,vec3(54,36',' if(V(3))U(r,mm(p,vec3(54,36'],['0.,29.);{','0.,29.);if(V(4)){'],[' for(float a',' if(V(4))for(float a'],
 ['U(r,screw(q-vec3(0,0,11.4),2.),19.);U(r,cylz(q-vec3(0,0,10.6),2.6,.35),22.);','if(V(3)){U(r,screw(q-vec3(0,0,11.4),2.),19.);U(r,cylz(q-vec3(0,0,10.6),2.6,.35),22.);}'],['U(r,mm(q,vec3(26.9','if(V(1))U(r,mm(q,vec3(26.9'],['U(r,mm(q,vec3(29.2','if(V(1))U(r,mm(q,vec3(29.2'],
 ['U(r,mm(q,vec3(169,','if(V(5)){U(r,mm(q,vec3(169,'],['7.6),.3),22.);','7.6),.3),22.);}'],['U(r,cylz(e,5.3','if(V(2)){U(r,cylz(e,5.3'],['16.45),.05),3.);','16.45),.05),3.);}']]);
const req=src.match(/for\(int i=0;i<NREQ[^\n]*\n/)[0];
at(1,[[req,'\n'],['else{vec3 q;','else{if(V(4))'+req+' if(V(1)){vec3 q;'],['\n }\n bubble(r,p,vec3(175','\n }}\n if(V(2))bubble(r,p,vec3(175'],['bubble(r,p,vec3(172.5','if(V(3))bubble(r,p,vec3(172.5']]);
at(2,[['vec2(0),vec2(2,2));','vec2(0),vec2(2,2));if(only>0&&only<10)id=vec2((only-1)%3,(only-1)/3);'],[' for(float a=-1.',' if(only<0||only>0&&only<10)for(float a=-1.'],['if(length(q)<75.){','if(V(10)&&length(q)>=75.)U(r,(length(q)-60.)*1.42,19.);if(V(10)&&length(q)<75.){']]);
at(6,[['0.,13.),x=','0.,13.);if(only>2)i=clamp(i,float(only-3)*3.,min(float(only-3)*3.+2.,13.));if(only>2&&abs(p.x-25.-i*11.54)>=5.77)U(r,abs(p.x-25.-i*11.54)-5.4,1.);float x='],['if(h1(vec2(i+3.,w))','if(V(3+int(min(floor(i/3.),4.)))&&h1(vec2(i+3.,w))'],['U(r,bx(c-vec3(0,-5.7,0),vec3(4.1,.3,3.5),.1),5.);U(','if(V(1+int(m)))U(r,bx(c-vec3(0,-5.7,0),vec3(4.1,.3,3.5),.1),5.);if(V(1+int(m)))U('],['U(r,s,24.);','if(V(1+int(m)))U(r,s,24.);'],[' U(r,cylz(vec3(abs(p.x-100.)',' if(V(1))U(r,cylz(vec3(abs(p.x-100.)']]);
at(7,[['const vec2 PC','float top(int c){return c<1?-1.:c==1?3.:c==2?7.:c==3?10.:c==4?11.:12.;}\nconst vec2 PC'],['float k=clamp(floor(p.z/TH),0.,12.);','float lo=only>0?top(only-1)+1.:0.,hi=top(only>0?only:upto);float k=clamp(floor(p.z/TH),lo,hi);'],['clamp(k+a,0.,12.)','clamp(k+a,lo,hi)'],[' for(float a',' if(only<0||only>0&&only<6)for(float a'],['U(r,cap(p,A,B,3.1)','if(V(6)){U(r,cap(p,A,B,3.1)'],['.8),19.);\n','.8),19.);}\n']]);
r('(p.xy-PC,.03)+PS)/(PS*2.);m.a*=1.-.93*','(p.xy-PC,.03)+PS)/(PS*2.);m.a*=1.-.93*uLit*');
const L={agents:[4,[['bare',0,1,1],['full',-1,1,0],['plate',0,1,0],...[1,2,3,4,5].flatMap(i=>[[`bot${i}`,i,1,0],[`blink${i}`,i,0,0]]),['paper',6,0,0],['tick',6,1,0]]],
 racks:[5,[['bare',0,1,1],['dark',0,0,0],['full',-1,1,0],['plate',0,1,0],...[1,2,3].flatMap(i=>[[`off${i}`,i,0,0],[`on${i}`,i,1,0]])]],
 platform:[3,[['bare',0,1,1],['full',-1,1,0],['plate',0,1,0],...[1,2,3,4,5,6].map(i=>[`box${i}`,i,1,0])]]};
// name, piece, lights, bare plate, pieces standing around it. "s" pictures show everything up to that piece.
const p=(k,lit=1,up=k)=>[`p${k}`,k,lit,0,up],s=(k,lit=1)=>[`s${k}`,-1,lit,0,k],full=['full',-1,1,0,99],N9=[1,2,3,4,5,6,7,8,9];
Object.assign(L,{gpu:[0,[full,...[1,2,3,4,5].flatMap(k=>[p(k),s(k)])]],
 'llm-serving':[1,[full,p(1,0),s(1,0),['on',-1,1,0,1],p(2),s(2),p(3),s(3)]],
 search:[2,[full,...N9.map(k=>p(k,1,9)),s(9),p(10)]],
 network:[6,[full,p(1,0),s(1,0),p(2,0),s(2,0),...[3,4,5,6,7].map(k=>p(k,0)),s(7,0)]],
 pages:[7,[full,...[1,2,3,4,5].flatMap(k=>[p(k,0),s(k,0)]),['ink',5,1,0,5],['s5i',-1,1,0,5],p(6)]]});
const plates=(n,lit)=>Array.from({length:n},(_,i)=>[`plate${i+1}`,0,lit,0,i+1]);L.agents[1].push(...plates(6,1));L.racks[1].push(...plates(3,0));L.platform[1].push(...plates(4,1));
const jobs=names.split(',').flatMap(n=>L[n][1].map(l=>[n,L[n][0],...l,...(l.length<5?[l[1]>0?l[1]:99]:[])])).filter(j=>!pick||RegExp(pick).test(j[2]));
fs.mkdirSync(out,{recursive:true});fs.writeFileSync(tmp+'.glsl',src.replace('//DATA',rd('data.glsl')));
let run=rd('render.mjs').replace(/const \[,,which[\s\S]*?;\n/,`const w=${W},h=w/2,N=${N},src=fs.readFileSync('${tmp}.glsl','utf8'),jobs=${JSON.stringify(jobs)};\n`)
 .replace("fs.mkdirSync(out,{recursive:true});","").replace('for(const s of which)','for(const [obj,s,name,only,lit,bare,upto] of jobs)').replace("async(fs_,w,h,N)=>{","async(fs_,w,h,N,only,lit,bare,upto)=>{").replace("gl.uniform2f(gl.getUniformLocation(p,'uSize'),w,h);","gl.uniform2f(gl.getUniformLocation(p,'uSize'),w,h);gl.uniform1i(gl.getUniformLocation(p,'uOnly'),only);gl.uniform1i(gl.getUniformLocation(p,'uUpto'),upto);gl.uniform1f(gl.getUniformLocation(p,'uLit'),lit);gl.uniform1i(gl.getUniformLocation(p,'uBare'),bare);")
 .replace("src.replace('//DATA',data),w,h,+N)","src,w,h,N,only,lit,bare,upto)").replace(/fs\.writeFileSync\(`\$\{out\}\/plate-\$\{s\}\.png`/,"fs.writeFileSync(`"+out+"/${obj}-${name}.png`").replace("console.log('scene',s,","console.log(obj,name,").replace('v*=1.22','v*=1.3');
fs.writeFileSync('art/_run-'+names+'.mjs',run);try{await import(pathToFileURL('art/_run-'+names+'.mjs').href);}finally{fs.unlinkSync('art/_run-'+names+'.mjs');}
