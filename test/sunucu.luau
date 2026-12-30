-- Sunucu denemesi: dünya kurulur, bir oyuncu girer, dövüşür, üretir, görev yapar, bütün devleri çağırır
local M = require("./motor")
local rbx = M.rbx
local game, workspace = M.game, M.workspace
local V, C = rbx.Vector3.new, rbx.CFrame.new
local t0 = M.gercek()
local SSS = game:GetService("ServerScriptService")
local src = SSS:FindFirstChild("Sunucu")
M.D = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Dunya)
if M.args[2] ~= "arazi" then -- hızlı deneme: voksel hesabını atla (arazi.luau ayrıca dener)
	M.gerek.sunucu(src.Arazi).parca = function() end
end
M.calistir(src.Basla, "sunucu")
for _ = 1, 400 do
	M.kare(1 / 30)
	if workspace:GetAttribute("Bitti") then
		break
	end
end
print(`dünya: {math.floor(M.gercek() - t0)} sn, parça: {#workspace:GetDescendants()}, voksel: {(M.voksel or 0) // 1000}k, bitti: {workspace:GetAttribute("Bitti")}`)
for _, f in workspace:GetChildren() do
	print("  ", f.Name, #f:GetDescendants())
end
local S = M.gerek.sunucu(src.Oyun)
M.ilerle(1)
local sy = {}
for _, m in workspace.Yapilar:GetChildren() do
	sy[m.Name] = (sy[m.Name] or 0) + #m:GetDescendants()
end
local dz = {}
for k, v in sy do
	table.insert(dz, k .. "=" .. v)
end
table.sort(dz)
print("yapılar:", table.concat(dz, " "))
local U = S.Oyuncular
local p = M.oyuncuEkle()
M.at(M.olay(game:GetService("Players"), "PlayerAdded"), p)
M.ilerle(0.5)
local Istek = game:GetService("ReplicatedStorage").Ag.Istek
Istek:FireServer("hazir")
M.ilerle(0.3)
Istek:FireServer("basla", 1, "sovalye")
M.ilerle(3)
local oy = S.oyuncular[p]
assert(oy, "oyuncu giremedi")
print("oyuncu:", oy.c.cls, "sv", oy.c.lv, "can", oy.hum.Health, "yer", tostring(oy.hrp.Position))
local function iste(...)
	Istek:FireServer(...)
	M.ilerle(0.2)
end
local function isinla(...)
	M.task.spawn(U.isinla, ...)
	M.ilerle(0.2)
end
local function bak(k, ...)
	print("•", k, ...)
end
-- eşya ve üretim
S.ver(oy, "log", 40)
S.ver(oy, "stick", 40)
S.ver(oy, "cobble", 60)
S.ver(oy, "stone", 60)
local T = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Veri.Tarifler)
local say = 0
for i, r in T.Liste do
	iste("uret", i, 1)
	say += 1
end
bak("üretim denendi", say)
-- her eşyanın elde görünümü ve kullanımı
oy.tanri = true
local n = 0
for k, e in S.Esyalar do
	oy.c.inv[1] = { k = k, n = 3, u = 0 }
	oy.kirli = true
	oy.c.hot = 1
	U.eldeki(oy)
	if e.type ~= "call" then
		iste("kullan", 1)
	end
	if e.type == "armor" then
		oy.c.eq[e.slot] = { k = k, n = 1, u = 0 }
		U.zirh(oy)
	end
	n += 1
end
bak("eşyalar", n)
-- yerleştirme
oy.c.inv[1] = { k = "planks", n = 40, u = 0 }
isinla(oy, V(300, M.D.yukseklik(300, 300) + 4, 300))
M.ilerle(0.5)
local q = oy.hrp.Position
local bx, by, bz = math.floor(q.X / 4), math.floor(q.Y / 4), math.floor(q.Z / 4)
for i = 2, 5 do
	iste("yerlestir", bx + i, by, bz, 0)
end
for i, k in { "chest", "bed", "door", "workbench", "furnace", "anvil", "campfire", "torch" } do
	oy.c.inv[1] = { k = k, n = 2, u = 0 }
	iste("yerlestir", bx - 3, by, bz + i * 1 - 4, i % 4)
end
bak("yapı", oy.yapiN)
local PPS = game:GetService("ProximityPromptService")
local yapilar = workspace.Yapilar
local ist = 0
for _, m in yapilar:GetChildren() do
	if m:GetAttribute("Blok") then
		local pr = m:FindFirstChildWhichIsA("ProximityPrompt", true)
		if pr then
			M.at(M.olay(PPS, "PromptTriggered"), pr, p)
			M.at(M.olay(PPS, "PromptTriggered"), pr, p)
			M.ilerle(0.1)
			ist += 1
		end
	end
