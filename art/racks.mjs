/** Renders the homepage's background: node art/racks.mjs <dark-gloss|light> <width> <height> <samples> <out.png>. Also takes dark and light-gloss. */
import puppeteer from 'puppeteer-core';import fs from 'fs';
const [,,tone,W,H,N,out]=process.argv,t0=Date.now();
const b=await puppeteer.launch({executablePath:process.env.CHROME??'C:/Program Files/Google/Chrome/Application/chrome.exe',headless:true,protocolTimeout:600000,args:['--use-angle=d3d11','--force_high_performance_gpu','--ignore-gpu-blocklist']});
const g=await b.newPage();g.on('console',m=>console.log(m.text()));await g.setContent('<canvas></canvas>');
const u=await g.evaluate(async(src,w,h,N)=>{const c=document.createElement('canvas');c.width=w;c.height=h;const gl=c.getContext('webgl2',{powerPreference:'high-performance'});gl.getExtension('EXT_color_buffer_float');gl.getExtension('EXT_float_blend');
 const sh=(t,x)=>{const o=gl.createShader(t);gl.shaderSource(o,x);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(o));return o;};
 const p=gl.createProgram();gl.attachShader(p,sh(gl.VERTEX_SHADER,'#version 300 es\nvoid main(){vec2 p=vec2(gl_VertexID%2*4-1,gl_VertexID/2*4-1);gl_Position=vec4(p,0,1);}'));gl.attachShader(p,sh(gl.FRAGMENT_SHADER,src));gl.linkProgram(p);if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));gl.useProgram(p);
 const tx=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,tx);gl.texStorage2D(gl.TEXTURE_2D,1,gl.RGBA32F,w,h);gl.bindFramebuffer(gl.FRAMEBUFFER,gl.createFramebuffer());gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,tx,0);
 gl.viewport(0,0,w,h);gl.enable(gl.BLEND);gl.blendFunc(gl.ONE,gl.ONE);gl.uniform2f(gl.getUniformLocation(p,'uSize'),w,h);const f=gl.getUniformLocation(p,'uFrame');gl.enable(gl.SCISSOR_TEST);const one=new Float32Array(4),T=320;
 for(let k=0;k<N;k++){gl.uniform1i(f,k);for(let y=0;y<h;y+=T)for(let x=0;x<w;x+=T){gl.scissor(x,y,T,T);gl.drawArrays(gl.TRIANGLES,0,3);gl.flush();}gl.readPixels(0,0,1,1,gl.RGBA,gl.FLOAT,one);await new Promise(r=>setTimeout(r));}
 const a=new Float32Array(w*h*4);gl.readPixels(0,0,w,h,gl.RGBA,gl.FLOAT,a);if(gl.getError())throw Error('gl error');const im=new ImageData(w,h);
 const tm=v=>{v*=1.15;v=v*(2.51*v+.03)/(v*(2.43*v+.59)+.14);return Math.pow(Math.min(Math.max(v,0),1),1/2.2);};
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){const q=(y*w+x)*4,o=((h-1-y)*w+x)*4;for(let j=0;j<3;j++)im.data[o+j]=255*tm(a[q+j]/a[q+3])+.5;im.data[o+3]=255;}
 const d=document.createElement('canvas');d.width=w;d.height=h;d.getContext('2d').putImageData(im,0,0);return d.toDataURL('image/png').split(',')[1];
},'#version 300 es\n'+(tone.startsWith('light')?'#define LIGHT\n':'')+(tone.endsWith('gloss')?'#define GLOSS\n':'')+fs.readFileSync('art/racks.glsl','utf8'),+W,+H,+N);
fs.mkdirSync('art/out',{recursive:true});fs.writeFileSync(out,Buffer.from(u,'base64'));console.log(tone,((Date.now()-t0)/1000).toFixed(1)+'s');await b.close();
