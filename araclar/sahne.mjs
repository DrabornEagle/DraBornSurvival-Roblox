// node sahne.mjs <three klasörü> <sahne.json> <çıktı.png> <W> <H> <fov> <px,py,pz> <hx,hy,hz> [gece]   (yerler sahne ortasına göre)
import fs from 'fs'; import http from 'http'; import { createRequire } from 'module';
const { chromium } = createRequire('/opt/node22/lib/node_modules/')('playwright');
const [, , TK, J, CIK, W, H, FOV, P, HD, GECE = ''] = process.argv;
const html = `<body style="margin:0"><script type="importmap">{"imports":{"three":"/three.module.js"}}</script><script type="module">
import * as T from 'three';
const d=await (await fetch('/d')).json(), gece=${GECE ? 1 : 0};
const r=new T.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});r.setSize(${W},${H});r.toneMapping=T.ACESFilmicToneMapping;r.toneMappingExposure=${GECE ? 0.9 : 1.05};r.shadowMap.enabled=true;document.body.append(r.domElement);
const s=new T.Scene(), gok=new T.Color(gece?0x141a34:0x8fc4ee);s.background=gok;s.fog=new T.Fog(gok,200,1100);
s.add(new T.HemisphereLight(gece?0x6a78b8:0xdfeeff,gece?0x20202c:0x7a7458,gece?1.1:1.5));
const O=new T.Vector3(d.x,d.y,d.z);
const l=new T.DirectionalLight(gece?0x9fb0ff:0xfff0d2,gece?1:3);l.position.set(d.x-160,d.y+230,d.z+120);l.target.position.copy(O);l.castShadow=true;l.shadow.mapSize.set(4096,4096);const q=l.shadow.camera;q.left=q.bottom=-220;q.right=q.top=220;q.far=700;l.shadow.bias=-.0008;l.shadow.normalBias=.4;s.add(l,l.target);
const n=2*d.g+1,g=new T.BufferGeometry(),v=[],c=[],ix=[];d.h.forEach((h,k)=>{const i=k%n-d.g,j=Math.floor(k/n)-d.g;v.push(d.x+i*d.a,h[0],d.z+j*d.a);const q=new T.Color(h[1]/255*.92,h[2]/255*.92,h[3]/255*.92).convertSRGBToLinear();c.push(q.r,q.g,q.b)});
for(let j=0;j<n-1;j++)for(let i=0;i<n-1;i++){const a=j*n+i;ix.push(a,a+n,a+1,a+1,a+n,a+n+1)}
g.setAttribute('position',new T.Float32BufferAttribute(v,3));g.setAttribute('color',new T.Float32BufferAttribute(c,3));g.setIndex(ix);g.computeVertexNormals();const t=new T.Mesh(g,new T.MeshStandardMaterial({vertexColors:true,roughness:1}));t.receiveShadow=true;s.add(t);
const su=new T.Mesh(new T.PlaneGeometry(9000,9000),new T.MeshStandardMaterial({color:0x2a7fae,transparent:true,opacity:.82,roughness:.2}));su.rotation.x=-Math.PI/2;su.position.set(d.x,-.4,d.z);s.add(su);
const cyl=new T.CylinderGeometry(.5,.5,1,14);cyl.rotateZ(Math.PI/2);const poly=(v,f)=>{const g=new T.BufferGeometry(),p=[];for(const t of f)for(const i of t)p.push(...v[i]);g.setAttribute('position',new T.Float32BufferAttribute(p,3));g.computeVertexNormals();return g};const h=.5;
const G={k:new T.BoxGeometry(),y:new T.SphereGeometry(.5,14,10),s:cyl,w:poly([[-h,-h,-h],[h,-h,-h],[-h,-h,h],[h,-h,h],[-h,h,h],[h,h,h]],[[0,1,3],[0,3,2],[2,3,5],[2,5,4],[0,4,5],[0,5,1],[0,2,4],[1,5,3]]),c:poly([[-h,-h,-h],[h,-h,-h],[-h,-h,h],[h,-h,h],[h,h,-h]],[[0,1,3],[0,3,2],[2,3,4],[0,2,4],[1,4,3],[0,4,1]])};
const K={};for(const p of d.p){const k=p[0]+(p[19]==='Neon'?'N':p[20]>.05?'T':'');(K[k]??=[]).push(p)}
for(const k in K){const N=k[1]==='N',Tr=k[1]==='T',m=N?new T.MeshBasicMaterial():new T.MeshStandardMaterial({roughness:.85,transparent:Tr,opacity:Tr?.5:1});const im=new T.InstancedMesh(G[k[0]],m,K[k].length);K[k].forEach((p,i)=>{const [,x,y,z,a,b,c,e,f,q,u,w,o,sx,sy,sz,R,Gg,B]=p;im.setMatrixAt(i,new T.Matrix4().set(a*sx,b*sy,c*sz,x,e*sx,f*sy,q*sz,y,u*sx,w*sy,o*sz,z,0,0,0,1));im.setColorAt(i,new T.Color(R/255,Gg/255,B/255).convertSRGBToLinear())});im.castShadow=!N&&!Tr;im.receiveShadow=!N;im.frustumCulled=false;s.add(im)}
const c2=new T.PerspectiveCamera(${FOV},${W}/${H},.3,4000);const pp=[${P}],hh=[${HD}];c2.position.set(d.x+pp[0],d.y+pp[1],d.z+pp[2]);c2.lookAt(d.x+hh[0],d.y+hh[1],d.z+hh[2]);r.render(s,c2);window.bitti=1;
</script>`;
const srv = http.createServer((q, s) => { if (q.url === '/d') s.end(fs.readFileSync(J)); else if (q.url.endsWith('.js')) { s.setHeader('content-type', 'text/javascript'); s.end(fs.readFileSync(TK + q.url)); } else { s.setHeader('content-type', 'text/html'); s.end(html); } }).listen(0);
const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const p = await b.newPage({ viewport: { width: +W, height: +H } });
p.on('pageerror', (e) => console.log('hata', e.message));
await p.goto(`http://localhost:${srv.address().port}/`);
await p.waitForFunction('window.bitti', null, { timeout: 90000 });
await p.screenshot({ path: CIK }); await b.close(); srv.close();
