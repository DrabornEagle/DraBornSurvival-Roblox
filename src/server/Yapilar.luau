--!strict
-- Köyler, meydanlar, demiryolu, kamplar, kuleler, ejder kemikleri, arenalar, roket rampası
local RS = game:GetService("ReplicatedStorage")
local Ortak = RS:WaitForChild("Ortak")
local O = require(Ortak:WaitForChild("Ortak") :: ModuleScript) :: any
local D = require(Ortak:WaitForChild("Dunya") :: ModuleScript) :: any
local P = require(Ortak:WaitForChild("Parca") :: ModuleScript) :: any
local N = require(Ortak:WaitForChild("Nesne") :: ModuleScript) :: any
local Arazi = require(script.Parent:WaitForChild("Arazi") :: ModuleScript) :: any
local M = Enum.Material
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local PI = math.pi
local function R(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local Y = {}
local KOK = workspace:WaitForChild("Dunya")
Y.sunak = {} :: { [string]: Model }
Y.npcYer = {} :: { [string]: CFrame }
Y.sandik = {} :: { Vector3 }

local function kume(ad: string): Model
	local m = Instance.new("Model")
	m.Name = ad
	m.ModelStreamingMode = Enum.ModelStreamingMode.Default
	m.Parent = KOK
	return m
end

local TEMA: { [string]: any } = {
	ana = { duvar = R(236, 222, 196), cati = { R(176, 58, 46), R(52, 92, 152) }, tahta = R(98, 66, 46), tas = R(150, 146, 142), cati_m = M.RoofShingles, duvar_m = M.Concrete },
	kar = { duvar = R(150, 108, 74), cati = { R(236, 244, 250), R(74, 106, 140) }, tahta = R(82, 58, 44), tas = R(130, 140, 152), cati_m = M.Snow, duvar_m = M.WoodPlanks },
	col = { duvar = R(230, 198, 142), cati = { R(204, 116, 62), R(46, 132, 140) }, tahta = R(134, 90, 56), tas = R(216, 182, 126), cati_m = M.Fabric, duvar_m = M.Sandstone, duz = true },
	orman = { duvar = R(134, 98, 62), cati = { R(74, 142, 66), R(48, 116, 82) }, tahta = R(86, 60, 42), tas = R(118, 128, 108), cati_m = M.LeafyGrass, duvar_m = M.WoodPlanks, ayak = 5 },
	mantar = { duvar = R(238, 226, 210), cati = { R(172, 74, 196), R(86, 104, 224) }, tahta = R(112, 84, 120), tas = R(132, 116, 150), cati_m = M.Fabric, duvar_m = M.Fabric, mantar = true },
	guz = { duvar = R(232, 206, 160), cati = { R(214, 122, 44), R(160, 66, 42) }, tahta = R(104, 68, 42), tas = R(152, 136, 118), cati_m = M.RoofShingles, duvar_m = M.Plaster },
}

local function pencere(m: Model, c: CFrame)
	local p = P.kutu(m, V(2.4, 2.6, 0.3), c, R(255, 214, 138), M.Neon)
	p.Name = "Pencere"
	p:AddTag("GeceIsik")
	P.kutu(m, V(2.8, 0.35, 0.5), c * C(0, -1.45, 0), R(98, 66, 46), M.Wood)
	P.kutu(m, V(0.25, 2.6, 0.42), c, R(98, 66, 46), M.Wood)
end

local function ev(m: Model, c: CFrame, t: any, tur: number, gen: number, der: number, kat: number)
	local yuk = 9 * kat
	if t.mantar then -- mantar ev
		local g = gen * 0.95
		P.silindir(m, yuk + 1, g, c * C(0, yuk / 2, 0), t.duvar, t.duvar_m)
		local ren = t.cati[tur % 2 + 1]
		for i = 0, 3 do
			P.silindir(m, 2.2, g * (1.75 - i * 0.4), c * C(0, yuk + 1 + i * 2, 0), ren:Lerp(R(255, 255, 255), i * 0.05), t.cati_m)
		end
		for i = 0, 6 do
			P.top(m, 1.8, c * A(0, i * 0.9, 0) * C(0, yuk + 2.6, g * 0.78), R(250, 244, 236), M.SmoothPlastic)
		end
		P.kutu(m, V(3.6, 6.4, 1), c * C(0, 3.2, -g / 2 + 0.1), t.tahta, M.WoodPlanks)
		pencere(m, c * A(0, 1.1, 0) * C(0, 5, -g / 2 - 0.05))
		pencere(m, c * A(0, -1.1, 0) * C(0, 5, -g / 2 - 0.05))
		return
	end
	local ay = t.ayak or 0
	if ay > 0 then
		for _, q in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
			P.kutu(m, V(1.2, ay + 2, 1.2), c * C(q[1] * (gen / 2 - 0.8), ay / 2 - 1, q[2] * (der / 2 - 0.8)), t.tahta, M.Wood)
		end
		for i = 1, 5 do
			P.kutu(m, V(4, 0.5, 1.4), c * C(0, ay - i * 1, -der / 2 - i * 1.3), t.tahta, M.WoodPlanks)
		end
	end
	local z = c * C(0, ay, 0)
	P.kutu(m, V(gen + 1, 1.2, der + 1), z * C(0, 0.1, 0), if ay > 0 then t.tahta else t.tas, if ay > 0 then M.WoodPlanks else M.Cobblestone)
	-- duvarlar (kapı boşluğu önde)
	local d, dm = t.duvar, t.duvar_m
	P.kutu(m, V(gen, yuk, 0.8), z * C(0, yuk / 2 + 0.6, der / 2), d, dm)
	P.kutu(m, V(0.8, yuk, der), z * C(gen / 2, yuk / 2 + 0.6, 0), d, dm)
	P.kutu(m, V(0.8, yuk, der), z * C(-gen / 2, yuk / 2 + 0.6, 0), d, dm)
	local yan = (gen - 4.4) / 2
	P.kutu(m, V(yan, yuk, 0.8), z * C(-(gen + 4.4) / 4, yuk / 2 + 0.6, -der / 2), d, dm)
	P.kutu(m, V(yan, yuk, 0.8), z * C((gen + 4.4) / 4, yuk / 2 + 0.6, -der / 2), d, dm)
	P.kutu(m, V(4.4, yuk - 7.4, 0.8), z * C(0, (yuk + 7.4) / 2 + 0.6, -der / 2), d, dm)
	-- ahşap iskelet
	for _, q in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
		P.kutu(m, V(1.1, yuk + 0.2, 1.1), z * C(q[1] * gen / 2, yuk / 2 + 0.6, q[2] * der / 2), t.tahta, M.Wood)
	end
	for _, s in { 1, -1 } do
		P.kutu(m, V(gen + 0.6, 0.9, 1), z * C(0, yuk + 0.4, s * der / 2), t.tahta, M.Wood)
		P.kutu(m, V(1, 0.9, der + 0.6), z * C(s * gen / 2, yuk + 0.4, 0), t.tahta, M.Wood)
		P.kutu(m, V(0.7, 7.4, 1), z * C(s * 2.4, 4.2, -der / 2), t.tahta, M.Wood)
	end
	for k = 0, kat - 1 do
		for _, s in { 1, -1 } do
			pencere(m, z * C(s * (gen / 2 - 3), 5 + k * 8.6, -der / 2 - 0.35))
			pencere(m, z * A(0, s * PI / 2, 0) * C(0, 5 + k * 8.6, -gen / 2 - 0.35))
		end
	end
	local ren = t.cati[tur % 2 + 1]
	if t.duz then
		P.kutu(m, V(gen + 1.4, 1, der + 1.4), z * C(0, yuk + 1, 0), d, dm)
		for _, s in { 1, -1 } do
			P.kutu(m, V(gen + 1.6, 1.6, 0.8), z * C(0, yuk + 2, s * (der / 2 + 0.4)), d, dm)
			P.kutu(m, V(0.8, 1.6, der + 1.6), z * C(s * (gen / 2 + 0.4), yuk + 2, 0), d, dm)
		end
		P.kama(m, V(gen, 3, 5), z * C(0, 7.4 + 0.8, -der / 2 - 2.6) * A(0, PI, 0) * A(0, PI, 0), ren, M.Fabric)
		P.yumru(m, V(gen * 0.6, 6, gen * 0.6), z * C(0, yuk + 1.6, 0), ren, M.Fabric)
	else
		local ch = gen * 0.46
		for _, s in { 1, -1 } do
			-- kama: dik yüzü ortada, eğimi dışa
			P.kama(m, V(der + 3, ch, gen / 2 + 1.4), z * C(s * (gen / 4 + 0.7), yuk + 0.8 + ch / 2, 0) * A(0, -s * PI / 2, 0), ren, t.cati_m)
		end
		P.kutu(m, V(0.9, 0.9, der + 3.6), z * C(0, yuk + 0.9 + ch, 0), t.tahta, M.Wood)
		P.kutu(m, V(2.2, ch + 3, 2.2), z * C(gen * 0.28, yuk + ch * 0.6 + 1, der * 0.22), t.tas, M.Cobblestone)
		local du = P.kutu(m, V(1.4, 0.4, 1.4), z * C(gen * 0.28, yuk + ch * 1.1 + 2.6, der * 0.22), R(40, 36, 36), M.Slate)
		local e = Instance.new("Smoke")
		e.Opacity, e.RiseVelocity, e.Size = 0.08, 5, 1.5
		e.Color = R(200, 196, 192)
		e.Parent = du
	end
	-- iç
	P.kutu(m, V(3, 1.6, 4.4), z * C(gen / 2 - 2.4, 1.4, der / 2 - 3), R(188, 48, 44), M.Fabric)
	P.kutu(m, V(3, 2.2, 2.4), z * C(-gen / 2 + 2.4, 1.8, der / 2 - 2.2), t.tahta, M.WoodPlanks)
	local l = P.kutu(m, V(0.9, 0.9, 0.9), z * C(0, yuk - 1.4, 0), R(255, 212, 138), M.Neon)
	P.isik(l, R(255, 200, 130), 24, 1)
end

local function tezgah(m: Model, c: CFrame, a: Color3, b: Color3)
	P.kutu(m, V(9, 0.6, 4), c * C(0, 3, 0), R(166, 116, 70), M.WoodPlanks)
	P.kutu(m, V(8.6, 2.8, 0.4), c * C(0, 1.5, -1.8), R(140, 96, 58), M.WoodPlanks)
	for _, q in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
		P.kutu(m, V(0.5, 8.6, 0.5), c * C(q[1] * 4.3, 4.3, q[2] * 1.9), R(98, 66, 46), M.Wood)
	end
	for i = 0, 5 do
		P.kutu(m, V(1.6, 0.4, 6), c * C(-4 + i * 1.6, 8.7, -0.4) * A(-0.22, 0, 0), if i % 2 == 0 then a else b, M.Fabric)
	end
	for i = 0, 4 do
		P.top(m, 1, c * C(-3.4 + i * 1.7, 3.7, 0.2), ({ R(214, 60, 48), R(240, 170, 60), R(110, 170, 70), R(160, 90, 190), R(240, 214, 120) })[i + 1], M.SmoothPlastic)
	end
end

local function ejderHeykeli(m: Model, c: CFrame)
	local t = R(126, 128, 142)
	P.silindir(m, 2, 17, c * C(0, 1, 0), R(156, 152, 148), M.Cobblestone)
	P.silindir(m, 2, 12, c * C(0, 3, 0), R(136, 132, 132), M.Slate)
	-- kıvrılan gövde
	local onc = nil :: Vector3?
	for i = 0, 26 do
		local u = i / 26
		local a = u * 9.4
		local r = 3.6 * (1 - u * 0.55)
		local p = V(math.cos(a) * r, 5 + u * 14, math.sin(a) * r)
		if onc then
			local o = onc :: Vector3
			P.kutu(m, V(2.4 - u * 0.7, 2.4 - u * 0.7, (p - o).Magnitude + 0.9), c * CFrame.lookAt((p + o) / 2, p), t:Lerp(R(170, 176, 196), u), M.Slate)
			if i % 2 == 0 then
				P.kama(m, V(0.5, 1.3, 1.2), c * CFrame.lookAt((p + o) / 2, p) * C(0, 1.7 - u * 0.4, 0), R(222, 164, 66), M.Metal)
			end
		end
		onc = p
	end
	local b = c * C(1.4, 20.2, -1.6)
	P.kutu(m, V(2.6, 2.2, 3.2), b, t, M.Slate)
	P.kutu(m, V(1.8, 1.1, 2.2), b * C(0, -0.3, -2.4), t, M.Slate)
	for _, s in { 1, -1 } do
		P.kutu(m, V(0.4, 0.4, 2.8), b * C(s * 0.9, 1.6, 1.2) * A(0.5, s * 0.3, 0), R(232, 220, 190), M.Limestone)
		P.top(m, 0.55, b * C(s * 1.2, 0.5, -1.1), R(255, 128, 48), M.Neon)
		P.kama(m, V(0.4, 7, 9), c * C(s * 3.4, 15, 2) * A(0, s * 1.15, s * -0.5), R(104, 106, 122), M.Slate)
	end
	local k = P.top(m, 2, b * C(0, -0.6, -4.6), R(255, 116, 40), M.Neon)
	P.isik(k, R(255, 130, 60), 46, 2)
	P.ates(k, 2.6)
end

local function kuyu(m: Model, c: CFrame, t: any)
	P.silindir(m, 3, 8, c * C(0, 1.5, 0), t.tas, M.Cobblestone)
	P.silindir(m, 0.4, 6.4, c * C(0, 2.9, 0), R(58, 138, 176), M.Glass)
	for _, s in { 1, -1 } do
		P.kutu(m, V(0.6, 8, 0.6), c * C(s * 3.4, 5, 0), t.tahta, M.Wood)
		P.kama(m, V(7, 2.4, 4.4), c * C(s * 2.2, 10, 0) * A(0, -s * PI / 2, 0), t.cati[1], t.cati_m)
	end
	P.kutu(m, V(6.6, 0.5, 0.5), c * C(0, 7.6, 0), t.tahta, M.Wood)
end

local function degirmen(m: Model, c: CFrame)
	for i = 0, 4 do
		P.silindir(m, 5.2, 15 - i * 1.7, c * C(0, 2.6 + i * 5, 0), R(236, 222, 198), M.Plaster)
	end
	for i = 0, 3 do
		P.silindir(m, 2, 9.6 - i * 2.4, c * C(0, 27 + i * 2, 0), R(176, 84, 44), M.RoofShingles)
	end
	P.kutu(m, V(3.8, 6.6, 1), c * C(0, 3.4, -7.2), R(104, 68, 42), M.WoodPlanks)
	local g = Instance.new("Model")
	g.Name = "Kanatlar"
	local me = P.silindir(g, 2.4, 1.6, c * C(0, 22, -6.2) * A(PI / 2, 0, 0), R(80, 56, 40), M.Wood)
	g.PrimaryPart = me
	for i = 0, 3 do
		local q = c * C(0, 22, -7) * A(0, 0, i * PI / 2)
		P.kutu(g, V(0.7, 14, 0.5), q * C(0, 7, 0), R(104, 68, 42), M.Wood).CanCollide = false
		P.kutu(g, V(3.4, 11, 0.2), q * C(1.9, 8, 0), R(244, 236, 220), M.Fabric).CanCollide = false
	end
	g:AddTag("Degirmen")
	g:SetAttribute("Yon", c * C(0, 22, -7))
	g.Parent = m
end

local HIZMET = { dukkan = true, ors = true, sifa = true, kazan = true }
local Koyluler = require(Ortak:WaitForChild("Veri"):WaitForChild("Koyluler") :: ModuleScript) :: { any }

local function yolAci(s: any): { number }
	local o = {}
	for _, q in D.yollar do
		if math.abs(q[1] - s.x) + math.abs(q[2] - s.z) < 1 then
			table.insert(o, math.atan2(q[4] - q[2], q[3] - q[1]))
		elseif math.abs(q[3] - s.x) + math.abs(q[4] - s.z) < 1 then
			table.insert(o, math.atan2(q[2] - q[4], q[1] - q[3]))
		end
	end
	return o
end

local function koy(s: any)
	local m = kume(s.key)
	local t = TEMA[s.tema]
	local o = C(s.x, s.y, s.z)
	local ana = s.key == "home"
	local yol = yolAci(s)
	local ev_r = if ana then { 62, 104 } else { 54 }
	local tur = 0
	for h, r in ev_r do
		local n = if h == 1 then (if ana then 9 else 8) else 14
		for i = 1, n do
			local a = i / n * 2 * PI + h * 0.2
			local uy = true
			for _, y in yol do
				if math.abs(O.acifark(a, y)) * r < 17 then
					uy = false
				end
			end
			if uy then
				tur += 1
				local q = O.hash2(i, h, #s.key)
				local cf = o * C(math.cos(a) * r, 0, math.sin(a) * r)
				-- kapı (-Z) köy meydanına baksın
				local yuz = CFrame.lookAt(cf.Position, V(s.x, s.y, s.z))
				ev(m, yuz, t, tur, 15 + math.floor(q * 3) * 2, 13 + math.floor(q * 7) % 3 * 2, if ana and i % 3 == 0 then 2 else 1)
				Arazi.nefes()
			end
		end
	end
	-- meydan
	if ana then
		ejderHeykeli(m, o * C(0, 0, 0))
		for i = 0, 11 do
			local a = i / 12 * 2 * PI + 0.13
			local f = N.kur("lantern", o * C(math.cos(a) * 34, 0, math.sin(a) * 34) * A(0, -a, 0), m)
			f:SetAttribute("Sabit", true)
		end
	else
		kuyu(m, o, t)
		for i = 0, 6 do
			local a = i / 7 * 2 * PI + 0.3
			N.kur("lantern", o * C(math.cos(a) * 26, 0, math.sin(a) * 26) * A(0, -a, 0), m)
		end
	end
	-- köylüler ve tezgâhları
	local ci = 0
	for _, n in Koyluler do
		if (n.koy or "home") == s.key then
			ci += 1
			local a = math.atan2(n.z, n.x)
			local r = if ana then 24 + (ci % 2) * 6 else 19
			local yer = o * C(math.cos(a) * r, 0, math.sin(a) * r)
			local bak = CFrame.lookAt(yer.Position, V(s.x, s.y, s.z))
			Y.npcYer[n.key] = bak
			local arka = bak * C(0, 0, 6)
			for _, hz in n.hizmet or {} do
				if hz == "dukkan" then
					tezgah(m, bak * C(0, 0, -3.6), R(206, 62, 50), R(246, 238, 222))
				elseif hz == "ors" then
					N.kur("anvil", bak * C(5, 0, 0), m)
					N.kur("furnace", arka * C(-2, 0, 2), m)
				elseif hz == "sifa" or hz == "kazan" then
					N.kur("cauldron", bak * C(5.4, 0, 1), m)
					tezgah(m, arka, R(70, 150, 96), R(246, 238, 222))
				end
			end
		end
	end
	local bo = o * A(0, 0.6, 0)
	N.kur("workbench", bo * C(-14, 0, 16), m)
	N.kur("campfire", bo * C(-9, 0, -17), m)
	N.kur("barrel", bo * C(15, 0, 15), m)
	N.kur("crate", bo * C(18.6, 0, 14), m)
	if not ana then
		N.kur("furnace", bo * C(17, 0, -13), m)
	end
	if s.tema == "guz" then
		degirmen(m, o * C(-30, 0, 74) * A(0, 0.4, 0))
		for i = 0, 5 do
			N.kur("hay", o * C(-10 + i * 4.2 + (i % 2), 0, 76), m)
		end
	elseif s.tema == "col" then
		P.silindir(m, 0.5, 34, o * C(-20, 0.2, 72), R(52, 150, 176), M.Glass)
	end
	-- çit ve kapı rünleri: köyü gösteren taş dikitler
	local n = if ana then 30 else 20
	for i = 1, n do
		local a = i / n * 2 * PI
		local uy = true
		for _, y in yol do
			if math.abs(O.acifark(a, y)) * s.r < 13 then
				uy = false
			end
		end
		if uy then
			local x, z = s.x + math.cos(a) * (s.r - 3), s.z + math.sin(a) * (s.r - 3)
			local c = C(x, Arazi.yer(x, z) - 0.6, z) * A(0, -a, 0)
			P.kutu(m, V(2.4, 6.4, 3.2), c * C(0, 3.2, 0), t.tas, M.Cobblestone)
			local r = P.kutu(m, V(0.3, 2.6, 0.9), c * C(-1.2, 3.8, 0), R(110, 214, 255), M.Neon)
			if i % 3 == 0 then
				P.isik(r, R(110, 214, 255), 14, 0.9)
			end
		end
	end
	for _, y in yol do -- köy kapıları
		local x, z = s.x + math.cos(y) * (s.r - 2), s.z + math.sin(y) * (s.r - 2)
		local c = C(x, Arazi.yer(x, z) - 0.5, z) * A(0, -y + PI / 2, 0)
		for _, q in { 1, -1 } do
			P.kutu(m, V(3, 15, 3), c * C(q * 9, 7.5, 0), t.tas, M.Cobblestone)
			local f = P.kutu(m, V(1.6, 1.8, 1.6), c * C(q * 9, 16, 0), R(255, 176, 80), M.Neon)
			P.isik(f, R(255, 176, 90), 26, 1.4)
			P.ates(f, 1.5)
		end
		P.kutu(m, V(21, 1.8, 2), c * C(0, 13.5, 0), t.tahta, M.Wood)
		P.kutu(m, V(9, 3.4, 0.5), c * C(0, 11, 0), t.cati[1], M.Fabric)
	end
end

-- ── demiryolu ──
local function istasyon(d: any)
	local H = D.hat
	local m = kume(d.key)
	local p = H.yer(d.s - 28)
	local yon = H.yer(d.s - 27) - H.yer(d.s - 29)
	local c = CFrame.lookAt(p, p + yon) * C(0, -0.2, 0)
	local boy = 104
	P.kutu(m, V(15, 1.6, boy), c * C(13, 0.4, 0), R(176, 166, 152), M.Concrete)
	P.kutu(m, V(0.8, 0.3, boy), c * C(6.2, 1.3, 0), R(250, 206, 84), M.SmoothPlastic)
	for i = -4, 4 do -- ayaklar
		local w = c * C(13, 0, i * 12)
		local y = Arazi.yer(w.X, w.Z)
		local h = w.Y - y + 2
		if h > 1 then
			P.kutu(m, V(3, h, 3), C(w.X, y + h / 2 - 2, w.Z) * c.Rotation, R(150, 140, 128), M.Brick)
		end
	end
	for i = -3, 3 do
		P.kutu(m, V(0.8, 10, 0.8), c * C(17, 6, i * 13), R(92, 38, 34), M.Metal)
		P.kutu(m, V(0.8, 10, 0.8), c * C(10, 6, i * 13), R(92, 38, 34), M.Metal)
		local l = P.kutu(m, V(1, 0.5, 3), c * C(13.4, 10.2, i * 13), R(255, 220, 150), M.Neon)
		P.isik(l, R(255, 214, 146), 24, 1.1)
	end
	P.kutu(m, V(13, 0.6, 88), c * C(13.4, 11.3, 0), R(126, 38, 36), M.Metal)
	P.kutu(m, V(9, 0.6, 88), c * C(13.4, 11.9, 0), R(40, 36, 40), M.Metal)
	-- tabela
	local tb = P.kutu(m, V(0.5, 3.4, 20), c * C(17.4, 7.4, 0), R(34, 58, 74), M.SmoothPlastic)
	for _, yuz in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local g = Instance.new("SurfaceGui")
		g.Face = yuz
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 30
		local tx = Instance.new("TextLabel")
		tx.Size = UDim2.fromScale(1, 1)
		tx.BackgroundTransparency = 1
		tx.Text = d.ad
		tx.TextColor3 = R(255, 238, 206)
		tx.Font = Enum.Font.FredokaOne
		tx.TextScaled = true
		tx.Parent = g
		g.Parent = tb
	end
	-- merdiven: perondan yere
	for k, uc in { 1, -1 } do
		local bas = c * C(13, 1.2, uc * (boy / 2))
		local h = bas.Y - Arazi.yer(bas.X, bas.Z)
		local n = math.clamp(math.ceil(h / 1.5) + 2, 2, 44)
		for i = 1, n do
			local w = bas * C(0, -i * 1.5, uc * i * 1.9)
			if w.Y > Arazi.yer(w.X, w.Z) - 2.4 then
				P.kutu(m, V(9, 1.6, 2.4), w, R(160, 150, 138), M.Concrete)
			end
		end
	end
	Y.gar[d.key] = c * C(13, 4.4, 0)
end
Y.gar = {} :: { [string]: CFrame }

local function demiryolu()
	local H = D.hat
	local m = kume("Demiryolu")
	local ray, trav = R(120, 116, 120), R(104, 76, 56)
	for i = 0, H.n - 2, 2 do
		local a, b = H.yer(i * H.ds), H.yer((i + 2) * H.ds)
		local L = (b - a).Magnitude + 0.5
		local c = CFrame.lookAt((a + b) / 2, b)
		P.kutu(m, V(9, 1.6, L), c * C(0, -2, 0), R(172, 158, 140), M.Brick)
		for _, s in { 1, -1 } do
			P.kutu(m, V(0.5, 0.7, L), c * C(s * 2.4, -0.55, 0), ray, M.Metal)
			P.kutu(m, V(0.6, 1.1, L), c * C(s * 4.3, -0.9, 0), R(152, 138, 122), M.Brick)
			P.kutu(m, V(6.6, 0.4, 1.4), c * C(0, -1.05, s * 4), trav, M.Wood)
		end
		if i % 6 == 0 then
			local y = Arazi.yer(a.X, a.Z)
			local h = a.Y - 2.8 - y + 6
			if h > 7 then
				local k = CFrame.lookAt(V(a.X, y - 6 + h / 2, a.Z), V(b.X, y - 6 + h / 2, b.Z))
				P.kutu(m, V(6.4, h, 4), k, R(164, 150, 132), M.Brick)
				P.kutu(m, V(8.6, 1.6, 6), k * C(0, h / 2 - 0.6, 0), R(142, 128, 112), M.Brick)
				-- kemer: iki yana kama
				for _, s in { 1, -1 } do
					P.kama(m, V(6, 7, 9), k * C(0, h / 2 - 4.6, s * 6.4) * A(PI, if s == 1 then 0 else PI, 0), R(158, 144, 126), M.Brick)
				end
			end
		end
		Arazi.nefes()
	end
	for _, d in H.duraklar do
		istasyon(d)
		Arazi.nefes()
	end
end

-- ── küçük yerler ──
local function kamp(s: any)
	local m = kume(s.key)
	local o = C(s.x, s.y, s.z)
	local ren = { R(206, 122, 52), R(76, 122, 168), R(70, 140, 84), R(146, 92, 190), R(88, 176, 150) }
	for i = 0, 2 do
		local a = i * 2.09 + 0.5
		local c = CFrame.lookAt((o * C(math.cos(a) * 19, 0, math.sin(a) * 19)).Position, o.Position)
		local r = ren[(tonumber(s.key:sub(-1)) or 0) + 1]
		for _, q in { 1, -1 } do
			P.kama(m, V(13, 7.6, 5.4), c * C(q * 2.7, 3.8, 0) * A(0, -q * PI / 2, 0), r:Lerp(R(255, 255, 255), if q > 0 then 0.08 else 0), M.Fabric)
		end
		P.kutu(m, V(3.4, 5, 0.2), c * C(0, 2.5, -6.55), R(44, 32, 30), M.Fabric)
	end
	N.kur("campfire", o, m)
	N.kur("workbench", o * C(9, 0, -9) * A(0, 0.8, 0), m)
	N.kur("barrel", o * C(-10, 0, -8), m)
	N.kur("crate", o * C(-13.6, 0, -8.6), m)
	table.insert(Y.sandik, (o * C(11, 0, 8)).Position)
	if s.key == "camp4" then
		Y.ruzgar(m, o * C(0, 0, -26), "Gökadalara yüksel", V(D.adalar[1].x + 10, D.adalar[1].y + 5, D.adalar[1].z + 20))
	end
end

--- rüzgâr halkası: dokunan oyuncuyu taşır
Y.ruzgarlar = {} :: { any }
function Y.ruzgar(m: Instance, c: CFrame, yazi: string, hedef: Vector3)
	P.silindir(m, 0.8, 12, c * C(0, 0.3, 0), R(120, 132, 142), M.Slate)
	local h = P.silindir(m, 0.3, 10, c * C(0, 0.8, 0), R(140, 240, 226), M.Neon)
	h.Transparency = 0.35
	P.isik(h, R(140, 240, 226), 30, 1.6)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(R(170, 255, 240))
	e.LightEmission = 0.8
	e.Speed = NumberRange.new(16, 26)
	e.Lifetime = NumberRange.new(1.4, 2.2)
	e.Rate = 26
	e.Size = NumberSequence.new(0.7, 0)
	e.EmissionDirection = Enum.NormalId.Right
	e.Parent = h
	table.insert(Y.ruzgarlar, { p = c.Position, h = hedef, ad = yazi })
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText = yazi, "Rüzgâr Halkası"
	pr.HoldDuration, pr.MaxActivationDistance = 0.25, 12
	pr.RequiresLineOfSight = false
	pr:SetAttribute("Tur", "ruzgar")
	pr:SetAttribute("Hedef", hedef)
	pr:AddTag("Istem")
	pr.Parent = h
end

local function adalar()
	local m = kume("Gokadalar")
	for i, a in D.adalar do
		local y = Arazi.yer(a.x, a.z, a.y + 60)
		if y < a.y - 30 then
			y = a.y
		end
		local s = D.adalar[i % #D.adalar + 1]
		local yon = V(s.x - a.x, 0, s.z - a.z).Unit
		local p = V(a.x, 0, a.z) + yon * a.r * 0.55
		Y.ruzgar(m, C(p.X, Arazi.yer(p.X, p.Z, a.y + 60), p.Z), if i == #D.adalar then "Büyük adaya dön" else "Sonraki adaya geç", V(s.x, s.y + 6, s.z))
		if i == 1 then
			local q = V(a.x, 0, a.z) - yon * a.r * 0.6
			Y.ruzgar(m, C(q.X, Arazi.yer(q.X, q.Z, a.y + 60), q.Z), "Yere in", V(D.yer.camp4.x + 6, D.yer.camp4.y + 5, D.yer.camp4.z - 12))
			local t = C(a.x, y - 0.5, a.z)
			for k = 0, 7 do -- yıkık tapınak
				local h = 12 + (k * 5) % 9
				P.silindir(m, h, 3, t * A(0, k * PI / 4, 0) * C(0, h / 2, 18), R(222, 216, 204), M.Marble)
			end
			P.silindir(m, 1, 30, t * C(0, 0.4, 0), R(206, 200, 190), M.Marble)
		end
		table.insert(Y.sandik, V(a.x - yon.X * 8, y, a.z - yon.Z * 8))
		N.kur(if i % 2 == 0 then "gemcluster" else "crystal", C(a.x + 9, Arazi.yer(a.x + 9, a.z + 6, a.y + 60) - 0.4, a.z + 6), m)
	end
end

local function kule(s: any)
	local m = kume(s.key)
	local o = C(s.x, s.y, s.z)
	local t = if s.b == 8 then R(120, 104, 140) else R(140, 136, 130)
	for k = 0, 6 do
		for i = 0, 9 do
			local yik = k > 3 and (i * 7 + k * 3) % 10 < (k - 3) * 3
			if not (k < 2 and i == 0) and not yik then
				P.kutu(m, V(7, 4.2, 2.4), o * A(0, i * PI / 5, 0) * C(0, 2 + k * 4.2, 10), t:Lerp(R(90, 110, 80), O.hash2(i, k, 3) * 0.35), M.Cobblestone)
			end
		end
	end
	for k = 0, 22 do -- sarmal basamak
		P.kutu(m, V(4.6, 0.8, 3), o * A(0, k * 0.36, 0) * C(0, 1 + k * 0.95, 6.8), R(120, 88, 58), M.WoodPlanks)
	end
	P.silindir(m, 0.8, 11, o * C(-3, 21.6, -3), R(120, 88, 58), M.WoodPlanks)
	N.kur("torch", o * C(-3, 22, -3), m)
	table.insert(Y.sandik, (o * C(-4.4, 22, -1.4)).Position)
	table.insert(Y.sandik, (o * C(0, 0.4, 0)).Position)
end

local function kemik(s: any)
	local m = kume(s.key)
	local o = C(s.x, s.y - 2, s.z) * A(0, O.hash2(s.x, s.z, 2) * 6.28, 0)
	local k = R(236, 226, 204)
	for i = 0, 15 do -- omurga ve kaburga
		local z = -34 + i * 4.6
		local y = 11 + math.sin(i / 15 * PI) * 7 - math.max(0, i - 10) * 1.9
		P.kutu(m, V(3.2, 3, 4.2), o * C(0, y, z), k, M.Limestone)
		P.kama(m, V(1, 3.4, 2.6), o * C(0, y + 3, z), k, M.Limestone)
		if i > 2 and i < 11 then
			local w = 7 + math.sin((i - 2) / 9 * PI) * 7
			for _, q in { 1, -1 } do
				P.kutu(m, V(1.4, w + 3, 1.6), o * C(q * w * 0.55, y - 1 - w * 0.16, z) * A(0, 0, q * 1.05), k, M.Limestone)
				P.kutu(m, V(1.2, y + 1, 1.4), o * C(q * (w + 1.2), y / 2 - 2, z) * A(0, 0, q * -0.12), k, M.Limestone)
			end
		end
	end
	local b = o * C(0, 9, -45)
	P.kutu(m, V(10, 7, 11), b, k, M.Limestone)
	P.kutu(m, V(7, 3.4, 10), b * C(0, -1.4, -9.6), k, M.Limestone)
	P.kutu(m, V(6.4, 1.8, 13), b * C(0, -5, -6.4) * A(0.16, 0, 0), k, M.Limestone)
	for _, q in { 1, -1 } do
		P.top(m, 3, b * C(q * 3.6, 1.6, -4.6), R(40, 30, 40), M.Slate)
		P.kutu(m, V(1.6, 1.6, 13), b * C(q * 4, 5.4, 7) * A(0.5, q * 0.35, 0), k:Lerp(R(120, 100, 90), 0.4), M.Limestone)
		for i = 0, 4 do
			P.kama(m, V(0.7, 1.8, 0.9), b * C(q * 2.8, -3.6, -6 - i * 1.9) * A(PI, 0, 0), k, M.Limestone)
		end
	end
	table.insert(Y.sandik, (o * C(0, 3, -6)).Position)
	for i = 0, 5 do
		N.kur(if s.b == 9 then "emberbloom" else "gemcluster", C(0, 0, 0) + V(s.x + math.cos(i) * 24, Arazi.yer(s.x + math.cos(i) * 24, s.z + math.sin(i) * 24) - 0.3, s.z + math.sin(i) * 24), m)
	end
end

local ARENA: { [string]: any } = {
	arena_ice = { R(150, 198, 224), R(196, 232, 250), M.Ice, R(127, 227, 255) },
	arena_sand = { R(208, 170, 104), R(232, 200, 134), M.Sandstone, R(47, 240, 216) },
	arena_fire = { R(66, 58, 64), R(92, 74, 74), M.Basalt, R(255, 122, 26) },
	arena_moon = { R(102, 100, 132), R(150, 148, 178), M.Slate, R(255, 80, 96) },
	arena_sky = { R(60, 72, 84), R(86, 108, 118), M.Slate, R(61, 255, 224) },
}
local function arena(s: any)
	local m = kume(s.key)
	local o = C(s.x, s.y, s.z)
	local a, b, mal, isik = table.unpack(ARENA[s.key])
	P.silindir(m, 0.8, s.r * 1.5, o * C(0, 0.1, 0), a, mal)
	P.silindir(m, 0.9, s.r * 0.9, o * C(0, 0.15, 0), b, mal)
	P.silindir(m, 1, s.r * 0.36, o * C(0, 0.2, 0), a, mal)
	for i = 0, 11 do
		local c = o * A(0, i / 12 * 2 * PI + 0.26, 0) * C(0, 0, s.r * 0.86)
		local h = 18 + (i * 7) % 11
		if s.key == "arena_ice" then
			P.kutu(m, V(5, h, 5), c * C(0, h / 2 - 2, 0) * A(0.12, 0.7, 0.1), b, M.Glass).Transparency = 0.15
			P.kutu(m, V(3, h * 0.6, 3), c * C(4, h * 0.3 - 1, 1) * A(-0.2, 0.3, 0.2), a, M.Ice)
		elseif s.key == "arena_sky" then
			P.kutu(m, V(5, h, 5), c * C(0, h / 2 + (i % 3) * 3, 0) * A(0.2 * (i % 3 - 1), 0.5, 0.15), a, mal)
		else
			P.kutu(m, V(5.6, h, 5.6), c * C(0, h / 2, 0), a, mal)
			P.kutu(m, V(7.4, 2, 7.4), c * C(0, h + 0.6, 0), b, mal)
			P.kutu(m, V(7.4, 2, 7.4), c * C(0, 1, 0), b, mal)
		end
		if i % 2 == 0 then
			local l = P.kutu(m, V(1, 3, 0.4), c * C(0, 7, -3), isik, M.Neon)
			P.isik(l, isik, 30, 1.6)
		end
	end
	local su = N.kur("altar", o * C(0, 0, s.r * 0.6), m)
	su:SetAttribute("Sunak", s.key)
	su:SetAttribute("Sabit", true)
	local g = su:FindFirstChild("Goz") :: BasePart
	g.Color = isik;
	(g:FindFirstChildWhichIsA("PointLight") :: PointLight).Color = isik
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText, pr.ObjectText = "Devi çağır", s.ad .. " Sunağı"
	pr.HoldDuration, pr.MaxActivationDistance = 0.4, 16
	pr.RequiresLineOfSight = false
	pr:SetAttribute("Tur", "sunak")
	pr:SetAttribute("Yer", s.key)
	pr:AddTag("Istem")
	pr.Parent = g
	Y.sunak[s.key] = su
	if s.key == "arena_moon" then -- gözlemevi kubbesi
		local c = o * C(0, 0, -s.r * 1.02)
		P.silindir(m, 16, 26, c * C(0, 8, 0), a, M.Brick)
		P.yumru(m, V(27, 24, 27), c * C(0, 16, 0), R(70, 82, 120), M.Metal)
		P.silindir(m, 22, 4.4, c * C(0, 27, 6) * A(0.8, 0, 0), R(206, 160, 72), M.Metal)
	end
end

local function rampa(s: any)
	local m = kume(s.key)
	local o = C(s.x, s.y, s.z)
	P.silindir(m, 2, 56, o * C(0, 0.6, 0), R(120, 120, 126), M.Concrete)
	P.silindir(m, 0.4, 40, o * C(0, 1.8, 0), R(236, 176, 60), M.SmoothPlastic)
	P.silindir(m, 0.5, 36, o * C(0, 1.9, 0), R(96, 96, 104), M.Concrete)
	-- iskele kulesi
	local k = o * C(0, 0, 21)
	local ren = R(214, 82, 40)
	for _, q in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
		P.kutu(m, V(1.2, 92, 1.2), k * C(q[1] * 5, 47, q[2] * 5), ren, M.Metal)
	end
	for i = 0, 8 do
		local y = 6 + i * 10
		P.kutu(m, V(11, 0.8, 11), k * C(0, y, 0), R(70, 72, 80), M.DiamondPlate)
		for _, q in { 1, -1 } do
			P.kutu(m, V(0.6, 13.4, 0.6), k * C(q * 5, y + 5, 0) * A(0.82, 0, 0), ren, M.Metal)
			P.kutu(m, V(0.6, 13.4, 0.6), k * C(0, y + 5, q * 5) * A(0, 0, 0.82), ren, M.Metal)
		end
		if i % 2 == 1 then
			P.kutu(m, V(3, 1, 12), k * C(0, y, -9), ren, M.Metal)
		end
		local l = P.kutu(m, V(0.9, 0.9, 0.9), k * C(5.6, y + 1.4, -5.6), R(255, 90, 60), M.Neon)
		P.isik(l, R(255, 110, 70), 16, 1)
	end
	for i = 0, 3 do
		local c = o * A(0, i * PI / 2 + 0.78, 0) * C(0, 0, 46)
		P.kutu(m, V(1.4, 26, 1.4), c * C(0, 13, 0), R(150, 150, 156), M.Metal)
		local l = P.kutu(m, V(6, 3, 1.4), c * C(0, 26, 0), R(255, 246, 220), M.Neon)
		P.isik(l, R(255, 246, 220), 56, 1.6)
	end
	local ku = o * C(-52, 0, -34) * A(0, -0.9, 0)
	ev(m, ku, TEMA.ana, 1, 19, 15, 1)
	P.silindir(m, 14, 11, o * C(48, 7, -40), R(232, 232, 236), M.Metal)
	P.yumru(m, V(11, 6, 11), o * C(48, 14, -40), R(232, 232, 236), M.Metal)
	table.insert(Y.sandik, (o * C(-44, 0, -20)).Position)
end

function Y.kur()
	for _, s in D.yerler do
		if s.tip ~= "durak" then
			Arazi.olunca(s.x, s.z, function()
				-- yerin taştığı komşu parçalar da hazır olsun
				local function hazir(): boolean
					local r = s.r + 10
					return Arazi.hazirMi(s.x - r, s.z - r) and Arazi.hazirMi(s.x + r, s.z - r) and Arazi.hazirMi(s.x - r, s.z + r) and Arazi.hazirMi(s.x + r, s.z + r)
				end
				task.spawn(function()
					while not hazir() do
						task.wait(0.05)
					end
					local ok, h = pcall(function()
						if s.tip == "koy" then
							koy(s)
						elseif s.tip == "kamp" then
							kamp(s)
						elseif s.tip == "kule" then
							kule(s)
						elseif s.tip == "kemik" then
							kemik(s)
						elseif s.tip == "arena" then
							arena(s)
						elseif s.tip == "rampa" then
							rampa(s)
						end
					end)
					if not ok then
						warn("[yapı] " .. s.key .. ": " .. tostring(h))
					end
				end)
			end)
		end
	end
end

function Y.sonra()
	demiryolu()
	adalar()
end
Y.HIZMET = HIZMET

return Y
