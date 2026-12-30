<p align="center"><img src="gorsel/kapak.jpg" alt="DraBornSurvival, beş kahraman dişli aya karşı"></p>

# DraBornSurvival: Ejder Ocağı (Roblox)

[DraBornSurvival](https://github.com/DrabornEagle/DraBornSurvival) oyununun Roblox için sıfırdan yazılmış sürümü. Kendi Roblox karakterinle oynanır. Gündüz topla, üret ve inşa et. Akşam ocağına dön, çünkü ay her gece biraz daha yaklaşıyor.

**Telefondan yayınlamak için: [REHBER.md](REHBER.md)** (bilgisayar ve Roblox Studio gerekmez)

## Oyunda neler var

| | |
|---|---|
| **6 sınıf** | Kor Şövalyesi, Gölge Pençe, Fırtına Okçusu, Yıldız Bilgesi, Yaban Ruhu, Rün Demircisi; her birinde 4 yetenek |
| **Açık dünya** | 4096 × 4096 stud, 12 iklim, 6 köy, 5 arena, kamplar, kuleler, ejder kemikleri, mağaralar |
| **Devler** | Volkarth, Buzboynuz, Zeval, Alazka ve diğerleri: 11 dev, evreli saldırılar |
| **Aylar** | Her gece yaklaşan ay düşer ve savaşa dönüşür; buz, alev, fırtına, göz ve daha fazlası |
| **Eşya** | 211 eşya, üretim, güçlendirme, 5 kademe silah ve zırh, efsane silahlar |
| **İnşa** | 85 blok, ocak, sandık, tezgâhlar |
| **Yol** | 6 duraklı tren, uzaya kalkan roket, rüzgâr taşları |
| **Afet** | Fırtına, hortum, kum hortumu, tipi, dolu, deprem, şimşek, göktaşı |
| **Görev** | 53 görev: ana hikâye, köylü görevleri, köy savunması, yarışlar |
| **Kayıt** | 3 yuva, kendiliğinden kayıt, en iyiler listesi |
| **Oynanış** | Telefon, tablet ve bilgisayar; 12 kişilik sunucular; ayrı Eğlence modu |

<p><img src="gorsel/tanitim_dev.jpg" width="49%" alt="Volkarth savaşı"> <img src="gorsel/tanitim_koy.jpg" width="49%" alt="Fısıltı Oyuğu köyü"></p>
<p><img src="gorsel/tanitim_tren.jpg" width="49%" alt="Ejder treni"> <img src="gorsel/tanitim_buz.jpg" width="49%" alt="Buz Tahtı"></p>

Görseller oyunun kendi dünya ve model kodundan çizilmiştir, Roblox içinden ekran görüntüsü değildir.

## Klasörler

| Klasör | İçerik |
|---|---|
| `src/shared` | Dünya üretimi, zaman ve hava, eşya, tarif, görev, yaratık verileri, modeller |
| `src/server` | Kayıt, dövüş, yaratık ve dev yapay zekâsı, inşa, afet, görev, arazi kurulumu |
| `src/client` | Arayüz, kontroller, animasyon, efekt, gökyüzü, ses, tren, roket |
| `src/first` | Açılış ekranı |
| `gorsel`, `ses` | Roblox'a yüklenen simge, harita, kapak ve ses paketleri |
| `araclar` | Yayın betiği, görsel ve ses üreticileri, deneme çalıştırıcı |
| `test` | Studio gerektirmeyen denemeler: motor taklidi, sunucu, istemci, arayüz yerleşimi, Roblox duman testi |

## Yayın nasıl işliyor

Ana dala giden her değişiklikte [Roblox'a yayınla](.github/workflows/yayinla.yml) işi oyunu Rojo ile derler, Roblox Open Cloud ile yükler ve yayınlar. Oyun yoksa `POST /universes/v1/universes/create` ile sıfırdan oluşturur. Ad, açıklama, simge, kapak ve sesler de buradan güncellenir. Anahtar yalnız `ROBLOX_API_KEY` adlı GitHub Secret'ta durur.

## Geliştirme

```bash
rojo build default.project.json -o oyun.rbxl   # derle
araclar/dene.sh                                # bütün denemeler (rojo, lune, node)
```
