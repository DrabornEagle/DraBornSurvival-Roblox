#!/usr/bin/env node
// DraBornSurvival → Roblox yayın hattı (Node 20+, ek paket gerekmez)
//
//   node araclar/yayinla.mjs hazirla            anahtarı denetler, oyun yoksa sıfırdan oluşturur
//   node araclar/yayinla.mjs varliklar          değişen görsel ve sesleri yükler, Varlik.json'u yazar
//   node araclar/yayinla.mjs yayinla oyun.rbxl  oyunu yayınlar, adını, ayarlarını, simgesini günceller
//   node araclar/yayinla.mjs dene               dünyayı Roblox'un kendi motorunda kurup sınar
//   node araclar/yayinla.mjs ac                 oyunu herkese açar, eski sunucuları yeniler
//
// Anahtar yalnız ROBLOX_API_KEY ortam değişkeninden okunur; hiçbir yere yazılmaz.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';

const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const API = process.env.ROBLOX_API_TABAN || 'https://apis.roblox.com';
const KEY = (process.env.ROBLOX_API_KEY || '').trim();
const KAYIT = path.join(KOK, 'roblox.json');
const VARLIK = path.join(KOK, 'src/shared/Veri/Varlik.json');
const SABLON = 95206881; // Roblox'un boş "Baseplate" şablonu
const HIZ = Number(process.env.YAYIN_BEKLEME || 1);

const bekle = (sn) => new Promise((r) => setTimeout(r, sn * 1000 * HIZ));
const oku = (p, y) => (fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, 'utf8')) : y);
const yaz = (p, v) => fs.writeFileSync(p, JSON.stringify(v, null, 2) + '\n');
const ozetDosya = process.env.GITHUB_STEP_SUMMARY;
const say = (t) => { console.log(t); if (ozetDosya) fs.appendFileSync(ozetDosya, t + '\n\n'); };
const uyar = (t) => { say('⚠️ ' + t); if (process.env.GITHUB_ACTIONS) console.log('::warning::' + t.replace(/\n/g, ' ')); };
const dur = (t) => { say('❌ ' + t); if (process.env.GITHUB_ACTIONS) console.log('::error::' + t.replace(/\n/g, ' ')); process.exit(1); };
const k = oku(KAYIT, { universeId: null, placeId: null, varliklar: {} });
const kaydet = () => yaz(KAYIT, k);

class ApiHatasi extends Error {
  constructor(durum, metin, yol) { super(`${durum} ${yol}: ${metin}`); this.durum = durum; this.metin = metin; }
}
async function istek(yontem, yol, { json, form, dene = 5 } = {}) {
  for (let i = 1; ; i++) {
    let r;
    try {
      r = await fetch(yol.startsWith('http') ? yol : API + yol, {
        method: yontem,
        headers: { 'x-api-key': KEY, ...(json ? { 'content-type': 'application/json' } : {}) },
        body: json ? JSON.stringify(json) : form ? form() : undefined,
        signal: AbortSignal.timeout(180000),
      });
    } catch (e) {
      // Oluşturma isteği yarıda kaldıysa yeniden göndermek ikinci bir oyun açabilir
      if (yontem === 'POST' || i >= dene) throw new ApiHatasi(0, e.message, yol);
      await bekle(2 ** i);
      continue;
    }
    const metin = await r.text();
    if (r.ok) { try { return metin ? JSON.parse(metin) : {}; } catch { return { metin }; } }
    if ((r.status === 429 || (r.status >= 500 && yontem !== 'POST')) && i < dene) {
      await bekle(Math.min(60, Number(r.headers.get('retry-after')) || 2 ** (i + 1)));
      continue;
    }
    throw new ApiHatasi(r.status, metin.slice(0, 600), `${yontem} ${yol.replace(/\?.*/, '')}`);
  }
}
/** Bitmesi beklenen işlem: /assets/v1/operations/… */
async function islem(o, enCok = 180) {
  const id = o.operationId || (o.path || '').split('/').pop();
  for (let t = 0; !o.done; ) {
    if (t > enCok) throw new Error(`işlem ${enCok} sn içinde bitmedi (${id})`);
    const b = t < 10 ? 2 : 5;
    await bekle(b);
    t += b;
    o = await istek('GET', `/assets/v1/operations/${id}`);
  }
  if (o.error) throw new Error(o.error.message || JSON.stringify(o.error));
  return o.response || {};
}
/** Zorunlu olmayan adım: olmazsa yayın durmaz, nedeni Türkçe yazılır. */
async function istege(ad, f, izin) {
  try { return await f(); } catch (e) {
    uyar(`${ad} yapılamadı: ${e.message}` + ((e.durum === 401 || e.durum === 403) && izin ? `\n   Anahtarda şu izin eksik olabilir: ${izin}` : ''));
    return undefined;
  }
}

