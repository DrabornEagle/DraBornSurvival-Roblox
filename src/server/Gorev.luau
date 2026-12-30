--!strict
-- Köylüler, konuşma, görev hedefleri, köy akını, yarış, tren yolculuğu, hazine sandıkları
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Ortak = RS:WaitForChild("Ortak")
local Veri = Ortak:WaitForChild("Veri")
local Koyluler = require(Veri:WaitForChild("Koyluler") :: ModuleScript) :: { any }
local P = require(Ortak:WaitForChild("Parca") :: ModuleScript) :: any
local N = require(Ortak:WaitForChild("Nesne") :: ModuleScript) :: any
local E = require(Ortak:WaitForChild("EsyaModel") :: ModuleScript) :: any
local Bul = require(Ortak:WaitForChild("Bul") :: ModuleScript) :: any
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local U = require(script.Parent:WaitForChild("Oyuncular") :: ModuleScript) :: any
local Y = require(script.Parent:WaitForChild("Yaratik") :: ModuleScript) :: any
local Yapilar = require(script.Parent:WaitForChild("Yapilar") :: ModuleScript) :: any
local Insa = require(script.Parent:WaitForChild("Insa") :: ModuleScript) :: any
local K, D, H, O, Arazi = S.K, S.D, S.H, S.O, S.Arazi
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local I = U.istek
local M = Enum.Material
local G = {}
S.Gorev = G
type Oy = any
local rnd: Random = S.rnd

-- ── görev akışı ──
S.gorevTazele = function(oy: Oy)
	for _, g in K.gorevTazele(oy.c) do
		S.yolla(oy, "gorevbitti", g.id)
		oy.kirli = true
	end
end
S.gorevIlerlet = function(oy: Oy, t: string, k: string?, n: number?)
	if K.gorevIlerlet(oy.c, t, k, n) then
		oy.kirli = true
		S.gorevTazele(oy)
	end
end
function I.gorevAl(oy: Oy, id: any)
	local g = type(id) == "string" and K.gorevHarita[id]
	if g and U.npcYakin(oy, g.npc) and K.gorevAl(oy.c, g) then
		S.yolla(oy, "gorevalindi", id)
		oy.kirli = true
		S.gorevTazele(oy)
		for _, h in g.goal do
			if h.t == "savun" then
				G.akin(oy, h.k)
			elseif h.t == "yaris" then
				S.sonra(1.5, function()
					G.yaris(oy, g, h)
				end)
			end
		end
	end
end
function I.gorevTeslim(oy: Oy, id: any)
	local g = type(id) == "string" and K.gorevHarita[id]
	if g and U.npcYakin(oy, g.npc) and K.gorevTeslim(oy.c, g) then
		S.yolla(oy, "gorevteslim", id)
		for _, e in g.items do
			S.yolla(oy, "aldi", e[1], e[2])
		end
		S.yolla(oy, "aldi", "coin", g.coin)
		S.xp(oy, g.xp)
		oy.kirli = true
		S.gorevTazele(oy)
	end
end
--- akını ya da yarışı yeniden başlat
function I.yeniden(oy: Oy, id: any)
	local g = type(id) == "string" and K.gorevHarita[id]
	local s = g and oy.c.quests[g.id]
	if not s or s.s ~= 0 or not U.npcYakin(oy, g.npc) then
		return
	end
	for _, h in g.goal do
		if h.t == "savun" then
			G.akin(oy, h.k)
		elseif h.t == "yaris" then
			G.yaris(oy, g, h)
		end
	end
end
function I.bulundu(oy: Oy, id: any, i: any)
	local g = type(id) == "string" and K.gorevHarita[id]
	local s = g and oy.c.quests[g.id]
	if not s or s.s ~= 0 or type(i) ~= "number" or not S.canli(oy) then
		return
	end
	for q, h in g.goal do
		if h.t == "bul" and s.p[q] < h.n then
			local p = Bul.bul(g, h.n)[i]
			s.b = s.b or table.create(h.n, false)
			if p and not s.b[i] and O.duzUzak(p, oy.hrp.Position) < 17 then
				s.b[i] = true
				s.p[q] += 1
				S.fx(p + V(0, 2, 0), "topladi", "#ffe9a8")
				oy.kirli = true
				S.gorevTazele(oy)
			end
			return
		end
	end
