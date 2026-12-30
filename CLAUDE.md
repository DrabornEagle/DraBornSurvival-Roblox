# DraBornSurvival-Roblox çalışma notları

- Kullanıcı yalnız telefondan çalışır, Studio kullanmaz. Türkçe yaz. Oyun yazıları, işleme iletileri ve belgeler Türkçe.
- Roblox API anahtarı yalnız `ROBLOX_API_KEY` GitHub Secret'ındadır. Sohbette isteme, dosyaya veya günlüğe yazma.
- Ana dala gönderim oyunu canlı yayınlar (`.github/workflows/yayinla.yml`). Önce `araclar/dene.sh` temiz olmalı.
- `roblox.json` ve `src/shared/Veri/Varlik.json` yayın işi tarafından yazılır; elle değiştirme. İş bu dosyaları depoya işlediği için göndermeden önce çek.
- `roblox.json` silinirse iş ikinci bir oyun oluşturur.

## Kurallar

- Ölçü: kaynak oyundaki 1 metre ≈ 3 stud, blok 4 stud, dünya 4096², deniz y=0, gün 1200 sn.
- Dünya tohumdan üretilir (`Dunya.luau`); sunucu ve istemci aynı işlevi kullanır.
- Vuruşu, hasarı, ganimeti sunucu belirler. İstemci yalnız istek gönderir.
- Zaman `workspace.T0` özniteliğinden hesaplanır; hava, afet, ay ve tren ayrıca eşitlenmez.
- Telefonda düğme en az 44 px, yazı en az 12 px. Yerleşim `test/yerlesim.luau` ile denetlenir.
- Uydurma varlık kimliği kullanma. Yüklenmemiş varlığın yedeği olmalı (`Varlik.json` boşken oyun çalışır).
- Ses dosyaları pakettir; bölgeler `Sesler.json` ve `Ikonlar.json.ses` içindedir. Hesap doğrulanmamışsa ayda 10 ses yüklenir.

## Üreticiler

- `python3 araclar/gorsel.py <drabornsurvival/client>`: simge sayfaları, logo, harita
- `python3 araclar/ses.py <drabornsurvival/client/public/audio>`: ses paketleri
- `python3 araclar/tanitim.py <three klasörü>`: kapak ve tanıtım görselleri
