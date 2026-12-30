-- Sunucu ve istemci aynı motorda: menüden oyuna girer, bütün panelleri açar, arayüzü JSON'a döker
-- lune run istemci <oyun.rbxl> <çıktı klasörü> [genişlik] [yükseklik] [dokunmatik|fare] [yedek|tam] [bölüm]
-- bölüm: arayuz (varsayılan) · sinif:<ad> · dev:<ad> · dunya · afet
local M = require("./motor")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")
local rbx = M.rbx
local game, workspace = M.game, M.workspace
local V = rbx.Vector3.new
local CIK = M.args[2]
local W, Hh, GIRDI = tonumber(M.args[3]) or 844, tonumber(M.args[4]) or 390, M.args[5] or "dokunmatik"
local Yer = require("./yerlesim")(M, W, Hh)
M.ozellik("UserInputService", "PreferredInput", function()
	return if GIRDI == "fare" then rbx.Enum.PreferredInput.KeyboardAndMouse else rbx.Enum.PreferredInput.Touch
end)
local RSt = game:GetService("ReplicatedStorage")
local src = game:GetService("ServerScriptService"):FindFirstChild("Sunucu")
M.D = M.gerek.sunucu(RSt.Ortak.Dunya)
M.gerek.sunucu(src.Arazi).parca = function() end
M.taraf = "sunucu"
M.calistir(src.Basla, "sunucu")
for _ = 1, 400 do
	M.kare(1 / 30)
	if workspace:GetAttribute("Bitti") then
		break
	end
end
print("dünya hazır", workspace:GetAttribute("Bitti"))
local S = M.gerek.sunucu(src.Oyun)
local U = S.Oyuncular
local p = M.oyuncuEkle()
M.at(M.olay(game:GetService("Players"), "PlayerAdded"), p)
M.ilerle(0.3)
-- istemci
local ist = game:GetService("StarterPlayer").StarterPlayerScripts.Istemci
M.taraf = "istemci"
local vr = M.gerek.istemci(RSt.Ortak.Veri.Varlik)
if M.args[6] ~= "yedek" then
	vr.esya = { "esya1", "esya2", "esya3", "esya4" }
	vr.yetenek, vr.dugme, vr.harita, vr.logo = "yetenek", "dugme", "harita", "logo"
end
M.calistir(ist.Basla, "istemci")
M.ilerle(1)
local I = M.gerek.istemci(ist.Ist)
local say, sorun = 0, 0
local function cek(ad)
	say += 1
	sorun += Yer.denetle(ad)
	if CIK and CIK ~= "-" then
		fs.writeFile(`{CIK}/{ad}.json`, serde.encode("json", { w = W, h = Hh, g = Yer.dok() }))
	end
end
cek("menu_bos")
local h = I.hesap
assert(h, "hesap gelmedi")
-- yuva dolu görünümü
I.hesap = { yuva = { { cls = "golge", lv = 14, dev = 3, gece = 9 }, { cls = "bilge", lv = 3, dev = 0, gece = 1 }, false }, son = 1, kayit = true }
I.yay("hesap", I.hesap)
M.ilerle(0.2)
cek("menu_dolu")
I.hesap = h
I.yay("hesap", h)
local function dugme(yazi)
	local pg = p.PlayerGui
	for _, q in pg:GetDescendants() do
		if q:IsA("TextLabel") or q:IsA("TextButton") then
			if q.Text == yazi then
				local b = q
				while b and not b:IsA("GuiButton") do
					b = b.Parent
				end
				if b then
					M.at(M.olay(b, "Activated"))
					return true
				end
			end
		end
	end
	print("düğme yok:", yazi)
	return false
end
dugme("Yeni kahraman")
M.ilerle(1)
cek("sinif")
local BOLUM = (M.args[7] or "arayuz"):split(":")
if BOLUM[1] == "sinif" then
	I.iste("basla", 1, BOLUM[2])
else
	dugme("Maceraya başla")
end
M.ilerle(6)
assert(I.oyunda, "oyuna girilemedi")
local oy = S.oyuncular[p]
print("oyunda", oy.c.cls, oy.c.lv)
cek("oyun_ilk")
if BOLUM[1] ~= "arayuz" then
	require("./savas")(M, { S = S, U = U, oy = oy, I = I, src = src, ist = ist, RSt = RSt, tur = BOLUM[1], ne = BOLUM[2] })
	local n = 0
	for k in M.hatalar do
		n += 1
	end
	for _ in M.uyarilar do
		n += 1
	end
	print(`BÖLÜM {M.args[7]}, HATA {n}`)
	if n > 0 then
		process.exit(1)
	end
	return
end
-- karakteri doldur
oy.c.lv, oy.c.coin, oy.c.sp = 12, 4860, 5
S.tazele = S.tazele or U.tazele
U.tazele(oy)
local ver = { log = 64, planks = 80, cobble = 120, stone = 40, stick = 30, ironbar = 22, coal = 18, wool = 12, p_heal = 6, stew = 4, gem = 5, torch = 20 }
for k, n in ver do
	if S.Esyalar[k] then
		S.ver(oy, k, n)
	else
		print("eşya yok", k)
	end
