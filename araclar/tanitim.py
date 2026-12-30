#!/usr/bin/env python3
"""Roblox sayfasının tanıtım görsellerini oyunun kendi dünyası ve modelleriyle üretir.

Kullanım: python3 araclar/tanitim.py <three klasörü> [genişlik yükseklik]
Gerekenler: rojo, lune, node + Playwright, npm'den three, Pillow. Çıktı: gorsel/kapak.jpg ve gorsel/tanitim_*.jpg
"""
import json, math, pathlib, subprocess, sys, tempfile
from PIL import Image, ImageFilter
KOK = pathlib.Path(__file__).resolve().parent.parent
THREE = sys.argv[1]
W, H = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (1920, 1080)
G = pathlib.Path(tempfile.mkdtemp())
def kos(*a, cwd=KOK): subprocess.run([str(x) for x in a], cwd=cwd, check=True, stdout=subprocess.DEVNULL)
kos("rojo", "build", "default.project.json", "-o", G / "oyun.rbxl")
T = KOK / "test"
isler = [subprocess.Popen([str(x) for x in a], cwd=T, stdout=subprocess.DEVNULL) for a in (
    ["lune", "run", "modeller", G / "oyun.rbxl", G / "m.json"],
    ["lune", "run", "kahraman", G / "oyun.rbxl", G / "k.json"],
    ["lune", "run", "sahne", G / "oyun.rbxl", G, "home:home:330", "mantar:koy_mantar:260", "ates:arena_fire:330", "buz:arena_ice:330", "tren:tren:5:-150:330"])]
assert all(p.wait() == 0 for p in isler)
def S(ad): return str(G / f"{ad}.json")
def one(kam,hed,ileri,yan,**k): # kameraya göre yer: ileri uzaklık, sağa kayma
    dx,dz=hed[0]-kam[0],hed[2]-kam[2]; u=math.hypot(dx,dz); dx/=u; dz/=u
    return dict(x=round(kam[0]+dx*ileri-dz*yan,2),z=round(kam[2]+dz*ileri+dx*yan,2),**k)
def bak(kam,hed): # kameraya dönük yaw
    dx,dz=kam[0]-hed[0],kam[2]-hed[2]; return math.degrees(math.atan2(-dx,-dz))
gece=dict(gece=True,gok=['#0c1236','#6a2f5c'],sis=[160,1000],ortam=['#93a0ff','#3a2a3c',1.5])
k=[-66,3.4,-18]; h=[0,14.5,0]; f=bak(k,h)
def E(m,i,sg,don=0,**q): return one(k,h,i,sg,m=m,yaw=f+don,**q)
sc={
 'kapak':dict(sahne=S('home'),fov=44,kam=k,hedef=h,**gece,ot=[30000,62,'#5f8f3a'],
   gunes=dict(yon=[-130,120,40],renk='#ffc4a0',guc=2.3,alan=110),
   ek=[E('ay_dis',330,66,y=66,ust=1,olc=3.3,don=10),
       E('sovalye',15.5,0.4,don=-8),E('okcu',18.5,-6.2,don=-14),E('bilge',18,6.6,don=14),E('golge',22,-11.6,don=-26),E('demirci',22,12,don=22),
       E('curuk',36,-7),E('curuk',46,14,don=20),E('ayazcuruk',50,-17),E('agci',38,17,don=10),E('kandil',44,-24,y=3),E('kemikokcu',52,7),E('ejder',22,-1,y=9.5,don=40,olc=.8)],
   isik=[one(k,h,30,-2,y=9,renk='#ff6a4a',guc=300,menzil=60),one(k,h,8,-10,y=8,renk='#ffb27a',guc=90,menzil=40)]),
}
def sahne(ad,yer,k_,h_,ekler,**q):
    global k,h,f
    k,h=k_,h_; f=bak(k,h); sc[ad]=dict(sahne=S(yer),kam=k,hedef=h,ek=ekler(),**{'fov':46,**q})
