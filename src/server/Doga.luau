--!strict
-- Ağaçlar, kayalar, çiçekler, cevherler: iklime göre dağılır, toplanır, zamanla geri büyür
local RS = game:GetService("ReplicatedStorage")
local Ortak = RS:WaitForChild("Ortak")
local P = require(Ortak:WaitForChild("Parca") :: ModuleScript) :: any
local N = require(Ortak:WaitForChild("Nesne") :: ModuleScript) :: any
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local D, Arazi = S.D, S.Arazi
local M = Enum.Material
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local function R(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local G = {}
local KOK = Instance.new("Folder")
KOK.Name = "Doga"
KOK.Parent = workspace:WaitForChild("Dunya")

-- ── kalıplar ──
local function govde(m: Model, boy: number, cap: number, renk: Color3)
	P.silindir(m, boy, cap, C(0, boy / 2 - 1, 0), renk, M.Wood)
	for i = 0, 2 do
		P.kama(m, V(cap * 0.45, 2.4, cap * 0.9), A(0, i * 2.09, 0) * C(0, 0.2, -cap * 0.62), renk, M.Wood)
	end
end
local function yapraklar(m: Model, l: { { number } }, a: Color3, b: Color3)
	for i, q in l do
		local p = P.top(m, q[4], C(q[1], q[2], q[3]), a:Lerp(b, (i % 3) / 2), M.LeafyGrass)
		p.CanCollide = false
		p.CastShadow = i < 4
	end
end
local TIP: { [string]: any } = {}
local function agac(ad: string, can: number, urun: { any }, f: (Model) -> (), govdeR: number?)
	TIP[ad] = { can = can, alet = "axe", sev = 0, urun = urun, yenile = 260, agac = true, kur = f, r = govdeR or 2 }
end
agac("mese", 34, { { "log", 3, 5, 1 }, { "stick", 1, 3, 0.7 } }, function(m)
	govde(m, 13, 2.2, R(120, 84, 54))
	yapraklar(m, { { 0, 15, 0, 13 }, { 5, 12.6, 2, 9 }, { -5, 13, -2, 9.4 }, { 1, 12, -5, 8.6 }, { -1, 18.6, 1.5, 9 } }, R(96, 160, 62), R(126, 184, 78))
end)
agac("ulu", 52, { { "log", 5, 8, 1 }, { "stick", 2, 4, 0.8 } }, function(m)
	govde(m, 24, 3.6, R(98, 70, 48))
	yapraklar(m, { { 0, 27, 0, 19 }, { 8, 22, 3, 13 }, { -8, 23, -3, 13.6 }, { 2, 21, -8, 12 }, { -3, 21, 8, 12 }, { 0, 33, 0, 12 } }, R(54, 118, 52), R(82, 146, 62))
end, 3)
agac("hus", 28, { { "logpale", 3, 5, 1 }, { "stick", 1, 2, 0.6 } }, function(m)
	P.silindir(m, 18, 1.5, C(0, 8, 0), R(232, 226, 212), M.Wood)
	for i = 0, 4 do
		P.kutu(m, V(1.6, 0.35, 1.6), C(0, 2 + i * 3.1, 0) * A(0, i, 0), R(60, 54, 50), M.Wood)
	end
	yapraklar(m, { { 0, 18, 0, 9 }, { 2.6, 15, 1, 6.6 }, { -2.4, 15.4, -1, 6.4 }, { 0, 21.6, 0, 6 } }, R(150, 190, 82), R(178, 206, 100))
end)
agac("kiraz", 30, { { "logpale", 3, 4, 1 }, { "petal", 1, 3, 0.8 } }, function(m)
	govde(m, 11, 2, R(108, 74, 62))
	P.kutu(m, V(1, 7, 1), C(2, 11, 0) * A(0, 0, -0.7), R(108, 74, 62), M.Wood)
	yapraklar(m, { { 0, 14.4, 0, 11 }, { 5, 13, 1, 8.6 }, { -5, 13, -1, 8.6 }, { 0, 12, 5, 8 }, { 0, 17.6, -1, 7.6 } }, R(246, 170, 196), R(255, 206, 220))
end)
agac("akca", 34, { { "log", 3, 5, 1 }, { "stick", 1, 3, 0.7 } }, function(m)
	govde(m, 14, 2.2, R(104, 72, 50))
	yapraklar(m, { { 0, 16, 0, 13 }, { 5, 13.6, -2, 9 }, { -5, 13.6, 2, 9 }, { 0, 20, 1, 8.4 }, { 1, 12.6, 5, 7.6 } }, R(232, 138, 40), R(246, 178, 62))
end)
agac("yakut", 34, { { "log", 3, 5, 1 }, { "stick", 1, 3, 0.7 } }, function(m)
	govde(m, 15, 2, R(92, 62, 48))
	yapraklar(m, { { 0, 17, 0, 12 }, { 4.6, 14, 2, 8.4 }, { -4.6, 14.6, -2, 8.6 }, { 0, 21, 0, 7.4 } }, R(196, 58, 42), R(226, 92, 48))
end)
local function cam(ad: string, boy: number, a: Color3, uc: Color3, mal: Enum.Material)
	agac(ad, 36, { { "logdark", 3, 6, 1 }, { "stick", 1, 2, 0.6 } }, function(m)
		P.silindir(m, boy * 0.5, 1.9, C(0, boy * 0.25 - 1, 0), R(84, 60, 46), M.Wood)
		local n = 6
		for i = 0, n - 1 do
			local u = i / n
			local d = P.silindir(m, boy * 0.15, (1 - u) * boy * 0.44 + 1.4, C(0, boy * (0.28 + u * 0.68), 0) * A(0.05 * (i % 2 * 2 - 1), 0, 0.05), a:Lerp(uc, if i % 2 == 0 then 0 else 0.35), M.LeafyGrass)
			d.CanCollide = false
			d.CastShadow = i < 3
			if mal == M.Snow then
				local k = P.silindir(m, 0.6, (1 - u) * boy * 0.4 + 0.8, C(0, boy * (0.28 + u * 0.68) + boy * 0.08, 0), R(244, 250, 254), M.Snow)
				k.CanCollide = false
				k.CastShadow = false
			end
		end
	end)
end
cam("cam", 26, R(44, 98, 66), R(66, 124, 82), M.Grass)
cam("karcam", 28, R(54, 104, 84), R(74, 126, 100), M.Snow)
agac("yagmur", 60, { { "log", 5, 9, 1 }, { "fiber", 1, 3, 0.8 } }, function(m)
	govde(m, 34, 3.8, R(116, 88, 60))
	for i = 0, 4 do
		local b = P.silindir(m, 3, 17 - (i % 2) * 5, C(math.cos(i * 2.5) * 7, 31 + i * 2, math.sin(i * 2.5) * 7), R(30, 122, 58):Lerp(R(66, 156, 66), i / 5), M.LeafyGrass)
		b.CanCollide = false
	end
	for i = 0, 3 do
		P.kutu(m, V(0.4, 16, 0.4), C(math.cos(i * 1.7) * 8, 22, math.sin(i * 1.7) * 8), R(74, 140, 60), M.Grass).CanCollide = false
	end
end, 3)
agac("palmiye", 26, { { "log", 2, 4, 1 }, { "fiber", 1, 3, 1 } }, function(m)
	for i = 0, 5 do
		P.silindir(m, 3.6, 1.8 - i * 0.12, C(i * i * 0.16, 1.4 + i * 3, 0) * A(0, 0, -0.05 * i), R(170, 128, 82), M.Wood)
	end
	for i = 0, 6 do
		local w = C(4, 18.6, 0) * A(0, i * 0.9, 0)
		P.kutu(m, V(1.8, 0.4, 6), w * C(0, 0.4, -3) * A(0.15, 0, 0), R(86, 158, 66), M.Grass).CanCollide = false
		P.kutu(m, V(1.4, 0.4, 5), w * C(0, -0.7, -7.6) * A(-0.55, 0, 0), R(106, 174, 76), M.Grass).CanCollide = false
	end
end)
agac("kaktus", 18, { { "fiber", 2, 4, 1 }, { "stick", 1, 2, 0.5 } }, function(m)
	P.silindir(m, 12, 2.8, C(0, 5, 0), R(78, 148, 76), M.Grass)
	P.top(m, 2.8, C(0, 11, 0), R(78, 148, 76), M.Grass)
	for _, q in { { 1, 5 }, { -1, 7 } } do
		P.silindir(m, 3.4, 1.8, C(q[1] * 2.2, q[2], 0) * A(0, 0, math.pi / 2), R(86, 158, 82), M.Grass)
		P.silindir(m, 4, 1.8, C(q[1] * 3.6, q[2] + 2, 0), R(86, 158, 82), M.Grass)
	end
	P.top(m, 1.2, C(0, 12.6, 0), R(255, 118, 160), M.SmoothPlastic)
end)
agac("olu", 22, { { "logdark", 2, 4, 1 }, { "coal", 1, 2, 0.6 } }, function(m)
	P.silindir(m, 13, 1.9, C(0, 5.6, 0) * A(0.08, 0, 0.05), R(58, 50, 52), M.Wood)
	for i = 0, 4 do
		P.kutu(m, V(0.8, 6.4 - i * 0.6, 0.8), C(0, 7 + i * 1.5, 0) * A(0, i * 1.4, 0) * A(0.95, 0, 0) * C(0, 2.6, 0), R(66, 56, 56), M.Wood)
	end
end)
agac("devmantar", 30, { { "glowcap", 1, 2, 1 }, { "spore", 1, 2, 0.7 }, { "shroomstem", 1, 3, 1 } }, function(m)
	P.silindir(m, 17, 3, C(0, 7.6, 0), R(232, 222, 236), M.Fabric)
	for i = 0, 2 do
		P.silindir(m, 2, 17 - i * 4.6, C(0, 16.6 + i * 1.8, 0), R(158, 70, 206):Lerp(R(206, 116, 236), i / 3), M.Fabric)
	end
	P.silindir(m, 0.5, 14, C(0, 15.4, 0), R(126, 240, 210), M.Neon).CanCollide = false
	for i = 0, 4 do
		P.top(m, 2, A(0, i * 1.26, 0) * C(0, 18, 6.6), R(236, 220, 255), M.SmoothPlastic)
	end
end)

local function tas(ad: string, can: number, sev: number, urun: { any }, f: (Model) -> (), yenile: number?)
	TIP[ad] = { can = can, alet = "pickaxe", sev = sev, urun = urun, yenile = yenile or 300, kur = f, r = 3 }
end
local function kaya(a: Color3, b: Color3, mal: Enum.Material, damar: Color3?, neon: boolean?): (Model) -> ()
	return function(m)
		P.kutu(m, V(6.4, 5, 5.4), C(0, 1.4, 0) * A(0.2, 0.4, 0.15), a, mal)
		P.kutu(m, V(4.4, 4, 4), C(2.6, 0.8, 1.4) * A(-0.2, 1, 0.3), b, mal)
		P.kutu(m, V(3.6, 3, 4.2), C(-2.6, 0.6, -1.2) * A(0.3, 0.2, -0.25), b, mal)
		if damar then
			for i = 0, 6 do
				local q = P.kutu(m, V(1.3, 1.1, 1.3), C(0, 1.7, 0) * A(0.2, i * 0.92, 0) * C(0, (i % 3) * 1 - 0.6, 2.8 + (i % 2) * 0.3) * A(i, i * 2, 0.6), damar, if neon then M.Neon else M.Foil)
				q.CanCollide = false
				if neon and i == 0 then
					P.isik(q, damar, 16, 1.2)
				end
			end
		end
	end
end
tas("kaya", 24, 0, { { "cobble", 3, 6, 1 }, { "coal", 1, 1, 0.12 } }, kaya(R(136, 134, 132), R(118, 118, 120), M.Rock))
tas("kizilkaya", 24, 0, { { "redrock", 3, 5, 1 }, { "cobble", 1, 3, 1 } }, kaya(R(198, 100, 62), R(172, 80, 52), M.Sandstone))
tas("bazaltkaya", 28, 0, { { "basalt", 3, 5, 1 }, { "cobble", 1, 2, 1 }, { "coal", 1, 2, 0.3 } }, kaya(R(66, 60, 68), R(82, 70, 72), M.Basalt))
tas("buzkaya", 24, 0, { { "ice", 2, 4, 1 }, { "cobble", 1, 2, 1 }, { "gem", 1, 1, 0.08 } }, kaya(R(180, 224, 246), R(206, 238, 252), M.Ice))
tas("komur", 26, 0, { { "coal", 2, 4, 1 }, { "cobble", 1, 2, 1 } }, kaya(R(122, 120, 120), R(108, 106, 108), M.Rock, R(28, 26, 32)))
tas("demir", 38, 1, { { "rawiron", 2, 4, 1 }, { "cobble", 1, 2, 1 } }, kaya(R(128, 124, 122), R(112, 108, 108), M.Rock, R(222, 164, 124)))
tas("altin", 46, 2, { { "rawgold", 2, 3, 1 }, { "cobble", 1, 2, 1 } }, kaya(R(124, 118, 110), R(108, 102, 98), M.Rock, R(255, 204, 62)))
tas("gokdemir", 58, 2, { { "rawsky", 1, 3, 1 }, { "gem", 1, 1, 0.25 } }, kaya(R(92, 98, 118), R(78, 84, 104), M.Slate, R(98, 206, 255), true), 420)
tas("ejderkoru", 78, 3, { { "dragonshard", 1, 3, 1 }, { "ember", 1, 1, 0.3 } }, kaya(R(58, 48, 54), R(72, 54, 56), M.Basalt, R(255, 92, 40), true), 540)
tas("mucevher", 16, 0, { { "gem", 1, 2, 1 } }, function(m)
	N.kurucu.gemcluster(m, C(0, 0, 0))
end, 420)

local function bitki(ad: string, urun: { any })
	TIP[ad] = { can = 1, alet = "el", sev = 0, urun = urun, yenile = 200, r = 1.4, bitki = true, kur = function(m)
		N.kurucu[ad](m, C(0, 0, 0))
	end }
end
bitki("poppy", { { "petal", 1, 2, 1 } })
bitki("bluebell", { { "bluebell", 1, 2, 1 } })
bitki("sunbloom", { { "sunbloom", 1, 2, 1 } })
bitki("frostlily", { { "frostlily", 1, 1, 1 } })
bitki("emberbloom", { { "emberbloom", 1, 2, 1 } })
bitki("berry", { { "berries", 2, 4, 1 } })
bitki("glowcap", { { "glowcap", 1, 2, 1 }, { "spore", 1, 1, 0.3 } })
bitki("fern", { { "fiber", 1, 3, 1 } })
bitki("tallgrass", { { "fiber", 1, 3, 1 } })
bitki("deadbush", { { "stick", 1, 3, 1 } })
bitki("reed", { { "fiber", 2, 4, 1 } })
G.TIP = TIP

-- iklim → { ağaçlar, ağaç sayısı, taşlar, bitkiler, bitki sayısı }
local DAGIT: { [number]: any } = {
	[0] = { { "mese", "mese", "kiraz", "hus" }, 13, { "kaya", "kaya", "komur" }, { "poppy", "poppy", "sunbloom", "bluebell", "berry", "tallgrass", "tallgrass" }, 17 },
	{ { "ulu", "ulu", "mese", "hus" }, 32, { "kaya", "komur", "demir" }, { "fern", "fern", "bluebell", "berry", "glowcap", "poppy" }, 14 },
	{ { "akca", "akca", "yakut", "akca" }, 27, { "kaya", "komur", "demir" }, { "berry", "sunbloom", "tallgrass", "fern", "poppy" }, 12 },
	{ { "karcam" }, 10, { "buzkaya", "buzkaya", "demir", "gokdemir", "mucevher" }, { "frostlily" }, 5 },
	{ { "karcam", "cam", "cam" }, 27, { "kaya", "komur", "demir", "demir" }, { "frostlily", "fern", "berry" }, 7 },
	{ { "kaktus", "kaktus", "palmiye" }, 9, { "kizilkaya", "kaya", "altin" }, { "deadbush", "sunbloom" }, 5 },
	{ { "kaktus", "olu" }, 7, { "kizilkaya", "kizilkaya", "altin", "altin", "demir" }, { "deadbush", "emberbloom" }, 5 },
	{ { "yagmur", "yagmur", "ulu", "palmiye" }, 31, { "kaya", "altin", "komur" }, { "fern", "fern", "bluebell", "berry", "reed", "glowcap" }, 15 },
	{ { "devmantar" }, 22, { "kaya", "mucevher", "gokdemir" }, { "glowcap", "glowcap", "bluebell" }, 14 },
	{ { "olu" }, 13, { "bazaltkaya", "bazaltkaya", "komur", "altin", "ejderkoru" }, { "emberbloom", "deadbush" }, 7 },
	{ { "kiraz", "hus" }, 13, { "kaya", "gokdemir", "mucevher" }, { "bluebell", "sunbloom", "poppy", "frostlily" }, 13 },
}

local kalip: { [string]: Model } = {}
G.dugum = {} :: { [Model]: any }
local izgara: { [number]: { Model } } = {}
local function hucre(x: number, z: number): number
	return (math.floor(x / 32) + 128) * 256 + math.floor(z / 32) + 128
end

function G.ekle(tip: string, cf: CFrame, olc: number?): Model
	local k = kalip[tip]
	if not k then
		local m = Instance.new("Model")
		m.Name = tip
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		TIP[tip].kur(m)
		local pp = Instance.new("Part")
		pp.Name = "Kok"
		pp.Size = V(1, 1, 1)
		pp.Transparency = 1
		pp.Anchored, pp.CanCollide, pp.CanTouch, pp.CanQuery = true, false, false, false
		pp.Parent = m
		m.PrimaryPart = pp
		m:SetAttribute("Tip", tip)
		kalip[tip] = m
		k = m
	end
	local m = (k :: Model):Clone()
	if olc and math.abs(olc - 1) > 0.02 then
		m:ScaleTo(olc)
	end
	m:PivotTo(cf)
	m.Parent = KOK
	local t = TIP[tip]
	G.dugum[m] = { m = m, tip = tip, t = t, can = t.can, p = cf.Position }
	local h = hucre(cf.X, cf.Z)
	local l = izgara[h]
	if not l then
		l = {}
		izgara[h] = l
	end
	table.insert(l, m)
	return m
end

--- en yakın toplanabilir doğa parçası (bakış yönü gözetilir)
function G.bul(p: Vector3, bak: Vector3, uz: number, hedef: Vector3?): any
	local b, bs = nil, 1e9
	for a = -1, 1 do
		for c = -1, 1 do
			for _, m in izgara[hucre(p.X + a * 32, p.Z + c * 32)] or {} do
				local d = G.dugum[m]
				if d and d.can > 0 then
					local dx, dz = d.p.X - p.X, d.p.Z - p.Z
					local l = math.sqrt(dx * dx + dz * dz)
					local dy = d.p.Y - p.Y
					if l < uz + d.t.r and dy > -12 and dy < 9 then
						local k = if l > 0.5 then (dx * bak.X + dz * bak.Z) / l else 1
						if k > 0.25 or l < 3.4 then
							local puan = l - k * 4 + (if hedef then (hedef - d.p).Magnitude * 0.4 else 0)
							if puan < bs then
								b, bs = d, puan
							end
						end
					end
				end
			end
		end
	end
	return b
end

--- vuruş: kırılırsa ürün verir. dönen: vurdu mu
function G.vur(oy: any, d: any, guc: number, alet: string?, sev: number): boolean
	local t = d.t
	if t.alet == "pickaxe" and (alet ~= "pickaxe" or sev < t.sev) and t.sev > 0 then
		if (oy.uyariT or 0) < os.clock() then
			oy.uyariT = os.clock() + 2.5
			S.soyle(oy, ({ "Bunun için Taş Kazma gerekli", "Bunun için Demir Kazma gerekli", "Bunun için Gökdemir Kazma gerekli" })[t.sev], "#ffb36a")
		end
		S.fxh(d.p + V(0, 2, 0), "tas", true)
		return false
	end
	local k = if t.alet == "el" or alet == t.alet then 1 elseif t.alet == "pickaxe" then 0.35 else 0.45
	d.can -= guc * k
	d.vurT = os.clock()
	S.fx(d.p, "dal", d.m, t.agac == true, t.bitki == true)
	if d.can <= 0 then
		S.fx(d.p, "kir", d.m, t.agac == true)
		for _, u in t.urun do
			if S.rnd:NextNumber() < u[4] then
				local n = S.rnd:NextInteger(u[2], u[3])
				S.ver(oy, u[1], n)
				S.gorevIlerlet(oy, "topla", u[1], n)
			end
		end
		S.xp(oy, if t.bitki then 1 else 2 + t.sev * 2)
		d.m.Parent = nil
		S.sonra(t.yenile * S.rnd:NextNumber(0.8, 1.3), function()
			local function gel()
				-- oyuncunun üstünde büyümesin
				for _, q in S.oyuncular do
					if q.hrp and (q.hrp.Position - d.p).Magnitude < 14 then
						S.sonra(12, gel)
						return
					end
				end
				if S.Insa and S.Insa.dolu(d.p) then
					S.sonra(120, gel)
					return
				end
				d.can = t.can
				d.m.Parent = KOK
			end
			gel()
		end)
	end
	return true
end

function G.yakinTemizle(p: Vector3, r: number)
	for a = -1, 1 do
		for c = -1, 1 do
			for _, m in izgara[hucre(p.X + a * 32, p.Z + c * 32)] or {} do
				local d = G.dugum[m]
				if d and (d.p - p).Magnitude < r then
					d.can = 0
					m.Parent = nil
				end
			end
		end
	end
end

local function sec(l: { string }, r: Random): string
	return l[r:NextInteger(1, #l)]
end
function G.parca(ti: number, tj: number)
	local x0, z0 = -D.YARI + ti * 256, -D.YARI + tj * 256
	local r = Random.new(ti * 131 + tj * 7 + D.TOHUM)
	local b0 = D.iklim(x0 + 128, z0 + 128)
	local da = DAGIT[b0]
	local bg = D.baglam(x0, z0, x0 + 256, z0 + 256)
	local dolu: { Vector3 } = {}
	local function koy(liste: number, n: number, ara: number)
		for _ = 1, n do
			local x, z = r:NextNumber(x0, x0 + 256), r:NextNumber(z0, z0 + 256)
			local h, b, yol, ky = D.kolon(x, z, bg)
			local q = DAGIT[b]
			if q and h > 4 and h < 190 and yol == 0 and ky < 0.35 then
				local uy = true
				local rd = D.hat.yakin(x, z)
				if rd and rd < (if liste == 1 then 17 else 11) then
					uy = false
				end
				for _, v in dolu do
					if (v.X - x) ^ 2 + (v.Z - z) ^ 2 < ara * ara then
						uy = false
						break
					end
				end
				if uy and liste ~= 4 and math.abs(D.ham(x + 5, z) - D.ham(x - 5, z)) > (if liste == 1 then 13 else 20) then
					uy = false
				end
				if uy then
					local y = Arazi.yer(x, z)
					if y > 2 then
						table.insert(dolu, V(x, 0, z))
						local tip = sec(q[liste], r)
						local olc = if TIP[tip].agac then r:NextNumber(0.8, 1.35) else r:NextNumber(0.85, 1.2)
						G.ekle(tip, C(x, y - (if TIP[tip].bitki then 0.15 else 0.5), z) * A(0, r:NextNumber(0, 6.28), 0), olc)
						Arazi.nefes()
					end
				end
			end
		end
	end
	if not da then
		da = DAGIT[0]
	end
	koy(1, math.floor(da[2] * 1.5), 11)
	koy(3, 7, 9)
	koy(4, da[5], 5)
end

--- mağara duvarlarına cevher ve ışıklı mantar
function G.magara(m: any, no: number)
	local r = Random.new(no * 977 + 5)
	local derin = { "komur", "komur", "demir", "demir", "altin", "gokdemir", "mucevher", "ejderkoru" }
	for i = 4, #m.d, 1 do
		local d = m.d[i]
		local tane = if d.r > 20 then 6 else 1
		for _ = 1, tane do
			local a, e = r:NextNumber(0, 6.28), r:NextNumber(-1, 0.1)
			local yn = V(math.cos(a) * math.cos(e), math.sin(e), math.sin(a) * math.cos(e))
			local c = workspace:Raycast(V(d.x, d.y, d.z), yn * (d.r + 26), Arazi.isin)
			if c then
				local der = math.clamp((40 - c.Position.Y) / 100, 0, 1)
				local tip
				if yn.Y < -0.5 and r:NextNumber() < 0.45 then
					tip = "glowcap"
				else
					tip = derin[math.clamp(math.floor(r:NextNumber(0, 3) + der * 6) + 1, 1, 8)]
				end
				local n = c.Normal
				local cf = if tip == "glowcap" or n.Y > 0.97 then C(c.Position) elseif n.Y < -0.97 then C(c.Position) * A(math.pi, 0, 0) else CFrame.lookAt(c.Position, c.Position + n) * A(-math.pi / 2, 0, 0)
				G.ekle(tip, cf * C(0, -0.4, 0), 0.9)
				Arazi.nefes()
			end
		end
	end
end

function G.kur()
	local n = D.YARI * 2 / 256
	for i = 0, n - 1 do
		for j = 0, n - 1 do
			local x, z = -D.YARI + i * 256 + 128, -D.YARI + j * 256 + 128
			if x * x + z * z < (D.YARI + 60) ^ 2 then
				Arazi.olunca(x, z, function()
					local ok, h = pcall(G.parca, i, j)
					if not ok then
						warn("[doğa] " .. tostring(h))
					end
				end)
			end
		end
	end
end
function G.sonra()
	for i, m in D.magaralar do
		G.magara(m, i)
	end
	for i, a in D.adalar do -- gökada ağaçları
		local r = Random.new(i * 31)
		for _ = 1, math.floor(a.r / 7) do
			local an, d = r:NextNumber(0, 6.28), r:NextNumber(0.25, 0.75) * a.r
			local x, z = a.x + math.cos(an) * d, a.z + math.sin(an) * d
			local y = Arazi.yer(x, z, a.y + 60)
			if y > a.y - 12 then
				G.ekle(sec({ "kiraz", "hus", "bluebell", "sunbloom", "gokdemir", "mucevher", "poppy" }, r), C(x, y - 0.4, z), r:NextNumber(0.7, 1))
			end
		end
	end
end
S.Doga = G
return G
