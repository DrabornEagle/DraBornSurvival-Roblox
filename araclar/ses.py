#!/usr/bin/env python3
"""Oyun seslerini Roblox'a az dosyayla yüklenecek paketlere birleştirir.

Kullanım: python3 araclar/ses.py <drabornsurvival/client/public/audio>
Roblox bir ses dosyasında en çok 7 dakikaya izin verir ve kimliği doğrulanmamış
hesaba ayda 10 yükleme hakkı tanır; bu yüzden 25 parça 5 pakete sığdırılır.
Çıktı: ses/*.ogg ve src/shared/Veri/Sesler.json  { ad: [paket, başlangıç, süre] }
"""
import json, subprocess, sys, tempfile, pathlib
KOK = pathlib.Path(__file__).resolve().parent.parent
KAY = pathlib.Path(sys.argv[1])
ARA = 0.5
PAKET = {
    "efekt": ["sfx", "ruzgar", "yagmur", "tipi", "kasirga", "tren", "roket"],
    "muzik1": ["menu", "day", "night", "cave", "acilis", "win"],
    "muzik2": ["desert", "yolculuk", "safak", "ocak", "afet"],
    "muzik3": ["boss_agac", "boss_anka", "boss_dev", "boss_kaiju"],
    "muzik4": ["boss_kral", "boss_moon", "boss_storm", "boss_zeval"],
}
HZ = 44100
harita, isler = {}, []
(KOK / "ses").mkdir(exist_ok=True)
for paket, adlar in PAKET.items():
    kanal = 1 if paket == "efekt" else 2
    ham, n = b"", 0
    for ad in adlar:
        v = subprocess.run(["ffmpeg", "-v", "error", "-i", str(KAY / f"{ad}.mp3"), "-f", "s16le", "-ar", str(HZ), "-ac", str(kanal), "-"], stdout=subprocess.PIPE, check=True).stdout
        k = len(v) // (2 * kanal)
        harita[ad] = [paket, round(n / HZ, 4), round(k / HZ, 4)]
        bos = b"\0" * (int(ARA * HZ) * 2 * kanal)
        ham += v + bos
        n += k + int(ARA * HZ)
    assert n / HZ < 419, f"{paket} 7 dakikayı aşıyor"
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(HZ), "-ac", str(kanal), "-i", "-", "-c:a", "libvorbis", "-q:a", "3" if kanal == 2 else "4", str(KOK / "ses" / f"{paket}.ogg")], stdin=subprocess.PIPE)
    isler.append((p, ham, paket, n / HZ))
import threading
ip = [threading.Thread(target=p.communicate, args=(h,)) for p, h, _, _ in isler]
[t.start() for t in ip]; [t.join() for t in ip]
for p, _, ad, s in isler:
    assert p.returncode == 0
    print(f"{ad}: {s:.0f} sn, {(KOK / 'ses' / (ad + '.ogg')).stat().st_size / 1e6:.1f} MB")
(KOK / "src/shared/Veri/Sesler.json").write_text(json.dumps(harita, separators=(",", ":")) + "\n")
