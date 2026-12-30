#!/usr/bin/env python3
"""Asıl oyunun görsellerinden Roblox'a yüklenecek sayfaları üretir (bir kez çalışır, çıktısı gorsel/ altındadır).
Kullanım: python3 araclar/gorsel.py <drabornsurvival/client>"""
import json, sys, os
from PIL import Image
K = sys.argv[1]
C = os.path.join(os.path.dirname(__file__), '..', 'gorsel')
V = json.load(open(os.path.join(os.path.dirname(__file__), '..', 'src/shared/Veri/Ikonlar.json')))
def ac(ad): return Image.open(f'{K}/public/img/{ad}').convert('RGBA')
def veri(ad): return json.load(open(f'{K}/src/data/{ad}.json'))
def sayfa(kaynak, d, adlar, dosya, satir):
    im = ac(kaynak); kol = d['cols']; h = im.width // kol
    o = Image.new('RGBA', (1024, satir * 128))
    for i, a in enumerate(adlar):
        j = d['names'].index(a)
        g = im.crop((j % kol * h, j // kol * h, j % kol * h + h, j // kol * h + h)).resize((128, 128), Image.LANCZOS)
        o.paste(g, (i % 8 * 128, i // 8 * 128))
    o.save(f'{C}/{dosya}.png', optimize=True)
e = V['esya']
for n in range(0, len(e), 64):
    sayfa('icons.webp', veri('icons'), e[n:n + 64], f'esya{n // 64 + 1}', 8)
sayfa('dugme.webp', veri('dugme'), V['dugme'], 'dugme', 7)
sayfa('yetenek.webp', veri('yetenek'), V['yetenek'], 'yetenek', 3)
l = ac('logo.webp'); print('logo', l.size)
l.thumbnail((1024, 1024), Image.LANCZOS); l.save(f'{C}/logo.png', optimize=True)
k = ac('kapak.webp').convert('RGB'); print('kapak', k.size)
k.resize((1920, 1080), Image.LANCZOS).save(f'{C}/kapak.png', optimize=True)
ac('ikon512.png').convert('RGB').save(f'{C}/ikon.png', optimize=True)