// ── 1. anahtar ve oyun ──
const GEREKLI = [
  ['universe', ['write', 'publish'], true, 'oyunu oluşturmak ve yayınlamak'],
  ['universe.place', ['write'], false, 'oyunun adını ve açıklamasını yazmak'],
  ['universe-places', ['write'], false, 'yedek yayın yolu'],
  ['asset', ['read', 'write'], false, 'görsel ve ses yüklemek'],
  ['legacy-universe', ['manage'], false, 'oyunu herkese açmak'],
  ['universe.place.luau-execution-session', ['read', 'write'], false, "oyunu Roblox motorunda sınamak"],
];
async function anahtar() {
  if (!KEY) dur('ROBLOX_API_KEY adlı GitHub Secret bulunamadı. REHBER.md dosyasındaki 1. ve 2. adımı uygula.');
  let b;
  try { b = await istek('POST', '/api-keys/v1/introspect', { json: { apiKey: KEY } }); } catch (e) {
    dur(`Roblox bu anahtarı tanımadı (${e.durum || 'bağlantı yok'}). Anahtarın tamamını, boşluksuz yapıştırdığından emin ol; gerekirse yeni anahtar üretip Secret'ı güncelle.`);
  }
  if (b.enabled === false) dur('Anahtar kapalı. Creator Dashboard → API Keys sayfasından aç.');
  if (b.expired) dur('Anahtarın süresi dolmuş. Creator Dashboard → API Keys sayfasında "Regenerate" ile yenile, Secret\'ı güncelle.');
  const var_ = {};
  for (const s of b.scopes || []) (var_[s.name] ||= new Set(), (s.operations || []).forEach((o) => var_[s.name].add(o)));
  for (const [ad, isl, sart, ne] of GEREKLI) {
    const eksik = isl.filter((i) => !var_[ad]?.has(i));
    if (!eksik.length) continue;
    const t = `Anahtarda "${ad}" için ${eksik.join(', ')} izni yok (${ne} için gerekli). REHBER.md 1. adıma bak.`;
    if (sart && !(ad === 'universe' && k.universeId && !eksik.includes('publish'))) dur(t); else uyar(t);
  }
  return String(b.authorizedUserId || k.sahip || '');
}
async function hazirla() {
  k.sahip = (await anahtar()) || k.sahip;
  if (k.universeId && k.placeId) { kaydet(); return say(`✅ Anahtar geçerli. Oyun hazır: https://www.roblox.com/games/${k.placeId}`); }
  const y = await istek('POST', '/universes/v1/universes/create', { json: { templatePlaceId: SABLON, isPublish: false } }).catch((e) => dur(`Oyun oluşturulamadı: ${e.message}`));
  k.universeId = y.universeId;
  k.placeId = y.rootPlaceId;
  if (!k.universeId || !k.placeId) dur('Roblox oyun kimliği döndürmedi: ' + JSON.stringify(y));
  kaydet();
  say(`🎉 Oyun sıfırdan oluşturuldu: https://www.roblox.com/games/${k.placeId}`);
}

