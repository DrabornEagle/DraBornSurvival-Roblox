// Oyunun dünyasından ve modellerinden görsel çizer (tanıtım kapağı, sahne denetimi).
//   node araclar/sahne.mjs <three klasörü> <ayar.json> [ad …]
// ayar.json: { modeller: [dosya…], sahneler: { ad: { sahne, cikti, w, h, fov, kam:[x,y,z], hedef:[x,y,z], gece, gok:[ust,alt], sis:[yakın,uzak],
//   gunes:{yon,renk,guc}, ortam, parlama, ek:[{m,x,z,y?,ust?,yaw,olc}], isik:[{x,y,z,renk,guc,menzil}] } } }   konumlar sahne ortasına göre
import fs from 'fs'; import http from 'http'; import { createRequire } from 'module';
const { chromium } = createRequire('/opt/node22/lib/node_modules/')('playwright');
const [, , TK, AY, ...SEC] = process.argv;
const A = JSON.parse(fs.readFileSync(AY));
const M = Object.assign({}, ...(A.modeller || []).map((f) => JSON.parse(fs.readFileSync(f))));
const sayfa = (c) => `<body style="margin:0"><script type="importmap">{"imports":{"three":"/build/three.module.js","three/addons/":"/examples/jsm/"}}</script><script type="module">
import * as T from 'three';import {EffectComposer} from 'three/addons/postprocessing/EffectComposer.js';import {RenderPass} from 'three/addons/postprocessing/RenderPass.js';import {UnrealBloomPass} from 'three/addons/postprocessing/UnrealBloomPass.js';import {OutputPass} from 'three/addons/postprocessing/OutputPass.js';
const {d,c,M}=await (await fetch('/d')).json(),W=c.w,H=c.h;
const r=new T.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});r.setSize(W,H);r.toneMapping=T.ACESFilmicToneMapping;r.toneMappingExposure=c.poz??1.05;r.shadowMap.enabled=true;r.shadowMap.type=T.PCFSoftShadowMap;document.body.append(r.domElement);
const s=new T.Scene(),gok=c.gok||['#4f93dd','#cfe6f7'],G1=new T.Color(gok[0]),G2=new T.Color(gok[1]);s.fog=new T.Fog(G2,...(c.sis||[260,1300]));
const O=new T.Vector3(d.x,d.y,d.z);
s.add(new T.Mesh(new T.SphereGeometry(3000,32,24),new T.ShaderMaterial({side:T.BackSide,fog:false,depthWrite:false,uniforms:{a:{value:G1},b:{value:G2}},vertexShader:'varying vec3 p;void main(){p=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying vec3 p;uniform vec3 a,b;void main(){gl_FragColor=vec4(mix(b,a,pow(clamp(p.y*1.7+.02,0.,1.),.7)),1.);}'})));s.children.at(-1).position.copy(O);
let tohum=7;const rs=()=>(tohum=(tohum*16807)%2147483647)/2147483647;
if(c.gece){const v=[];for(let i=0;i<900;i++){const a=rs()*6.283,e=Math.asin(rs()*.96+.04);v.push(d.x+2500*Math.cos(e)*Math.cos(a),d.y+2500*Math.sin(e),d.z+2500*Math.cos(e)*Math.sin(a))}const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(v,3));s.add(new T.Points(g,new T.PointsMaterial({color:0xffffff,size:2.6,sizeAttenuation:false,fog:false,transparent:true,opacity:.8})))}
const or=c.ortam||['#dfeeff','#7a7458',1.4];s.add(new T.HemisphereLight(or[0],or[1],or[2]));
const gu=c.gunes||{yon:[-160,230,120],renk:'#fff0d2',guc:3};const l=new T.DirectionalLight(gu.renk,gu.guc);l.position.copy(O).add(new T.Vector3(...gu.yon));l.target.position.copy(O).add(new T.Vector3(...(gu.orta||[0,0,0])));l.castShadow=true;l.shadow.mapSize.set(4096,4096);const q=l.shadow.camera,ga=gu.alan||200;q.left=q.bottom=-ga;q.right=q.top=ga;q.far=900;l.shadow.bias=-.0006;l.shadow.normalBias=.25;s.add(l,l.target);
for(const i of c.isik||[]){const p=new T.PointLight(i.renk,i.guc,i.menzil||60,1.6);p.position.set(d.x+i.x,d.y+i.y,d.z+i.z);s.add(p)}
const n=2*d.g+1,g=new T.BufferGeometry(),v=[],k=[],ix=[];d.h.forEach((h,e)=>{const i=e%n-d.g,j=Math.floor(e/n)-d.g;v.push(d.x+i*d.a,h[0],d.z+j*d.a);const b=.88+rs()*.12,q=new T.Color(h[1]/255*b,h[2]/255*b,h[3]/255*b).convertSRGBToLinear();k.push(q.r,q.g,q.b)});
for(let j=0;j<n-1;j++)for(let i=0;i<n-1;i++){const a=j*n+i;ix.push(a,a+n,a+1,a+1,a+n,a+n+1)}
g.setAttribute('position',new T.Float32BufferAttribute(v,3));g.setAttribute('color',new T.Float32BufferAttribute(k,3));g.setIndex(ix);g.computeVertexNormals();const t=new T.Mesh(g,new T.MeshStandardMaterial({vertexColors:true,roughness:1}));t.receiveShadow=true;s.add(t);
const yuk=(x,z)=>{const i=Math.round(x/d.a)+d.g,j=Math.round(z/d.a)+d.g;return(d.h[j*n+i]||[d.y])[0]-d.y};
const su=new T.Mesh(new T.PlaneGeometry(9000,9000),new T.MeshStandardMaterial({color:0x2a7fae,transparent:true,opacity:.82,roughness:.2}));su.rotation.x=-Math.PI/2;su.position.set(d.x,-.4,d.z);s.add(su);
if(c.ot){const im=new T.InstancedMesh(new T.ConeGeometry(.11,1,3),new T.MeshStandardMaterial({roughness:1}),c.ot[0]);const mx=new T.Matrix4,e=new T.Euler,qq=new T.Quaternion;for(let i=0;i<c.ot[0];i++){const a=rs()*6.283,R=Math.sqrt(rs())*c.ot[1],x=c.hedef[0]*.5+c.kam[0]*.5+R*Math.cos(a),z=c.hedef[2]*.5+c.kam[2]*.5+R*Math.sin(a),h=.5+rs()*.9;e.set((rs()-.5)*.6,rs()*6,(rs()-.5)*.6);mx.compose(new T.Vector3(d.x+x,d.y+yuk(x,z)+h*.4,d.z+z),qq.setFromEuler(e),new T.Vector3(1,h,1));im.setMatrixAt(i,mx);im.setColorAt(i,new T.Color(c.ot[2]).offsetHSL((rs()-.5)*.04,0,(rs()-.5)*.12))}im.receiveShadow=true;s.add(im)}
const cyl=new T.CylinderGeometry(.5,.5,1,18);cyl.rotateZ(Math.PI/2);const poly=(v,f)=>{const g=new T.BufferGeometry(),p=[];for(const t of f)for(const i of t)p.push(...v[i]);g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.computeVertexNormals();return g};const h=.5;
const G={k:new T.BoxGeometry(),y:new T.SphereGeometry(.5,24,16),s:cyl,w:poly([[-h,-h,-h],[h,-h,-h],[-h,-h,h],[h,-h,h],[-h,h,h],[h,h,h]],[[0,1,3],[0,3,2],[2,3,5],[2,5,4],[0,4,5],[0,5,1],[0,2,4],[1,5,3]]),c:poly([[-h,-h,-h],[h,-h,-h],[-h,-h,h],[h,-h,h],[h,h,-h]],[[0,1,3],[0,3,2],[2,3,4],[0,2,4],[1,4,3],[0,4,1]])};
const ciz=(P,ust,kok)=>{const K={};for(const p of P){const y=p[0]+(p[19]==='Neon'?'N':p[20]>.05?'T':p[19]==='Metal'?'M':'');(K[y]??=[]).push(p)}
for(const y in K){const N=y[1]==='N',Tr=y[1]==='T',m=N?new T.MeshBasicMaterial({fog:!ust}):new T.MeshStandardMaterial({roughness:y[1]==='M'?.35:.8,metalness:y[1]==='M'?.35:0,transparent:Tr,opacity:Tr?.5:1,fog:!ust});const im=new T.InstancedMesh(G[y[0]],m,K[y].length);K[y].forEach((p,i)=>{const [,x,yy,z,a,b,c2,e,f,q,u,w,o,sx,sy,sz,R,Gg,B]=p;im.setMatrixAt(i,new T.Matrix4().set(a*sx,b*sy,c2*sz,x,e*sx,f*sy,q*sz,yy,u*sx,w*sy,o*sz,z,0,0,0,1));const co=new T.Color(R/255,Gg/255,B/255).convertSRGBToLinear();if(N)co.multiplyScalar(c.neon??1.6);im.setColorAt(i,co)});im.castShadow=!N&&!Tr;im.receiveShadow=!N;im.frustumCulled=false;(kok||s).add(im)}};
ciz(d.p);
for(const e of c.ek||[]){const gr=new T.Group();ciz(M[e.m],e.ust,gr);gr.position.set(d.x+e.x,d.y+(e.y??0)+(e.ust?0:yuk(e.x,e.z)),d.z+e.z);gr.rotation.set(e.rx||0,(e.yaw||0)*Math.PI/180,e.rz||0,'YXZ');gr.scale.setScalar(e.olc||1);s.add(gr)}
const c2=new T.PerspectiveCamera(c.fov,W/H,.3,6000);c2.position.set(d.x+c.kam[0],d.y+c.kam[1]+(c.kamYer?yuk(c.kam[0],c.kam[2]):0),d.z+c.kam[2]);c2.lookAt(d.x+c.hedef[0],d.y+c.hedef[1],d.z+c.hedef[2]);
const co=new EffectComposer(r,new T.WebGLRenderTarget(W,H,{type:T.HalfFloatType,samples:4}));co.addPass(new RenderPass(s,c2));const pa=c.parlama||[.35,.5,.92];co.addPass(new UnrealBloomPass(new T.Vector2(W/2,H/2),pa[0],pa[1],pa[2]));co.addPass(new OutputPass());co.render();window.bitti=1;
</script>`;
const adlar = SEC.length ? SEC : Object.keys(A.sahneler);
const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
await Promise.all(adlar.map(async (ad) => {
  const c = { w: 1920, h: 1080, ...A.sahneler[ad] };
  const kul = Object.fromEntries((c.ek || []).map((e) => [e.m, M[e.m]]));
  for (const k in kul) if (!kul[k]) throw new Error('model yok: ' + k);
  const srv = http.createServer((q, s) => {
    if (q.url === '/d') s.end(`{"d":${fs.readFileSync(c.sahne)},"c":${JSON.stringify(c)},"M":${JSON.stringify(kul)}}`);
    else if (q.url.endsWith('.js')) { s.setHeader('content-type', 'text/javascript'); s.end(fs.readFileSync(TK + q.url)); }
    else { s.setHeader('content-type', 'text/html'); s.end(sayfa(c)); }
  }).listen(0);
  const p = await b.newPage({ viewport: { width: c.w, height: c.h } });
  p.on('pageerror', (e) => console.log(ad, 'hata', e.message));
  await p.goto(`http://localhost:${srv.address().port}/`);
  await p.waitForFunction('window.bitti', null, { timeout: 100000 });
  await p.screenshot({ path: c.cikti, timeout: 90000 }); srv.close(); console.log(ad);
}));
await b.close();