end
for _, k in { "helm", "chest", "legs", "boots", "off" } do
	for a, e in S.Esyalar do
		if e.slot == k and (e.tier or 0) == 2 then
			oy.c.eq[k] = { k = a, n = 1, u = 2 }
			break
		end
	end
end
U.zirh(oy)
oy.c.quests.m1 = { s = 1, p = { 6, 1 } }
oy.c.quests.kb1 = { s = 0, p = { 2 }, b = { true, true, false, false, false } }
oy.c.track = "kb1"
oy.c.seen.koy_col, oy.c.seen.arena_moon, oy.c.seen.koy_orman = true, true, true
oy.c.bosses.volkarth = 1
oy.c.moons.buz = 1
oy.c.drake = 2
oy.kirli = true
S.yolla(oy, "aldi", "ironbar", 3)
S.soyle(oy, "Usta Tezgâhı kuruldu", "#8df0a0")
M.ilerle(1)
cek("oyun")
local P = M.gerek.istemci(ist.Arayuz.Paneller)
for _, q in { { "canta" }, { "uretim" }, { "guclendir" }, { "gorev" }, { "karakter" }, { "harita" }, { "menu" }, { "konus", "korana" }, { "konus", "barkin" }, { "dukkan", "pirpir" } } do
	P.kapat()
	M.ilerle(0.2)
	local ok, e = pcall(P.ac, q[1], q[2])
	if not ok then
		print("panel hatası", q[1], e)
	end
	M.ilerle(0.4)
	cek("p_" .. q[1] .. (if q[2] then "_" .. q[2] else ""))
	if q[1] == "karakter" then
		for _, s in { "Yetenekler", "Devler", "Aylar", "Ejder" } do
			dugme(s)
			M.ilerle(0.2)
			cek("p_karakter_" .. s)
		end
		dugme("Özellikler")
	elseif q[1] == "menu" then
		for _, s in { "Nasıl oynanır", "En iyiler" } do
			dugme(s)
			M.ilerle(0.4)
			cek("p_menu_" .. (if s == "En iyiler" then "eniyi" else "yardim"))
		end
	elseif q[1] == "gorev" then
		for _, s in { "Alınabilir", "Biten" } do
			dugme(s)
			M.ilerle(0.2)
			cek("p_gorev_" .. s)
		end
	elseif q[1] == "uretim" then
		for _, s in I.Tarifler.Kategori do
			dugme(s[2])
			M.ilerle(0.1)
		end
		cek("p_uretim_son")
	elseif q[1] == "dukkan" then
		dugme("Sat")
		M.ilerle(0.2)
		cek("p_dukkan_sat")
	end
end
P.kapat()
M.ilerle(0.3)
-- olay iletileri
I.yay("bayrak", "Buz Ayı doğuyor", "Bu gece dünya donuyor, sıcak tut", "#9adfff", 4)
I.yay("devgeldi", "Volkarth", "Kor Ejderi", "Dağ uyandı.", "Kızaran yerden çekil", "#ff6a36", 1)
M.ilerle(0.4)
cek("bayrak")
T0 = nil
-- düşmanlar ve dev: gerçek dövüş akışı
local Dev = M.gerek.sunucu(src.Dev)
oy.tanri = true
local Ist = RSt.Ag.Istek
print("canlandırma: yaratık ve dev")
for i = 1, 6 do
	M.gerek.sunucu(src.Yaratik).dogur(({ "curuk", "agci", "kemikokcu", "fitil", "kandil", "buzagci" })[i], oy.hrp.Position + V(10 + i * 3, 0, 8), 4)
end
M.ilerle(3)
cek("dovus")
local Ktr = M.gerek.istemci(ist.Kontrol)
for i = 1, 8 do
	pcall(Ktr.basla)
	M.ilerle(0.2)
	pcall(Ktr.birak)
	M.ilerle(0.3)
end
Ktr.kilitle()
for no = 1, 4 do
	Ktr.yetenek(no)
	M.ilerle(1)
end
Ktr.kac()
Ktr.blok(true)
M.ilerle(0.5)
Ktr.blok(false)
print("canlı", #workspace.Canlilar:GetChildren())
-- ölüm
oy.tanri = false
S.oyOldu(oy, nil)
M.ilerle(1)
cek("olum")
M.ilerle(7)
print("yeniden doğdu", not I.oldu, oy.hum and oy.hum.Health)
cek("son")
local n = 0
for k, v in M.hatalar do
	n += 1
end
for _ in M.uyarilar do
	n += 1
end
print(`EKRAN {say}, ARAYÜZ SORUNU {sorun}, HATA {n}`)
if n + sorun > 0 then
	process.exit(1)
end