end
bak("istem", ist)
bak("kayıt dizgesi", #S.Insa.yaz(oy))
local BOLUM = M.args[2] or "hepsi"
local function var(b)
	return BOLUM == "hepsi" or BOLUM == b
end
-- dövüş: her yaratık, her silah, her yetenek
if var("dovus") then
local Can = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Veri.Canavarlar)
local Sin = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Veri.Siniflar)
oy.tanri = true
oy.c.lv = 30
oy.d = S.K.turet(oy.c)
for k in Can do
	local e = S.Yaratik.dogur(k, oy.hrp.Position + V(14, 0, 0), 6)
	M.ilerle(5)
	iste("vur", e.p, e.id)
	if not e.oldu then
		S.canliVur(e, 1e6, { oy = oy })
	end
	M.ilerle(0.4)
end
bak("yaratık türü denendi")
for _, sk in { "sword_iron", "dagger_iron", "hammer_iron", "spear_iron", "bow_iron", "staff_iron", "axe_iron", "pickaxe_iron", "shovel_iron", "bomb", "torch" } do
	if S.Esyalar[sk] then
		oy.c.inv[1] = { k = sk, n = 5, u = 0 }
		S.ver(oy, "arrow", 20)
		for i = 1, 4 do
			local e = S.Yaratik.dogur("curuk", oy.hrp.Position + V(6, 0, 0), 3)
			iste("ger")
			iste("vur", e.p + V(0, 3, 0), e.id)
			iste("kullan", 1)
			M.ilerle(0.8)
		end
	else
		print("  eşya yok:", sk)
	end
end
bak("silahlar")
for _, c in Sin.Liste do
	oy.c.cls = c.key
	for i = 1, #c.skills do
		oy.c.mp = 999
		oy.cd = {}
		local e = S.Yaratik.dogur("bekci", oy.hrp.Position + V(12, 0, 0), 9)
		iste("yetenek", i, e.p, e.id)
		M.ilerle(2)
		S.canliVur(e, 1e6, { oy = oy })
	end
end
M.ilerle(6)
bak("24 yetenek")
iste("blok", true)
iste("blok", false)
iste("kac")
-- doğa
local yakin = 0
for _, d in S.Doga.liste or {} do
	yakin += 1
end
bak("doğa", yakin)
end
-- görevler
if var("gorev") then
local Gor = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Veri.Gorevler)
local Yap = M.gerek.sunucu(src.Yapilar)
local gorevN, teslim = 0, 0
for tur = 1, 60 do
	local l = S.K.gorevListe(oy.c)
	if #l == 0 then
		for k in M.D.yer do
			oy.c.seen[k] = true
		end
		l = S.K.gorevListe(oy.c)
		if #l == 0 then
			break
		end
	end
	for _, g in l do
		local y = Yap.npcYer[g.npc]
		if not y then
			error("köylü yeri yok: " .. g.npc)
		end
		isinla(oy, y.Position + V(4, 4, 0))
		S.Gorev.konus(oy, g.npc)
		M.ilerle(0.1)
		iste("gorevAl", g.id)
		gorevN += 1
		local s = oy.c.quests[g.id]
		if not s then
			print("  alınamadı", g.id)
			continue
		end
		for i, h in g.goal do
			if h.t == "have" then
				local k = h.k
				if k:sub(1, 1) == "#" or k:sub(1, 1) == "~" then
					for q in S.Esyalar do
						if S.K.eslesir(q, k) then
							k = q
							break
						end
					end
				end
				S.ver(oy, k, h.n)
			elseif h.t == "bul" then
				local B = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Bul)
				for j, p2 in B.bul(g, h.n) do
					oy.kar:PivotTo(C(p2 + V(0, 3, 0)))
					iste("bulundu", g.id, j)
				end
			elseif h.t == "yaris" then
				local B = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Bul)
				M.ilerle(2)
				for _, p2 in B.kapilar(h.k, h.n) do
					oy.kar:PivotTo(C(p2 + V(0, 3, 0)))
					M.ilerle(0.3)
				end
			elseif h.t == "savun" then
				M.ilerle(14)
				for _ = 1, 40 do
					for _, e in S.canlilar do
						if e.akinK then
							S.canliVur(e, 1e6, { oy = oy })
						end
					end
					M.ilerle(1)
					if s.p[i] >= h.n then
						break
					end
				end
			else
				S.gorevIlerlet(oy, h.t, h.k and h.k:gsub("^~", "sword") or nil, h.n)
			end
			if s.p[i] < h.n then
				print("  hedef dolmadı", g.id, h.t, h.k, s.p[i], h.n)
				s.p[i] = h.n
			end
		end
		isinla(oy, y.Position + V(4, 4, 0))
		M.ilerle(0.2)
		iste("gorevTeslim", g.id)
		if s.s == 2 then
			teslim += 1
		else
			print("  teslim olmadı", g.id, s.s)
			s.s = 2
		end
		oy.c.inv = table.create(40, false)
	end