// ── 2. görsel ve sesler ──
const TUR = { '.png': ['Image', 'image/png'], '.jpg': ['Image', 'image/jpeg'], '.ogg': ['Audio', 'audio/ogg'] };
const SIRA = ['gorsel/ikon.png', 'gorsel/kapak.jpg', 'gorsel/logo.png', 'gorsel/dugme.png', 'gorsel/yetenek.png', 'gorsel/harita.png', 'gorsel/esya1.png', 'gorsel/esya2.png', 'gorsel/esya3.png', 'gorsel/esya4.png', 'gorsel/tanitim_dev.jpg', 'gorsel/tanitim_koy.jpg', 'gorsel/tanitim_tren.jpg', 'gorsel/tanitim_buz.jpg', 'gorsel/tanitim_ev.jpg', 'ses/efekt.ogg', 'ses/muzik1.ogg', 'ses/muzik2.ogg', 'ses/muzik3.ogg', 'ses/muzik4.ogg'];
async function yukle(dosya) {
  const ham = fs.readFileSync(path.join(KOK, dosya));
  const ozet = crypto.createHash('sha256').update(ham).digest('hex').slice(0, 16);
  const eski = k.varliklar[dosya];
  if (eski?.id && eski.ozet === ozet) return false;
  const [tur, mime] = TUR[path.extname(dosya)];
  const ad = 'DraBorn ' + path.basename(dosya).replace(/\.\w+$/, '');
  const bag = { creator: { userId: String(k.sahip) }, ...(tur === 'Image' ? { assetPrivacy: 'OpenUse' } : {}) };
  const r = await islem(await istek('POST', '/assets/v1/assets', {
    form: () => {
      const f = new FormData();
      f.set('request', JSON.stringify({ assetType: tur, displayName: ad, description: 'DraBornSurvival oyun varlığı', creationContext: bag }));
      f.set('fileContent', new Blob([ham], { type: mime }), path.basename(dosya));
      return f;
    },
  }));
  const id = r.assetId || (r.path || '').split('/').pop();
  if (!id) throw new Error('kimlik dönmedi: ' + JSON.stringify(r).slice(0, 200));
  k.varliklar[dosya] = { id: String(id), ozet };
  kaydet();
  return true;
}
function varlikYaz() {
  const id = (d) => (k.varliklar[d]?.id ? 'rbxassetid://' + k.varliklar[d].id : '');
  const v = { esya: [1, 2, 3, 4].map((i) => id(`gorsel/esya${i}.png`)), yetenek: '', dugme: '', harita: '', logo: '', ses: {} };
  if (v.esya.some((x) => !x)) v.esya = [];
  for (const a of ['yetenek', 'dugme', 'harita', 'logo']) v[a] = id(`gorsel/${a}.png`);
  for (const d of SIRA) if (d.startsWith('ses/') && id(d)) v.ses[path.basename(d, '.ogg')] = id(d);
  yaz(VARLIK, v);
}
async function varliklar() {
  await anahtar();
  let n = 0, sesDur = false;
  const kalan = [];
  for (const d of SIRA) {
    if (!fs.existsSync(path.join(KOK, d))) continue;
    if (sesDur && d.startsWith('ses/')) { if (!k.varliklar[d]) kalan.push(d); continue; }
    const s = await istege(`${d} yüklemesi`, () => yukle(d), 'asset (read, write)');
    if (s) { n++; console.log(`  ⬆️ ${d} → ${k.varliklar[d].id}`); }
    if (s === undefined && !k.varliklar[d]) { kalan.push(d); if (d.startsWith('ses/')) sesDur = true; }
  }
  varlikYaz();
  say(`🖼️ Görsel ve sesler: ${n} yeni yükleme, ${Object.keys(k.varliklar).length}/${SIRA.length} hazır.`);
  if (kalan.length) uyar(`Yüklenemeyenler sonraki çalıştırmada yeniden denenir, oyun bu arada yedek simge ve seslerle çalışır: ${kalan.join(', ')}`);
}