end

-- ── köy akını ──
local akinlar: { [string]: any } = {}
function G.akin(oy: Oy, k: string)
	local s = D.yer[k]
	local a = akinlar[k]
	if a and a.bit > os.clock() then
		a.oylar[oy] = true
		S.soyle(oy, "Akın sürüyor! Savunmaya katıldın", "#ffd27a")
		return
	end
	a = { bit = os.clock() + 200, oylar = { [oy] = true }, t = os.clock() + 6, dalga = 0 }
	akinlar[k] = a
	for _, q in S.hedefler(V(s.x, s.y, s.z), s.r + 90) do
		S.bayrak(q, `{s.ad} saldırı altında!`, "Köy meydanına ulaşmalarına izin verme", "#ff7a5a")
		S.yolla(q, "sesli", "uyari")
	end
end
local function akinKare(k: string, a: any)
	local g = os.clock()
	local s = D.yer[k]
	if g > a.bit then
		akinlar[k] = nil
		return
	end
	local kisi, lv = 0, 1
	for q in a.oylar do
		if S.oyuncular[q.p] and S.canli(q) and O.duzUzak(q.hrp.Position, V(s.x, 0, s.z)) < s.r + 170 then
			kisi += 1
			lv = math.max(lv, q.c.lv)
		end
	end
	if kisi == 0 then
		a.bosT = a.bosT or g
		if g - a.bosT > 25 then
			akinlar[k] = nil
			for q in a.oylar do
				if S.oyuncular[q.p] then
					S.soyle(q, `{s.ad} savunması yarıda kaldı. Köylüyle yeniden konuş`, "#ff9a7a")
				end
			end
		end
		return
	end
	a.bosT = nil
	if g > a.t then
		local n = 0
		for _, e in S.canlilar do
			if e.akinK == k and not e.oldu then
				n += 1
			end
		end
		if n < 5 + kisi * 2 then
			a.t = g + 5
			a.dalga += 1
			local l = Y.DUSMAN[s.b]
			local yon = rnd:NextNumber(0, 6.28)
			for i = 1, 3 + kisi do
				local q = yon + i * 0.16
				local x, z = s.x + math.cos(q) * (s.r + 62), s.z + math.sin(q) * (s.r + 62)
				local tur = l[rnd:NextInteger(1, #l)]
				local e = Y.dogur(tur, V(x, Arazi.zemin(x, D.yukseklik(x, z) + 12, z), z), math.max(2, math.min(lv + 1, Y.seviye(V(s.x, s.y, s.z)))))
				e.akin = { x = s.x, z = s.z, r = 26 }
				e.akinK = k
				e.part:SetAttribute("Akin", true)
				e.bitti = function(_, oylar)
					for _, w in oylar do
						a.oylar[w] = true
					end
					for w in a.oylar do
						if S.oyuncular[w.p] then
							S.gorevIlerlet(w, "savun", k, 1)
						end
					end
					local kal = false
					for w in a.oylar do
						for _, gg in K.gorevAktif(w.c) do
							for hi, h in gg.goal do
								if h.t == "savun" and h.k == k and w.c.quests[gg.id].p[hi] < h.n then
									kal = true
								end
							end
						end
					end
					if not kal and akinlar[k] == a then
						akinlar[k] = nil
						for w in a.oylar do
							if S.oyuncular[w.p] then
								S.bayrak(w, `{s.ad} kurtuldu!`, "Köylü seni bekliyor", "#7dff9a")
								S.yolla(w, "sesli", "zafer")
							end
						end
						for _, q2 in S.canlilar do
							if q2.akinK == k and not q2.oldu then
								S.canliVur(q2, q2.hp + 1, { sessiz = true })
							end
						end
					end
				end
			end
		else
			a.t = g + 1.5
		end
	end
end

-- ── yarış ──
function G.yaris(oy: Oy, g: any, h: any)
	local s = oy.c.quests[g.id]
	if not s or s.s ~= 0 then
		return
	end
	for i, q in g.goal do
		if q == h then
			s.p[i] = 0
		end
	end
	oy.yaris = { g = g, h = h, i = 1, t = os.clock() + Bul.sure(h.k, h.n) }
	S.yolla(oy, "yaris", h.k, h.n, 1, Bul.sure(h.k, h.n))
end
local function yarisKare(oy: Oy)
	local y = oy.yaris
	local p = Bul.kapilar(y.h.k, y.h.n)[y.i]
	if os.clock() > y.t or not S.canli(oy) then
		oy.yaris = nil
		S.yolla(oy, "yaris", nil)
		S.soyle(oy, "Süre bitti! Köylüyle konuşup yeniden dene", "#ff9a7a")
	elseif O.duzUzak(oy.hrp.Position, p) < 12 and math.abs(oy.hrp.Position.Y - p.Y) < 26 then
		y.i += 1
		S.gorevIlerlet(oy, "yaris", y.h.k, 1)
		S.fx(p + V(0, 6, 0), "topladi", "#8cf0e2")
		if y.i > y.h.n then
			oy.yaris = nil
			S.yolla(oy, "yaris", nil)
			S.bayrak(oy, "Yarışı bitirdin!", "Köylü ödülünü hazırladı", "#7dff9a")
		else
			S.yolla(oy, "yaris", y.h.k, y.h.n, y.i, y.t - os.clock())
		end
	end
end

-- ── tren ──
G.VAGON = { 0, -34, -62, -90 } -- loko ve üç vagonun kayması
function I.bin(oy: Oy)
	if not S.canli(oy) or oy.tren then
		return
	end
	local s, _, dur = D.hat.tren(S.zaman())
	if not dur then
		S.soyle(oy, "Tren hareket halinde, istasyonda durunca bin", "#ffb36a")
		return
	end
	for i = 2, #G.VAGON do
		local c = D.hat.arac(s, G.VAGON[i], 9)
		if (c.Position - oy.hrp.Position).Magnitude < 34 then
			oy.tren = { v = i, dur = dur }
			oy.guvenliT = os.clock() + 1
			S.yolla(oy, "bindin", i)
			return
		end
	end
	S.soyle(oy, "Vagona biraz daha yaklaş", "#ffb36a")
end
function I.in_(oy: Oy)
	if oy.tren then
		oy.tren = nil
		S.yolla(oy, "indin")
	end
end
local function trenKare(oy: Oy)
	local s, _, dur = D.hat.tren(S.zaman())
	local c = D.hat.arac(s, G.VAGON[oy.tren.v], 9)
	if not S.canli(oy) or (c.Position - oy.hrp.Position).Magnitude > 110 then
		oy.tren = nil
		S.yolla(oy, "indin")
		return
	end
	oy.guvenliT = os.clock() + 1
	if dur and dur ~= oy.tren.dur then
		oy.tren.dur = dur
		S.gorevIlerlet(oy, "tren", nil, 1)
		S.xp(oy, 15 + oy.c.lv * 3)
	end
end

-- ── roket ──
local roketG = -1
local function roketKare()
	local t = S.zaman()
	local d = H.roket(t)
	local gun = math.floor((t - d) / H.GUN)
	if d > 1 and d < 6 and roketG ~= gun then
		roketG = gun
		local s = D.yer.rampa
		for _, oy in S.hedefler(V(s.x, s.y, s.z), 320) do
			S.gorevIlerlet(oy, "roket", nil, 1)
			S.xp(oy, 40 + oy.c.lv * 5)
		end
	end
end

-- ── hazine sandıkları ──
local GANIMET = { { "ironbar", 0.6, 2, 5 }, { "gem", 0.4, 1, 3 }, { "p_heal", 0.6, 1, 3 }, { "arrow", 0.5, 14, 40 }, { "goldbar", 0.35, 1, 3 }, { "scroll", 0.3, 1, 1 }, { "bomb", 0.3, 2, 5 }, { "egg", 0.05, 1, 1 }, { "p_might", 0.2, 1, 1 }, { "bread", 0.5, 2, 4 } }
function G.hazine(oy: Oy, no: number, p: Vector3)
	oy.sandikT = oy.sandikT or {}
	if (oy.sandikT[no] or 0) > os.clock() then
		S.soyle(oy, "Bu sandığı yağmaladın. Bir süre sonra yeniden dolar", "#c8b8a0")
		return
	end
	oy.sandikT[no] = os.clock() + 1200
	local lv = oy.c.lv
	local l = table.clone(GANIMET)
	table.insert(l, { "skybar", if lv > 4 then 0.4 else 0.08, 1, 3 })
	table.insert(l, { "dragonshard", if lv > 6 then 0.3 else 0.02, 1, 2 })
	table.insert(l, { "scale", if lv > 5 then 0.22 else 0.03, 1, 1 })
	S.fx(p, "sandikac", oy.p.UserId, no)
	S.ganimet(p + V(0, 1.5, 0), l, { oy })
	local n = rnd:NextInteger(6, 16) + lv * 3
	oy.c.coin += n
	S.yolla(oy, "aldi", "coin", n)
	S.xp(oy, 18 + lv * 4)
	oy.kirli = true
end
function G.sandiklar()
	local kok = workspace:WaitForChild("Yapilar")
	for i, p in Yapilar.sandik do
		local y = Arazi.zemin(p.X, p.Y + 1, p.Z)
		local m = N.kur("chest", C(p.X, if math.abs(y - p.Y) < 9 then y else p.Y, p.Z) * A(0, i * 1.3, 0), kok)
		m:SetAttribute("Hazine", i)
		m:AddTag("Hazine")
		Insa.istem(m, "hazine", "Yağmala", "Hazine Sandığı")
	end
end

-- ── köylüler ──
local function R(s: string): Color3
	return Color3.fromHex(s)
end
local TEN = { R("#ffdcc0"), R("#f0c39c"), R("#d79f74"), R("#a86f48"), R("#74482e"), R("#8fc9a8") }
local SAC = { R("#2a1c18"), R("#5a3420"), R("#8e5a2c"), R("#d8a450"), R("#b8b8c4"), R("#7a3a8a"), R("#a63a2a") }
local VURGU = { R("#c8452e"), R("#e0a02e"), R("#4c9a4a"), R("#4a90c8"), R("#5a6ad0"), R("#a052c0"), R("#8a6a3a"), R("#3ab0a0") }
local GIYSI: { [string]: { Color3 } } = {
	bilge = { R("#5a4470"), R("#3a2c4c") }, demirci = { R("#7a4a30"), R("#3c3030") }, yaban = { R("#5c7a3c"), R("#4a3a28") }, okcu = { R("#4a6a40"), R("#3a3428") }, sovalye = { R("#5a6a86"), R("#34384a") },
	golge = { R("#4a3a5a"), R("#2a2434") }, koylu = { R("#9a7a50"), R("#4e4030") }, buyucu = { R("#3c4a90"), R("#2c2c4c") },
}
local function kaynak(m: Model, uz: BasePart, b: Vector3, c: CFrame, renk: Color3, mal: Enum.Material?, yuvarlak: boolean?)
	local p = if yuvarlak then P.yumru(m, b, uz.CFrame * c, renk, mal) else P.kutu(m, b, uz.CFrame * c, renk, mal)
	p.Anchored = false
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = uz, p
	w.Parent = p
end
--- resmî karakter kurulamazsa parçalardan bir köylü
local function yedekBeden(): Model
	local m = Instance.new("Model")
	local function p(ad: string, b: Vector3, y: number, x: number)
		local q = Instance.new("Part")
		q.Name, q.Size, q.CFrame = ad, b, C(x, y, 0)
		q.TopSurface, q.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		q.Anchored = true
		q.CanCollide = false
		q.Parent = m
		return q
	end
	local kok = p("HumanoidRootPart", V(2, 2, 1), 0, 0)
	kok.Transparency = 1
	p("UpperTorso", V(2, 1.6, 1), 0.2, 0)
	p("LowerTorso", V(2, 0.4, 1), -0.8, 0)
	p("Head", V(1.2, 1.2, 1.2), 1.65, 0)
	for _, q in { { "Left", -1 }, { "Right", 1 } } do
		p(q[1] .. "UpperArm", V(0.9, 1, 0.9), 0.5, q[2] * 1.5)
		p(q[1] .. "LowerArm", V(0.9, 0.8, 0.9), -0.4, q[2] * 1.5)
		p(q[1] .. "Hand", V(0.9, 0.3, 0.9), -0.95, q[2] * 1.5)
		p(q[1] .. "UpperLeg", V(0.95, 1, 0.95), -1.5, q[2] * 0.5)
		p(q[1] .. "LowerLeg", V(0.95, 0.8, 0.95), -2.4, q[2] * 0.5)
		p(q[1] .. "Foot", V(0.95, 0.25, 0.95), -2.9, q[2] * 0.5)
	end
	m.PrimaryPart = kok
	return m
end
local function koylu(n: any, cf: CFrame)
	local l = n.look
	local gy = GIYSI[l.cls] or GIYSI.koylu
	local ten, sac, vr = TEN[l.skin % #TEN + 1], SAC[l.hair % #SAC + 1], VURGU[l.accent % #VURGU + 1]
	local ok, m = pcall(function()
		local d = Instance.new("HumanoidDescription")
		d.HeadColor, d.LeftArmColor, d.RightArmColor = ten, gy[1], gy[1]
		d.TorsoColor, d.LeftLegColor, d.RightLegColor = gy[1], gy[2], gy[2]
		return (Players :: any):CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15)
	end)
	if not ok or typeof(m) ~= "Instance" then
		m = yedekBeden()
		for _, p in m:GetChildren() do
			local a = p.Name
			p.Color = if a == "Head" or a:find("Hand") then ten elseif a:find("Leg") or a == "LowerTorso" then gy[2] elseif a:find("Foot") then R("#3a2a20") else gy[1]
		end
	end
	local model = m :: Model
	model.Name = n.key
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.PlatformStand = false
	end
	local kok = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart") :: BasePart
	local boy = if hum then hum.HipHeight + kok.Size.Y / 2 else 3
	model:PivotTo(cf * C(0, boy, 0))
	for _, q in model:GetChildren() do
		if q:IsA("BasePart") then
			q.CanCollide = false
			if q.Name:find("Hand") then
				q.Color = ten
			end
		end
	end
	-- giysi, saç, sakal, şapka
	local ek = Instance.new("Model")
	ek.Name = "Giysi"
	local bas = model:FindFirstChild("Head") :: BasePart
	local gv = (model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")) :: BasePart
	local bel = (model:FindFirstChild("LowerTorso") or gv) :: BasePart
	local b, t = bas.Size, gv.Size
	kaynak(ek, gv, V(t.X * 1.05, t.Y * 0.2, t.Z * 1.12), C(0, t.Y * 0.36, 0), vr, M.Fabric)
	kaynak(ek, gv, V(t.X * 0.3, t.Y * 0.95, t.Z * 1.1), C(0, 0, 0), vr, M.Fabric)
	kaynak(ek, bel, V(bel.Size.X * 1.08, 0.32, bel.Size.Z * 1.14), C(0, bel.Size.Y * 0.2, 0), R("#4a3020"), M.Leather)
	kaynak(ek, bel, V(0.4, 0.4, bel.Size.Z * 1.24), C(0, bel.Size.Y * 0.2, 0), R("#d8a84a"), M.Metal)
	kaynak(ek, bel, V(bel.Size.X * 1.1, 1, bel.Size.Z * 1.16), C(0, -0.55, 0), gy[1], M.Fabric)
	kaynak(ek, bas, V(b.X * 1.1, b.Y * 0.62, b.Z * 1.12), C(0, b.Y * 0.3, b.Z * 0.1), sac, M.Fabric, true)
	kaynak(ek, bas, V(b.X * 1.08, b.Y * 0.8, b.Z * 0.5), C(0, b.Y * 0.05, b.Z * 0.32), sac, M.Fabric, true)
	if l.style >= 10 or l.style == 3 then -- uzun saç
		kaynak(ek, bas, V(b.X * 0.95, b.Y * 1.5, b.Z * 0.4), C(0, -b.Y * 0.45, b.Z * 0.45), sac, M.Fabric, true)
	end
	if l.face == 5 and l.cls == "demirci" or l.face == 4 or l.face == 7 then -- sakal
		kaynak(ek, bas, V(b.X * 0.8, b.Y * 0.62, b.Z * 0.4), C(0, -b.Y * 0.42, -b.Z * 0.36), sac, M.Fabric, true)
	end
	local sp = l.sapka
	if sp == "kurk" then
		kaynak(ek, bas, V(b.X * 1.28, b.Y * 0.4, b.Z * 1.3), C(0, b.Y * 0.32, 0), R("#e8dcc8"), M.Fabric, true)
		kaynak(ek, bas, V(b.X * 1.12, b.Y * 0.6, b.Z * 1.14), C(0, b.Y * 0.55, 0), R("#8a5a3a"), M.Fabric, true)
	elseif sp == "sarik" then
		for i = 0, 2 do
			kaynak(ek, bas, V(b.X * (1.3 - i * 0.16), b.Y * 0.3, b.Z * (1.32 - i * 0.16)), C(0, b.Y * (0.32 + i * 0.16), 0) * A(0.12, 0, 0.1), if i == 1 then vr else R("#f4e8cc"), M.Fabric, true)
		end
	elseif sp == "hasir" then
		kaynak(ek, bas, V(b.X * 2, b.Y * 0.12, b.Z * 2), C(0, b.Y * 0.42, 0), R("#e0bc6a"), M.Fabric, true)
		kaynak(ek, bas, V(b.X * 1.12, b.Y * 0.6, b.Z * 1.12), C(0, b.Y * 0.56, 0), R("#d8ae58"), M.Fabric, true)
	elseif sp == "mantar" then
		kaynak(ek, bas, V(b.X * 2, b.Y * 0.9, b.Z * 2), C(0, b.Y * 0.66, 0), R("#c04a8a"), M.SmoothPlastic, true)
		for i = 0, 4 do
			kaynak(ek, bas, V(0.3, 0.16, 0.3), C(math.cos(i * 1.256) * b.X * 0.6, b.Y * 0.98, math.sin(i * 1.256) * b.Z * 0.6), R("#ffe9f6"), M.Neon, true)
		end
	elseif sp then
		kaynak(ek, bas, V(b.X * 1.2, b.Y * 0.2, b.Z * 1.2), C(0, b.Y * 0.36, 0), vr, M.Fabric, true)
	end
	ek.Parent = model
	if n.el and S.Esyalar[n.el] then
		local el = (model:FindFirstChild("RightHand") or model:FindFirstChild("Right Arm")) :: BasePart
		local sm = E.eldeki(n.el)
		sm:PivotTo(el.CFrame * C(0, -0.1, 0) * A(-math.pi / 2, 0, 0))
		for _, q in sm:GetDescendants() do
			if q:IsA("BasePart") then
				q.Anchored = false
				q.CanCollide, q.CanQuery, q.CanTouch, q.Massless = false, false, false, true
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1 = el, q
				w.Parent = q
			end
		end
		sm.Parent = model
	end
	kok.Anchored = true
	model:SetAttribute("Npc", n.key)
	model:SetAttribute("Ad", n.name)
	model:SetAttribute("Baslik", n.title)
	model:AddTag("Npc")
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText = "Konuş", n.name
	pr.MaxActivationDistance = 12
	pr.RequiresLineOfSight = false
	pr:SetAttribute("Tur", "npc")
	pr:AddTag("Istem")
	pr.Parent = kok
	model.Parent = workspace:WaitForChild("Yapilar")
end
function G.koyluler()
	for _, n in Koyluler do
		local cf = Yapilar.npcYer[n.key]
		if cf then
			local ok, h = pcall(koylu, n, cf)
			if not ok then
				warn("[köylü] " .. n.key .. ": " .. tostring(h))
			end
		end
	end
end
function G.konus(oy: Oy, k: string)
	S.gorevIlerlet(oy, "talk", k, 1)
	U.esitle(oy)
	S.yolla(oy, "konus", k)
end

local bir = 0
function G.adim(dt: number)
	bir += dt
	if bir < 0.12 then
		return
	end
	bir = 0
	for k, a in akinlar do
		akinKare(k, a)
	end
	for _, oy in S.oyuncular do
		if oy.yaris then
			yarisKare(oy)
		end
		if oy.tren then
			trenKare(oy)
		end
	end
	roketKare()
end
return G
