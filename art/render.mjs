/** Renders the homepage's five plates: node art/render.mjs <plates> <width> <samples> <folder>. 0 is the GPU, 4 the agents. Scenes 5 to 7 are only used beside headlines, see art/pieces.mjs. More samples, less grain. */
import puppeteer from 'puppeteer-core';import fs from 'fs';
const [,,which = '01234', W = '1280', N = '400', out = 'art/out']=process.argv,w=+W,h=w/2,src=fs.readFileSync('art/scene.glsl','utf8'),data=fs.readFileSync('art/data.glsl','utf8');
fs.mkdirSync(out,{recursive:true});
const b=await puppeteer.launch({executablePath:process.env.CHROME??'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,args:['--use-angle='+(process.env.ANGLE||'d3d11'),'--force_high_performance_gpu','--ignore-gpu-blocklist'],protocolTimeout:1500000});
const g=await b.newPage();g.on('console',m=>console.log(m.text()));await g.setContent('<canvas></canvas>');
for(const s of which){const t=Date.now();const u=await g.evaluate(async(fs_,w,h,N)=>{
 const c=document.createElement('canvas');c.width=w;c.height=h;const gl=c.getContext('webgl2',{powerPreference:'high-performance'});gl.getExtension('EXT_color_buffer_float');gl.getExtension('EXT_float_blend');
 const i=gl.getExtension('WEBGL_debug_renderer_info');if(!window.said){window.said=1;console.log(gl.getParameter(i.UNMASKED_RENDERER_WEBGL));}
 const sh=(t,x)=>{const o=gl.createShader(t);gl.shaderSource(o,x);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(o));return o;};
 const p=gl.createProgram();gl.attachShader(p,sh(gl.VERTEX_SHADER,'#version 300 es\nvoid main(){vec2 p=vec2(gl_VertexID%2*4-1,gl_VertexID/2*4-1);gl_Position=vec4(p,0,1);}'));gl.attachShader(p,sh(gl.FRAGMENT_SHADER,fs_));gl.linkProgram(p);if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
 gl.useProgram(p);
 {const A=document.createElement('canvas');A.width=A.height=2048;const x=A.getContext('2d');x.fillStyle='#000';x.fillRect(0,0,2048,2048);x.fillStyle=x.strokeStyle='#fff';x.textBaseline='middle';
 ['STAGING','CANARY','PRODUCTION'].forEach((t,i)=>{x.font='700 200px Bahnschrift, "Arial Narrow", Arial';x.textAlign='center';x.fillText(t,512,i*210+112,1000);});
 let sd=5;const R=()=>(sd=(sd*16807)%2147483647)/2147483647;const words=(X,Y,W,h,full)=>{let a=X;const end=X+W*full;while(a<end-8){const w=Math.min(18+R()*40,end-a);x.fillRect(a,Y,w,h);a+=w+7;}};
 for(let v=0;v<4;v++){const X=1024+v*256+30;x.fillRect(X,28,[120,96,140,108][v],20);let y=68;[[4,3],[3,4],[7],[2,5]][v].forEach(n=>{for(let l=0;l<n&&y<255;l++,y+=22)words(X,y,196,9.5,l==n-1?.6:1);y+=11;});}
 x.fillRect(1064,548,210,40);for(let i=0;i<4;i++)words(1064,626+i*46,356,19,i==3?.5:1);
 x.lineCap=x.lineJoin='round';x.lineWidth=36;x.beginPath();x.moveTo(1480+33*7.23,512+46*8);x.lineTo(1480+44*7.23,512+50.5*8);x.lineTo(1480+36*7.23,512+31*8);x.stroke();
 x.lineWidth=5;x.strokeRect(128,1024+84,762,820);
const t=gl.createTexture();gl.activeTexture(gl.TEXTURE1);gl.bindTexture(gl.TEXTURE_2D,t);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,A);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);gl.uniform1i(gl.getUniformLocation(p,'uTex'),1);gl.activeTexture(gl.TEXTURE0);}
 const tx=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,tx);gl.texStorage2D(gl.TEXTURE_2D,1,gl.RGBA32F,w,h);gl.bindFramebuffer(gl.FRAMEBUFFER,gl.createFramebuffer());gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,tx,0);
 gl.viewport(0,0,w,h);gl.enable(gl.BLEND);gl.blendFunc(gl.ONE,gl.ONE);gl.uniform2f(gl.getUniformLocation(p,'uSize'),w,h);const f=gl.getUniformLocation(p,'uFrame');gl.enable(gl.SCISSOR_TEST);
 const one=new Float32Array(4),T=270;for(let k=0;k<N;k++){gl.uniform1i(f,k);for(let y=0;y<h;y+=T)for(let x=0;x<w;x+=T){gl.scissor(x,y,T,T);gl.drawArrays(gl.TRIANGLES,0,3);gl.flush();}if(k%4==3){gl.readPixels(0,0,1,1,gl.RGBA,gl.FLOAT,one);await new Promise(r=>setTimeout(r));}}
 const a=new Float32Array(w*h*4);gl.readPixels(0,0,w,h,gl.RGBA,gl.FLOAT,a);if(gl.getError())throw Error('gl error');const im=new ImageData(w,h);
 const tm=v=>{v*=1.22;v=v*(2.51*v+.03)/(v*(2.43*v+.59)+.14);return Math.pow(Math.min(Math.max(v,0),1),1/2.2);};
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const q=(y*w+x)*4,o=((h-1-y)*w+x)*4,n=a[q+3]||1;for(let j=0;j<3;j++)im.data[o+j]=255*tm(a[q+j]/n)+.5;im.data[o+3]=255*a[q+3]/N+.5;}
 const d=document.createElement('canvas');d.width=w;d.height=h;d.getContext('2d').putImageData(im,0,0);gl.getExtension('WEBGL_lose_context').loseContext();return d.toDataURL('image/png').split(',')[1];
 },'#version 300 es\n#define SCENE '+s+'\n'+src.replace('//DATA',data),w,h,+N);fs.writeFileSync(`${out}/plate-${s}.png`,Buffer.from(u,'base64'));console.log('scene',s,((Date.now()-t)/1000).toFixed(1)+'s');}
await b.close();