// ── 3. yayın ──
async function yayinla(dosya) {
  await anahtar();
  if (!k.placeId) dur('Önce "hazirla" adımı çalışmalı.');
  const ham = fs.readFileSync(dosya);
  if (ham.length > 100 * 1024 * 1024) dur('Oyun dosyası 100 MB sınırını aşıyor.');
  const blob = () => new Blob([ham], { type: 'application/octet-stream' });
  let surum;
  try {
    const r = await islem(await istek('PATCH', `/assets/v1/assets/${k.placeId}`, {
      form: () => {
        const f = new FormData();
        f.set('request', JSON.stringify({ assetId: Number(k.placeId), assetType: 'Place', published: true }));
        f.set('fileContent', blob(), 'oyun.rbxl');
        return f;
      },
    }), 300);
    surum = r.revisionId;
  } catch (e) {
    uyar(`İlk yayın yolu olmadı (${e.message}); ikinci yol deneniyor.`);
    const r = await fetch(`${API}/universes/v1/${k.universeId}/places/${k.placeId}/versions?versionType=Published`, { method: 'POST', headers: { 'x-api-key': KEY, 'content-type': 'application/octet-stream' }, body: ham });
    const t = await r.text();
    if (!r.ok) dur(`Oyun yayınlanamadı: ${r.status} ${t.slice(0, 400)}`);
    surum = JSON.parse(t).versionNumber;
  }
  k.surum = surum;
  kaydet();
  say(`🚀 Oyun yayınlandı, sürüm ${surum} (${(ham.length / 1048576).toFixed(1)} MB).`);

  const b = oku(path.join(KOK, 'araclar/tanitim.json'), {});
  const yama = async (maske, ek) => {
    const y = await istek('PATCH', `/assets/v1/assets/${k.placeId}?updateMask=${encodeURIComponent(maske)}`, { form: () => { const f = new FormData(); f.set('request', JSON.stringify({ assetType: 'Place', assetId: String(k.placeId), ...ek })); return f; } });
    console.log(`  yama ${maske}: ${JSON.stringify(y).slice(0, 600)}`);
    return y;
  };
  const yazi = { displayName: b.ad, description: b.aciklama.join('\n') };
  await istege('Ad ve açıklama', async () => {
    try { await istek('PATCH', `/cloud/v2/universes/${k.universeId}/places/${k.placeId}?updateMask=displayName,description`, { json: yazi }); } catch (e) {
      if (e.durum !== 401 && e.durum !== 403) throw e;
      await yama('displayName,description', yazi); // universe.place izni yoksa asset izniyle
    }
    say('📝 Ad ve açıklama yazıldı.');
  }, 'universe.place (write)');
  await istege('Sunucu kişi sayısı', () => istek('PATCH', `/cloud/v2/universes/${k.universeId}/places/${k.placeId}?updateMask=serverSize`, { json: { serverSize: b.kisi } }), 'universe.place (write)');
  await istege('Cihaz ayarları', () => istek('PATCH', `/cloud/v2/universes/${k.universeId}?updateMask=desktopEnabled,mobileEnabled,tabletEnabled,consoleEnabled,vrEnabled`, { json: { desktopEnabled: true, mobileEnabled: true, tabletEnabled: true, consoleEnabled: false, vrEnabled: false } }), 'universe (write)');
  const ikon = k.varliklar['gorsel/ikon.png'];
  if (ikon && k.ikon !== ikon.id && (await istege('Oyun simgesi', () => yama('icon', { icon: `assets/${ikon.id}` }), 'asset (write)'))) k.ikon = ikon.id;
  const resim = Object.entries(b.gorseller).filter(([d]) => k.varliklar[d]).map(([d, altText]) => ({ asset: `assets/${k.varliklar[d].id}`, altText }));
  const iz = resim.map((r) => r.asset).join(' ');
  if (resim.length && k.kapak !== iz && (await istege('Kapak ve tanıtım görselleri', () => yama('previews', { previews: resim }), 'asset (write)'))) k.kapak = iz;
  kaydet();
}

