# Telefondan yayın rehberi

Bilgisayar ve Roblox Studio gerekmez. İlk iki adımı bir kez yapman yeterli, gerisi kendiliğinden olur.

## 1. Roblox API anahtarını oluştur

1. Telefonun tarayıcısında **[izinleri hazır bu bağlantıyı](https://create.roblox.com/dashboard/credentials?prefill=1&scope=universe%3A%2A%3Aread%2Cwrite%2Cpublish&scope=universe.place%3A%2A%3Aread%2Cwrite&scope=universe-places%3A%2A%3Awrite&scope=legacy-universe%3A%2A%3Amanage&scope=universe.place.luau-execution-session%3A%2A%3Aread%2Cwrite&scope=asset%3AU%3Aread%2Cwrite)** aç ve Roblox hesabınla gir. Sayfa sığmazsa tarayıcı menüsünden "Masaüstü sitesi"ni seç.
2. **Ad (Name):** `DraBornSurvival`
3. **Access Permissions** bölümünde şunlar seçili olmalı. Eksik varsa elle ekle:

| API sistemi | İşlemler | Ne işe yarar |
|---|---|---|
| universe | read, write, publish | Oyunu sıfırdan oluşturur ve yayınlar |
| universe.place | read, write | Adını ve açıklamasını yazar |
| universe-places | write | Yedek yayın yolu |
| legacy-universe | manage | Oyunu herkese açar |
| universe.place.luau-execution-session | read, write | Oyunu Roblox'un motorunda sınar |
| asset (assets) | read, write | Logo, kapak, simge, harita ve müzikleri yükler |

4. **Restrict by Experience** kapalı kalsın, çünkü oyun henüz yok. IP kısıtlaması ekleme.
5. **Save & Generate Key** düğmesine bas ve anahtarı kopyala. Bir kez gösterilir.

> Anahtar şifre gibidir. Sohbete, dosyaya, ekran görüntüsüne koyma. Yalnız GitHub Secret alanına yapıştır.
> 60 gün hiç kullanılmazsa kendiliğinden kapanır. O zaman aynı sayfadan yenileyip Secret'ı güncelle.

## 2. Anahtarı GitHub'a ekle

1. Tarayıcıda bu deponun **[Actions gizli anahtarları](https://github.com/DrabornEagle/DraBornSurvival-Roblox/settings/secrets/actions)** sayfasını aç.
2. **New repository secret** düğmesine bas.
3. **Name:** `ROBLOX_API_KEY`
4. **Secret:** kopyaladığın anahtar
5. **Add secret**

## 3. Yayınla

**[Actions → Roblox'a yayınla](https://github.com/DrabornEagle/DraBornSurvival-Roblox/actions/workflows/yayinla.yml)** sayfasında **Run workflow** düğmesine bas. Bundan sonra oyunda yapılan her değişiklik kendiliğinden yayınlanır.

Bu iş sırayla şunları yapar:

1. Anahtarı ve izinlerini denetler.
2. Oyun yoksa sıfırdan oluşturur, kimliğini `roblox.json` dosyasına yazar.
3. Logoyu, kapağı, eşya simgelerini, haritayı ve sesleri yükler. Aynı dosyayı ikinci kez yüklemez.
4. Oyunu derler ve yayınlar. Adını, açıklamasını, simgesini, kapağını ve cihaz ayarlarını yazar.
5. Dünyayı Roblox'un kendi motorunda kurup sınar. Sorun çıkarsa herkese açmaz.
6. Herkese açar ve eski sunucuları yeniler.

İşin sayfasındaki özet, her adımın sonucunu ve oyunun bağlantısını Türkçe yazar.

## 4. Yalnız senin yapabileceğin Roblox onayları

Oyun yayınlanınca sen hemen oynayabilirsin. Başkalarının girebilmesi için Roblox hesap sahibinden şunları ister, API ile yapılamaz:

**16 yaş ve üstüne açmak için**

- Hesabın en az 2 günlük olmalı.
- Roblox'ta yaş denetimini tamamla: Ayarlar → Hesap bilgileri → yüz taraması veya kimlik.
- [Creator Dashboard](https://create.roblox.com/dashboard/creations) → oyun → içerik derecelendirme sorusunu yanıtla.

**Her yaşa açmak için ayrıca**

- Hesabı doğrula ve iki adımlı girişi aç.
- 2 ay üst üste Roblox Plus veya Premium üyeliğin olsun ya da tek seferlik, koşullu iadeli 1.000 Robux yayın ücretini öde.
- İçerik anketinin tamamını doldur. Oyunda kansız, çizgi film tarzı canavar dövüşü var. Kumar, sohbet dışı kullanıcı içeriği ve gerçek para harcaması yok.
- Roblox'un inceleme sürecini bekle.

Onaylardan sonra 3. adımdaki işi bir kez daha çalıştır.

## Bir şey ters giderse

| Yazan | Ne yapmalı |
|---|---|
| `ROBLOX_API_KEY adlı GitHub Secret bulunamadı` | 2. adımı uygula, adın birebir aynı olduğundan emin ol |
| `Roblox bu anahtarı tanımadı` | Anahtarı boşluksuz ve tam yapıştır ya da yenile |
| `... izni yok` | Anahtarı düzenle, tablodaki işlemi ekle |
| Ses yüklenemedi | Kimliği doğrulanmamış hesap ayda 10 ses yükler. Oyun yedek seslerle çalışır, kalanlar sonraki çalıştırmada yüklenir |
| Simge veya kapak görünmüyor | Roblox denetimi sürüyor, genelde kısa sürede çıkar |