end
bak("görev", gorevN, "teslim", teslim, "/", #Gor)
-- tren
local gar = nil
for i = 1, 400 do
	local s, _, dur = M.D.hat.tren(S.zaman())
	if dur then
		local c = M.D.hat.arac(s, S.Gorev.VAGON[2], 9)
		oy.kar:PivotTo(c * C(8, 0, 0))
		iste("bin")
		gar = dur
		break
	end
	M.ilerle(0.5)
end
bak("tren", gar, oy.tren ~= nil)
if oy.tren then
	for i = 1, 200 do
		if not oy.tren or oy.tren.dur ~= gar then
			break
		end
		local s = M.D.hat.tren(S.zaman())
		oy.kar:PivotTo(M.D.hat.arac(s, S.Gorev.VAGON[2], 9))
		M.ilerle(0.4)
	end
	bak("sonraki durak", oy.tren and oy.tren.dur)
	iste("in_")
end
end
-- devler
if var("dev") or var("ay") then
oy.tanri = true
oy.c.lv = 30
oy.d = S.K.turet(oy.c)
S.eglence = true
local Dv = M.gerek.sunucu(game:GetService("ReplicatedStorage").Ortak.Veri.Devler)
local function dev(k, ay)
	for _, e in S.canlilar do
		S.Yaratik.sil(e)
	end
	local s = M.D.yer[S.Dev.ARENA[k] or ""]
	local yer = if s then V(s.x, s.y, s.z) else V(500, M.D.yukseklik(500, 300), 300)
	oy.kar:PivotTo(C(yer + V(20, 4, 0)))
	local b = S.Dev.dogur(k, yer, nil, ay)
	M.ilerle(5, 1 / 20)
	local A = S.Dev.A[k]
	for ad, f in A do
		if ad == "sal" and not ay then
			continue
		end
		b.act = nil
		b.sersem = nil
		b.gizli = false
		oy.kar:PivotTo(C(b.p + V(rbx.Vector3.new(1, 0, 0).X * (b.r + 14), 3, 6)))
		for ev = 1, 2 do
			b.evre = ev
			b.act = nil
			f(b)
			M.ilerle(3.5, 1 / 20)
			S.canliVur(b, 50, { oy = oy })
			M.ilerle(3.5, 1 / 20)
		end
	end
	-- serbest dövüş
	b.evre = 1
	for i = 1, 12 do
		S.canliVur(b, b.max * 0.09, { oy = oy })
		M.ilerle(2, 1 / 20)
		if b.oldu then
			break
		end
	end
	for i = 1, 40 do
		if b.oldu then
			break
		end
		S.canliVur(b, b.max, { oy = oy })
		M.ilerle(1, 1 / 20)
	end
	M.ilerle(6, 1 / 20)
	bak("dev", k, ay and ay.ad or "", "öldü:", b.oldu == true)
end
for k in if var("dev") then Dv else {} do
	if k ~= "disliay" then
		dev(k)
	end
end
for _, ay in if var("ay") then S.Dev.Aylar else {} do
	dev("disliay", ay)
end
end
-- afetler
if var("afet") then
S.eglence = false
oy.tanri = false
for ad in S.H.OLAYAD do
	oy.hum.Health = oy.d.hp
	oy.kar:PivotTo(C(500, M.D.yukseklik(500, 300) + 3, 300))
	workspace:SetAttribute("AfetT", S.zaman())
	workspace:SetAttribute("AfetZorla", ad)
	M.ilerle(8)
end
workspace:SetAttribute("AfetZorla", "")
bak("afetler")
-- gece ve şafak
for i = 1, 3 do
	S.zamanAyarla(i, 0.64)
	M.ilerle(20)
	S.zamanAyarla(i, 0.953)
	M.ilerle(12)
end
local top = 0
for _ in S.canlilar do
	top += 1
end
bak("gece döngüsü, canlı:", top, "gece sayısı", oy.c.nights)
-- ölüm ve doğma
oy.hum.Health = 0
M.ilerle(8)
bak("yeniden doğdu", S.canli(oy))
end
-- hazine
local hz = 0
for _, m in yapilar:GetChildren() do
	if m:GetAttribute("Hazine") then
		hz += 1
		if hz < 4 then
			S.Gorev.hazine(oy, m:GetAttribute("Hazine"), m:GetPivot().Position)
		end
	end
end
bak("hazine sandığı", hz)
-- kayıt
U.kaydet(oy)
M.at(M.olay(game:GetService("Players"), "PlayerRemoving"), p)
M.ilerle(1)
U.bekleyen[p] = nil
M.at(M.olay(game:GetService("Players"), "PlayerAdded"), p)
M.ilerle(1)
Istek:FireServer("hazir")
M.ilerle(0.3)
Istek:FireServer("basla", 1)
M.ilerle(4)
local o2 = S.oyuncular[p]
bak("kayıttan döndü", o2 ~= nil and o2.c.lv, "yapı", o2 and o2.yapiN)
print("ağ:")
local l = {}
for k, v in M.sayac do
	table.insert(l, k .. "=" .. v)
end
table.sort(l)
print(table.concat(l, "  "))
local h = 0
for k, v in M.hatalar do
	h += 1
end
for k, v in M.uyarilar do
	h += 1
end
print(`SONUÇ: {h} farklı sorun, {math.floor(M.gercek() - t0)} sn`)
if h > 0 then
	require("@lune/process").exit(1)
end