gun=dict(gok=['#3f8be0','#d4ecfb'],sis=[260,1500])
sahne('dev','ates',[-92,4.5,46],[0,27,0],lambda:[E('volkarth',122,6),E('sovalye',17,-7,don=165),E('bilge',19,0,don=185),E('golge',24,8,don=200),E('okcu',21,13,don=190),E('ifrit',56,-30,y=7),E('ifrit',62,34,y=9),E('kozkabuk',95,-52,don=30,olc=.55)],
  gok=['#2a0f1c','#d2602e'],sis=[120,800],ortam=['#ffc09a','#5a2418',1.7],gunes=dict(yon=[-190,150,110],renk='#ffd09a',guc=3,alan=170),fov=48)
sahne('koy','mantar',[74,3.6,70],[0,11,-4],lambda:[E('okcu',16,-6.4,don=-14),E('golge',18,-1,don=0),E('demirci',17,5,don=16),E('tombul',20,-11,don=30),E('yunak',27,11,don=60),E('kandil',42,2,y=4)],
  gok=['#4a34a8','#f4a8dc'],sis=[200,1200],ortam=['#f0dcff','#7a5a90',1.4],gunes=dict(yon=[60,130,190],renk='#ffe0f0',guc=2.8,alan=150),ot=[16000,52,'#a866c8'])
sahne('buz','buz',[84,4.5,60],[0,24,0],lambda:[E('buzboynuz',56,2.5,olc=1.1),E('sovalye',17,-7,don=165),E('bilge',18,-1,don=185),E('demirci',19,6,don=190),E('ayazcuruk',44,24,don=10),E('buzagci',40,-22,don=-20)],
  gok=['#2a5fae','#e8f4fc'],sis=[150,1100],ortam=['#e4f2ff','#8a98a8',1.4],gunes=dict(yon=[170,150,80],renk='#ffe8c8',guc=2.8,alan=150))
sahne('ev','home',[-66,3.6,-18],[0,11,0],lambda:[E('sovalye',17,-7,don=-14),E('bilge',18,5.5,don=14),E('okcu',21,11.5,don=16),E('ejder',19,-1,y=8.5,don=30,olc=.7),E('geyik',33,3,don=80),E('yunak',30,-14,don=-70),E('tombul',22,12,don=40)],
  ot=[30000,62,'#74b83c'],gunes=dict(yon=[-150,170,90],renk='#fff0d2',guc=3,alan=130),**gun)
sahne('tren','tren',[-62,24,62],[26,30,0],lambda:[E('ejder',26,-14,y=34,don=-60,olc=1.1)],
  gok=['#2f7fd8','#fbe6c0'],sis=[260,1500],ortam=['#fff0dc','#a08858',1.4],gunes=dict(yon=[170,150,130],renk='#ffe6bc',guc=3,alan=150))
for ad, v in sc.items(): v.update(w=W, h=H, cikti=str(G / f"{ad}.png"))
(G / "ayar.json").write_text(json.dumps(dict(modeller=[S("m"), S("k")], sahneler=sc)))
kos("node", "araclar/sahne.mjs", THREE, G / "ayar.json")
for ad in sc:
    r = Image.open(G / f"{ad}.png").convert("RGBA")
    if ad == "kapak":
        l = Image.open(KOK / "gorsel/logo.png").convert("RGBA"); l = l.crop(l.getbbox())
        w = W * 830 // 1920; l = l.resize((w, l.height * w // l.width), Image.LANCZOS); yer = (W // 48, W // 53)
        g = Image.new("RGBA", r.size); a = Image.new("RGBA", l.size, (10, 6, 22, 255)); a.putalpha(l.getchannel("A")); g.paste(a, yer, a)
        g = g.filter(ImageFilter.GaussianBlur(W // 120)); r = Image.alpha_composite(Image.alpha_composite(r, g), g); r.paste(l, yer, l)
    r.convert("RGB").save(KOK / "gorsel" / (("kapak" if ad == "kapak" else f"tanitim_{ad}") + ".jpg"), quality=93, subsampling=0)
    print(ad)