// ── 4. Roblox motorunda duman testi ──
async function dene() {
  await anahtar();
  const yol = `/cloud/v2/universes/${k.universeId}/places/${k.placeId}` + (k.surum ? `/versions/${k.surum}` : '') + '/luau-execution-session-tasks';
  const g = await istege('Motor denemesi', () => istek('POST', yol, { json: { script: fs.readFileSync(path.join(KOK, 'test/duman.luau'), 'utf8'), timeout: '290s' } }), 'universe.place.luau-execution-session (read, write)');
  if (!g) return;
  let s = g;
  for (let t = 0; !['COMPLETE', 'FAILED', 'CANCELLED'].includes(s.state) && t < 420; t += 5) { await bekle(5); s = await istek('GET', '/cloud/v2/' + g.path); }
  const gunluk = await istek('GET', `/cloud/v2/${g.path}/logs?maxPageSize=10000`).catch(() => ({}));
  const satir = (gunluk.luauExecutionSessionTaskLogs || []).flatMap((x) => x.messages || []);
  console.log('── motor günlüğü ──\n' + satir.slice(-150).join('\n'));
  if (s.state !== 'COMPLETE') dur(`Motor denemesi tamamlanmadı (${s.state}): ${s.error?.message || ''}`);
  const r = s.output?.results?.[0] || {};
  say(`🧪 Roblox motoru: dünya ${Number(r.kurulus).toFixed(1)} sn'de kuruldu, ${r.parca} parça, ${r.zemin}/${r.yer} yerin zemini tamam, ${r.canli} canlı, bellek ${Math.round(r.bellek)} MB, sorun ${r.sorun?.length ?? '?'}.`);
  if (r.sorun?.length) dur('Motor denemesinde sorun çıktı, oyun herkese açılmadı:\n' + r.sorun.map((x) => '- ' + x).join('\n'));
}

// ── 5. herkese açma ──
async function ac() {
  await anahtar();
  const o = await istege('Herkese açma', () => istek('POST', `/legacy-develop/v1/universes/${k.universeId}/activate`), 'legacy-universe (manage)');
  await istege('Eski sunucuların yenilenmesi', () => istek('POST', `/cloud/v2/universes/${k.universeId}:restartServers`, { json: {} }), 'universe (write)');
  const u = await istege('Durum sorgusu', () => istek('GET', `/cloud/v2/universes/${k.universeId}`), 'universe (read)');
  const v = await istege('Sayfa denetimi', () => istek('GET', `/assets/v1/assets/${k.placeId}?readMask=${encodeURIComponent('description,displayName,icon,previews')}`), 'asset (read)');
  if (v) console.log('  sayfa: ' + JSON.stringify(v).slice(0, 1800));
  if (u) say(`📄 Roblox'taki ad: ${u.displayName} · görünürlük: ${u.visibility}`);
  if (u?.visibility === 'PUBLIC') say(`🌍 Oyun herkese açık: https://www.roblox.com/games/${k.placeId}`);
  else uyar(`Oyun yayında ama şimdilik yalnız sen oynayabilirsin${o ? '' : ' (Roblox açma isteğini kabul etmedi)'}. Herkese açmak için REHBER.md 4. adımdaki yaş denetimi ve içerik sorusunu tamamla: https://create.roblox.com/dashboard/creations/experiences/${k.universeId}/overview`);
}

const [, , komut, ek] = process.argv;
const ISLER = { hazirla, varliklar, yayinla: () => yayinla(ek), dene, ac, varlikYaz: async () => varlikYaz() };
if (!ISLER[komut]) dur('Komut: hazirla | varliklar | yayinla <dosya> | dene | ac');
ISLER[komut]().catch((e) => dur(e.message));
