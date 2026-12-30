// Yayın hattının denemesi: Roblox'un belgelerdeki yanıtlarını taklit eden yerel sunucu.  node test/yayin.mjs
import http from 'node:http'; import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path';
import { spawn } from 'node:child_process'; import { fileURLToPath } from 'node:url'; import assert from 'node:assert/strict';
const KOK = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const TAM = [['universe', ['read', 'write', 'publish']], ['universe.place', ['read', 'write']], ['universe-places', ['write']], ['asset', ['read', 'write']], ['legacy-universe', ['manage']], ['universe.place.luau-execution-session', ['read', 'write']]].map(([name, operations]) => ({ name, operations }));
let durum;
const sifirla = (ek = {}) => { durum = { istek: [], op: 0, id: 1000, ses: 0, sesSinir: 99, gecerli: true, izin: TAM, ilkYayin: true, acik: false, sorun: [], kesik: 0, ...ek }; };
const srv = http.createServer(async (q, s) => {
  const p = []; for await (const c of q) p.push(c);
  const g = Buffer.concat(p), metin = g.toString('latin1'), u = q.url.split('?')[0], j = (k, v) => { s.writeHead(k, { 'content-type': 'application/json' }); s.end(JSON.stringify(v)); };
  durum.istek.push(`${q.method} ${q.url}`);
  if (u === '/api-keys/v1/introspect') return durum.gecerli ? j(200, { name: 'x', authorizedUserId: 77, scopes: durum.izin, enabled: true, expired: false }) : j(401, { message: 'Invalid API Key' });
  assert.equal(q.headers['x-api-key'], 'gizli-anahtar');
  if (u === '/universes/v1/universes/create') { assert.deepEqual(JSON.parse(metin), { templatePlaceId: 95206881, isPublish: false }); return j(200, { universeId: 5551, rootPlaceId: 8881 }); }
  if (u === '/assets/v1/assets' && q.method === 'POST') {
    const r = JSON.parse(metin.match(/name="request"\r\n\r\n([\s\S]*?)\r\n--/)[1]);
    assert.equal(r.creationContext.creator.userId, '77'); assert.match(metin, /name="fileContent"; filename=/);
    if (r.assetType === 'Audio' && ++durum.ses > durum.sesSinir) return j(429 - 29, { message: 'audio quota exceeded' });
    if (durum.kesik-- > 0) return j(503, { message: 'geçici' });
    return j(200, { path: `operations/op${++durum.op}`, operationId: `op${durum.op}`, done: false });
  }
  if (u.startsWith('/assets/v1/operations/')) return j(200, { path: u.slice(11), done: true, response: { assetId: String(++durum.id), path: `assets/${durum.id}`, revisionId: '7' } });
  if (u === '/assets/v1/assets/8881' && q.method === 'PATCH') {
    if (/updateMask/.test(q.url)) { durum[decodeURIComponent(q.url.split('=')[1])] = JSON.parse(metin.match(/name="request"\r\n\r\n([\s\S]*?)\r\n--/)[1]); return j(200, { path: 'operations/x', done: true }); }
    if (!durum.ilkYayin) return j(403, { message: 'yok' });
    const r = JSON.parse(metin.match(/name="request"\r\n\r\n([\s\S]*?)\r\n--/)[1]); assert.deepEqual(r, { assetId: 8881, assetType: 'Place', published: true });
    return j(200, { path: 'operations/yayin' });
  }
  if (u === '/universes/v1/5551/places/8881/versions') return j(200, { versionNumber: 9 });
  if (u === '/cloud/v2/universes/5551/places/8881' && q.method === 'PATCH') { if (durum.yerYok) return j(403, { message: 'Scope not authorized.' }); Object.assign(durum, JSON.parse(metin)); return j(200, {}); }
  if (u === '/cloud/v2/universes/5551') return j(200, { visibility: durum.acik ? 'PUBLIC' : 'PRIVATE' });
  if (u.endsWith('/luau-execution-session-tasks')) { assert.match(u, /versions\/\d+\//); return j(200, { path: 'universes/5551/places/8881/versions/7/luau-execution-sessions/a/tasks/b', state: 'QUEUED' }); }
  if (u.endsWith('/tasks/b')) return j(200, { path: 'x', state: 'COMPLETE', output: { results: [{ kurulus: 21.4, parca: 75000, zemin: 31, yer: 31, canli: 12, bellek: 900, sorun: durum.sorun }] } });
  if (u.endsWith('/tasks/b/logs')) return j(200, { luauExecutionSessionTaskLogs: [{ messages: ['[duman] tamam'] }] });
  if (u.endsWith('/activate')) { if (durum.acilmaz) return j(403, { errors: [{ code: 3 }] }); durum.acik = true; return j(200, {}); }
  if (u.endsWith(':restartServers')) return j(200, {});
  j(404, { message: 'bilinmeyen ' + q.url });
}).listen(0);
await new Promise((r) => srv.on('listening', r));
const D = fs.mkdtempSync(path.join(os.tmpdir(), 'yayin-'));
const kur = () => { fs.rmSync(D, { recursive: true, force: true }); for (const k of ['araclar', 'gorsel', 'ses', 'test']) fs.cpSync(path.join(KOK, k), path.join(D, k), { recursive: true }); fs.mkdirSync(path.join(D, 'src/shared/Veri'), { recursive: true }); fs.writeFileSync(path.join(D, 'oyun.rbxl'), 'sahte'); };
const cal = (args, key = 'gizli-anahtar') => new Promise((r) => {
  const c = spawn('node', [path.join(D, 'araclar/yayinla.mjs'), ...args], { env: { PATH: process.env.PATH, ROBLOX_API_KEY: key, ROBLOX_API_TABAN: `http://127.0.0.1:${srv.address().port}`, YAYIN_BEKLEME: '0.002' } });
  let o = ''; c.stdout.on('data', (x) => (o += x)); c.stderr.on('data', (x) => (o += x)); c.on('close', (kod) => { assert(!o.includes('gizli-anahtar'), 'anahtar günlüğe sızdı'); r({ kod, o }); });
});
const oku = (p) => JSON.parse(fs.readFileSync(path.join(D, p), 'utf8'));
let n = 0; const sina = async (ad, f) => { await f(); n++; console.log('✓', ad); };

await sina('anahtar yoksa ve yanlışsa anlaşılır biçimde durur', async () => {
  kur(); sifirla(); let r = await cal(['hazirla'], ''); assert.equal(r.kod, 1); assert.match(r.o, /ROBLOX_API_KEY adlı GitHub Secret bulunamadı/);
  sifirla({ gecerli: false }); r = await cal(['hazirla']); assert.equal(r.kod, 1); assert.match(r.o, /tanımadı/);
  sifirla({ izin: TAM.filter((x) => x.name !== 'universe') }); r = await cal(['hazirla']); assert.equal(r.kod, 1); assert.match(r.o, /"universe" için write, publish/);
});
await sina('oyun bir kez oluşturulur', async () => {
  kur(); sifirla(); let r = await cal(['hazirla']); assert.equal(r.kod, 0, r.o); assert.equal(oku('roblox.json').placeId, 8881);
  r = await cal(['hazirla']); assert.equal(r.kod, 0); assert.equal(durum.istek.filter((x) => x.includes('create')).length, 1);
});
await sina('varlıklar bir kez yüklenir, Varlik.json dolar', async () => {
  let r = await cal(['varliklar']); assert.equal(r.kod, 0, r.o); const v = oku('src/shared/Veri/Varlik.json');
  assert.equal(v.esya.length, 4); assert.match(v.logo, /^rbxassetid:\/\/\d+$/); assert.deepEqual(Object.keys(v.ses), ['efekt', 'muzik1', 'muzik2', 'muzik3', 'muzik4']);
  const once = durum.op; r = await cal(['varliklar']); assert.equal(durum.op, once); assert.match(r.o, /0 yeni yükleme/);
});
await sina('yayın, ad, açıklama, simge ve kapak', async () => {
  let r = await cal(['yayinla', path.join(D, 'oyun.rbxl')]); assert.equal(r.kod, 0, r.o); assert.match(r.o, /sürüm 7/);
  const v = oku('roblox.json'); assert.equal(durum.icon.icon, 'assets/' + v.varliklar['gorsel/ikon.png'].id); assert.equal(durum.previews.previews[0].asset, 'assets/' + v.varliklar['gorsel/kapak.jpg'].id); assert.equal(durum.previews.previews.length, 6);
  assert.match(durum.displayName, /DraBornSurvival/); assert(durum.displayName.length <= 50 && durum.description.length <= 1000); assert.equal(durum.serverSize, 12); assert(!r.o.includes('⚠️'), r.o);
});
await sina('motor denemesi ve herkese açma', async () => {
  let r = await cal(['dene']); assert.equal(r.kod, 0, r.o); assert.match(r.o, /21\.4 sn/); r = await cal(['ac']); assert.equal(r.kod, 0); assert.match(r.o, /herkese açık/);
  durum.sorun = ['bozuk']; r = await cal(['dene']); assert.equal(r.kod, 1); assert.match(r.o, /- bozuk/);
  durum.acik = false; durum.acilmaz = true; r = await cal(['ac']); assert.equal(r.kod, 0); assert.match(r.o, /yalnız sen oynayabilirsin/);
});
await sina('ses sınırı dolunca oyun yine yayınlanır, eksikler sonra tamamlanır', async () => {
  kur(); sifirla({ sesSinir: 2 }); await cal(['hazirla']); let r = await cal(['varliklar']); assert.equal(r.kod, 0, r.o); assert.match(r.o, /muzik2\.ogg, ses\/muzik3\.ogg, ses\/muzik4\.ogg/);
  assert.deepEqual(Object.keys(oku('src/shared/Veri/Varlik.json').ses), ['efekt', 'muzik1']); assert.equal(durum.ses, 3);
  durum.sesSinir = 99; r = await cal(['varliklar']); assert.equal(Object.keys(oku('src/shared/Veri/Varlik.json').ses).length, 5);
});
await sina('ilk yayın yolu kapalıysa ikinci yol', async () => {
  durum.ilkYayin = false; const r = await cal(['yayinla', path.join(D, 'oyun.rbxl')]); assert.equal(r.kod, 0, r.o); assert.match(r.o, /sürüm 9/);
});
await sina('universe.place izni yoksa ad ve açıklama asset izniyle yazılır', async () => {
  durum.yerYok = true; const r = await cal(['yayinla', path.join(D, 'oyun.rbxl')]); assert.equal(r.kod, 0, r.o); assert.match(r.o, /Ad ve açıklama yazıldı/);
  const y = durum['displayName,description']; assert.match(y.displayName, /DraBornSurvival/); assert.ok(y.description.length > 300 && y.description.length <= 1000);
});
fs.rmSync(D, { recursive: true, force: true }); srv.close(); console.log(`SONUÇ: ${n} deneme geçti`);
