--!strict
-- Bütün görsel efektler: sayılar, uyarı halkaları, dalgalar, mermiler, patlamalar, 24 yetenek
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local Ses = require(script.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local TS = game:GetService("TweenService")
local Run = game:GetService("RunService")
local O, D, H = I.O, I.D, I.H
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local M = Enum.Material
local F = {}
F.sallanti = 0 -- kamera sarsıntısı (Kontrol okur)
local KOK = Instance.new("Folder")
KOK.Name = "Efektler"
KOK.Parent = workspace
F.kok = KOK
local TAU = math.pi * 2
local function R(h: any): Color3
	return if type(h) == "string" and #h >= 6 then Color3.fromHex(h) else Color3.fromRGB(255, 200, 140)
end
F.R = R
local BEYAZ = Color3.new(1, 1, 1)

-- ── parça havuzu ──
local havuz: { [string]: { BasePart } } = { k = {}, s = {}, y = {}, c = {} }
local function al(t: string): BasePart
	local p = table.remove(havuz[t])
	if not p then
		if t == "c" then
			p = Instance.new("CornerWedgePart") :: any
		else
			local q = Instance.new("Part")
			q.Shape = if t == "s" then Enum.PartType.Cylinder elseif t == "y" then Enum.PartType.Ball else Enum.PartType.Block
			p = q
		end
		local z = p :: BasePart
		z.Anchored, z.CanCollide, z.CanTouch, z.CanQuery, z.CastShadow = true, false, false, false, false
		z.TopSurface, z.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	end
	local z = p :: BasePart
	z.Name = t
	return z
end
local function birak(p: BasePart)
	for _, o in p:GetChildren() do
		o:Destroy()
	end
	p.Parent = nil
	local l = havuz[p.Name]
	if l and #l < 120 then
		table.insert(l, p)
	else
		p:Destroy()
	end
end
--- parça: tür k|s|y|c
local function pr(t: string, boy: Vector3, cf: CFrame, renk: Color3, mal: Enum.Material?, say: number?): BasePart
	local p = al(t)
	p.Size, p.CFrame, p.Color, p.Material, p.Transparency = boy, cf, renk, mal or M.Neon, say or 0
	p.Parent = KOK
	return p
end
F.pr, F.birak = pr, birak

-- ── zaman çizelgesi ──
type Is = { t: number, s: number, f: (number, number, number) -> (), son: (() -> ())? }
local isler: { Is } = {}
--- süre boyunca her kare f(oran, geçen, dt)
local function yap(sure: number, f: (number, number, number) -> (), son: (() -> ())?)
	if #isler > 260 then
		if son then
			son()
		end
		return
	end
	table.insert(isler, { t = 0, s = sure, f = f, son = son })
end
F.yap = yap
local mermiler: { [number]: any } = {}
local function gecici(l: { BasePart }): () -> ()
	return function()
		for _, p in l do
			birak(p)
		end
	end
end
local function sonra(t: number, f: () -> ())
	task.delay(t, f)
end
local function rnd(a: number, b: number): number
	return a + (b - a) * math.random()
end
local kalite = 1
I.uzerine("ayar", function()
	kalite = I.ayar("efekt", 1) :: number
end)
I.uzerine("kar", function()
	kalite = I.ayar("efekt", 1) :: number
end)

-- ── zemin ──
local isin = RaycastParams.new()
isin.FilterType = Enum.RaycastFilterType.Exclude
isin.IgnoreWater = true
local function suz()
	local l: { Instance } = { KOK, workspace:WaitForChild("Canlilar"), workspace:WaitForChild("Esyalar") }
	for _, p in game:GetService("Players"):GetPlayers() do
		if p.Character then
			table.insert(l, p.Character)
		end
	end
	isin.FilterDescendantsInstances = l
end
suz()
task.spawn(function()
	while true do
		task.wait(1)
		suz()
	end
end)
F.isin = isin
local function zemin(p: Vector3): Vector3
	local c = workspace:Raycast(p + V(0, 9, 0), V(0, -34, 0), isin)
	return if c then V(p.X, c.Position.Y, p.Z) else p
end
F.zemin = zemin

-- ── parçacık ──
local DOKU = { kiv = "rbxasset://textures/particles/sparkles_main.dds", ates = "rbxasset://textures/particles/fire_main.dds", duman = "rbxasset://textures/particles/smoke_main.dds" }
F.DOKU = DOKU
local function sac(p: Vector3, n: number, renk: Color3, o: any?)
	local q = o or {}
	local t = al("k")
	t.Size, t.Transparency, t.CFrame = V(q.en or 1, 0.2, q.en or 1), 1, if q.cf then q.cf else C(p)
	local e = Instance.new("ParticleEmitter")
	e.Texture = DOKU[q.doku or "kiv"]
	e.Color = ColorSequence.new(renk, q.renk2 or renk)
	e.LightEmission = q.isik or 0.8
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, q.boy or 0.8), NumberSequenceKeypoint.new(1, (q.boy or 0.8) * (q.uc or 0)) })
	e.Transparency = NumberSequence.new(q.say or 0, 1)
	e.Lifetime = NumberRange.new((q.omur or 0.7) * 0.6, q.omur or 0.7)
	e.Speed = NumberRange.new((q.hiz or 14) * 0.5, q.hiz or 14)
	e.SpreadAngle = Vector2.new(q.yay or 180, q.yay or 180)
	e.Acceleration = V(0, q.g or -30, 0)
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-120, 120)
	e.Drag = q.suru or 1
	e.Enabled = false
	e.Parent = t
	t.Parent = KOK
	e:Emit(math.max(1, math.floor(n * (0.4 + 0.6 * kalite))))
	sonra((q.omur or 0.7) + 0.3, function()
		birak(t)
	end)
end
F.sac = sac

-- ── yüzen sayılar ──
local function sayi(p: Vector3, yazi: string, renk: Color3, boy: number?, sure: number?)
	local kam = workspace.CurrentCamera
	if kam and (kam.CFrame.Position - p).Magnitude > 220 or I.ayar("sayilar", true) == false then
		return
	end
	local t = al("k")
	t.Size, t.Transparency, t.CFrame = V(0.2, 0.2, 0.2), 1, C(p + V(rnd(-1.2, 1.2), 0, rnd(-1.2, 1.2)))
	local b = Instance.new("BillboardGui")
	b.Size = UDim2.fromOffset(180, 44)
	b.AlwaysOnTop = true
	b.LightInfluence = 0
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextSize = boy or 20
	l.TextColor3 = renk
	l.Text = yazi
	l.TextStrokeTransparency = 0.15
	l.TextStrokeColor3 = Color3.fromRGB(24, 10, 16)
	l.Parent = b
	b.Parent = t
	t.Parent = KOK
	local s = sure or 0.95
	local y0 = b.StudsOffset
	yap(s, function(u)
		b.StudsOffset = y0 + V(0, 1 + 3.4 * (1 - (1 - u) ^ 2), 0)
		l.TextTransparency = math.max(0, u * 2.2 - 1.2)
		l.TextStrokeTransparency = 0.15 + math.max(0, u * 2.2 - 1.2) * 0.85
	end, function()
		birak(t)
	end)
end
F.sayi = sayi
local function salla(g: number, p: Vector3?)
	local k = workspace.CurrentCamera
	if p and k then
		g *= math.clamp(1.3 - (k.CFrame.Position - p).Magnitude / 200, 0, 1)
	end
	F.sallanti = math.max(F.sallanti, g)
end
F.salla = salla

-- ── şekiller ──
--- yerde halka: n parçalık çember
local function halkaPar(n: number, renk: Color3, kal: number, say: number): { BasePart }
	local l = {}
	for i = 1, n do
		l[i] = pr("k", V(1, kal, kal), C(0, -500, 0), renk, M.Neon, say)
	end
	return l
end
local function halkaKoy(l: { BasePart }, c: Vector3, r: number, kal: number, yuk: number, don: number?)
	local n = #l
	local uz = 2 * math.pi * r / n * 1.06
	for i, p in l do
		local a = i / n * TAU + (don or 0)
		p.Size = V(uz, yuk, kal)
		p.CFrame = C(c.X + math.cos(a) * r, c.Y + yuk / 2, c.Z + math.sin(a) * r) * A(0, -a + math.pi / 2, 0)
	end
end
local function sayGor(l: { BasePart }, s: number)
	for _, p in l do
		p.Transparency = s
	end
end
--- yere yapışık disk
local function disk(c: Vector3, r: number, renk: Color3, say: number, yuk: number?): BasePart
	return pr("s", V(yuk or 0.3, r * 2, r * 2), C(c + V(0, 0.16, 0)) * A(0, 0, math.pi / 2), renk, M.Neon, say)
end
local function dalga(c: Vector3, R1: number, sure: number, renk: Color3, yuk: number?)
	local n = math.clamp(math.floor(R1 * 0.9), 14, 36)
	local l = halkaPar(n, renk, 1, 0.1)
	yap(sure, function(u)
		halkaKoy(l, c, math.max(0.5, R1 * (1 - (1 - u) ^ 2)), 1.6 * (1 - u) + 0.3, (yuk or 1.4) * (1 - u) + 0.1)
		sayGor(l, 0.1 + u * 0.8)
	end, gecici(l))
end
local function patlama(c: Vector3, r: number, renk: Color3)
	local t = pr("y", V(1, 1, 1), C(c), renk, M.Neon, 0.1)
	local t2 = pr("y", V(1, 1, 1), C(c), renk:Lerp(BEYAZ, 0.7), M.Neon, 0)
	local is = Instance.new("PointLight")
	is.Color, is.Range, is.Brightness = renk, math.min(60, r * 4), 4
	is.Parent = t
	yap(0.42, function(u)
		local e = 1 - (1 - u) ^ 3
		t.Size = V(1, 1, 1) * r * 1.7 * e
		t2.Size = V(1, 1, 1) * r * 1.1 * e
		t.Transparency = 0.25 + u * 0.75
		t2.Transparency = u
		is.Brightness = 4 * (1 - u)
	end, gecici({ t, t2 }))
	dalga(c, r * 1.15, 0.5, renk)
	sac(c, 20, renk, { boy = r * 0.16 + 0.6, hiz = r * 3.4, omur = 0.8, renk2 = Color3.fromRGB(90, 60, 60) })
	sac(c, 8, Color3.fromRGB(80, 70, 76), { doku = "duman", boy = r * 0.42, uc = 1.6, hiz = r * 1.2, omur = 1.2, g = 6, isik = 0, say = 0.4 })
	Ses.cal("explode", math.clamp(r / 12, 0.4, 1), math.clamp(14 / (r + 4), 0.55, 1.2), c, 260)
	salla(math.clamp(r / 22, 0.15, 0.9), c)
end
F.patlama = patlama
local function simsek(a: Vector3, b: Vector3, renk: Color3, kal: number?)
	local l = {}
	local n = math.clamp(math.floor((b - a).Magnitude / 7), 3, 12)
	local o = a
	for i = 1, n do
		local q = a:Lerp(b, i / n)
		if i < n then
			q += V(rnd(-3, 3), rnd(-2, 2), rnd(-3, 3))
		end
		local d = (q - o).Magnitude
		table.insert(l, pr("k", V((kal or 0.7), (kal or 0.7), d), CFrame.lookAt((o + q) / 2, q), renk:Lerp(BEYAZ, 0.4), M.Neon, 0))
		o = q
	end
	yap(0.28, function(u)
		sayGor(l, u * u)
	end, gecici(l))
end
F.simsek = simsek
local function sutun(c: Vector3, r: number, boy: number, sure: number, renk: Color3)
	local p = pr("s", V(boy, r * 2, r * 2), C(c + V(0, boy / 2, 0)) * A(0, 0, math.pi / 2), renk, M.Neon, 0.3)
	yap(sure, function(u)
		local w = r * 2 * (1 - u) ^ 0.6
		p.Size = V(boy, w, w)
		p.Transparency = 0.3 + u * 0.7
	end, gecici({ p }))
end
local function dikenler(c: Vector3, r: number, renk: Color3, n: number, boy: number, sure: number, mal: Enum.Material?)
	local l: { BasePart }, h: { any } = {}, {}
	for i = 1, n do
		local a, d = i * 2.4, r * math.sqrt(i / n) * 0.9
		local q = zemin(c + V(math.cos(a) * d, 0, math.sin(a) * d))
		local e = boy * rnd(0.6, 1.1)
		local p = pr("c", V(e * 0.32, e, e * 0.32), C(q) * A(rnd(-0.3, 0.3), a, rnd(-0.3, 0.3)), renk, mal or M.Ice, 0)
		l[i], h[i] = p, { p.CFrame, e }
	end
	yap(sure, function(u)
		local y = if u < 0.12 then u / 0.12 elseif u > 0.75 then (1 - u) / 0.25 else 1
		for i, p in l do
			p.CFrame = h[i][1] * C(0, h[i][2] * (y - 0.6), 0)
		end
	end, gecici(l))
end
local function yay(c: Vector3, yaw: number, r: number, yarim: number, renk: Color3, sure: number, yuk: number?)
	local n = math.clamp(math.floor(r * yarim * 0.7), 6, 22)
	local l = {}
	for i = 1, n do
		l[i] = pr("k", V(1, 1, 1), C(0, -500, 0), renk, M.Neon, 0.1)
	end
	yap(sure, function(u)
		local e = 1 - (1 - u) ^ 2
		for i, p in l do
			local a = yaw + (i / n - 0.5) * 2 * yarim
			local d = r * (0.35 + 0.65 * e)
			local y = O.yon(a)
			p.Size = V(2 * d * yarim * 2 / n, 0.5, 1.8 * (1 - u) + 0.2)
			p.CFrame = CFrame.lookAt(c + y * d + V(0, yuk or 1.4, 0), c + y * (d + 5) + V(0, yuk or 1.4, 0))
			p.Transparency = 0.1 + u * 0.9
		end
	end, gecici(l))
end

-- ── fx tablosu ──
local X: { [string]: (Vector3, ...any) -> () } = {}
F.X = X
function X.sayi(p, yazi, renk)
	sayi(p + V(0, 2, 0), tostring(yazi), R(renk), 18, 1.2)
end
function X.vurus(p, h, crit, id, renk)
	sayi(p, if crit then h .. "!" else tostring(h), if renk then R(renk) elseif crit then Color3.fromRGB(255, 208, 70) else BEYAZ, if crit then 30 else 20)
	sac(p, if crit then 14 else 7, if crit then Color3.fromRGB(255, 210, 90) else Color3.fromRGB(255, 240, 214), { boy = if crit then 1.1 else 0.7, hiz = 20, omur = 0.4 })
	Ses.cal(if crit then "crit" else "hit", 0.9, 1, p)
	I.yay("vuruldu", id, crit)
	if crit then
		salla(0.12, p)
	end
end
function X.yara(p, h)
	sayi(p, "-" .. h, Color3.fromRGB(255, 96, 84), 20)
	sac(p, 8, Color3.fromRGB(220, 50, 50), { boy = 0.6, hiz = 14, omur = 0.5 })
end
function X.blok(p, tam)
	sac(p, if tam then 24 else 10, if tam then Color3.fromRGB(255, 226, 110) else Color3.fromRGB(190, 220, 255), { boy = 0.9, hiz = 24, omur = 0.4 })
	Ses.cal("parry", if tam then 1 else 0.6, if tam then 1.15 else 0.8, p)
	if tam then
		dalga(p, 7, 0.3, Color3.fromRGB(255, 226, 110))
	end
end
function X.seviye(p, lv)
	local c = zemin(p)
	sutun(c, 5, 60, 1.6, Color3.fromRGB(255, 210, 90))
	for i = 0, 2 do
		sonra(i * 0.22, function()
			dalga(c, 14, 0.8, Color3.fromRGB(255, 220, 120))
		end)
	end
	sac(p, 40, Color3.fromRGB(255, 224, 130), { boy = 1.2, hiz = 26, omur = 1.4, g = 8 })
	sayi(p + V(0, 5, 0), `SEVİYE {lv}`, Color3.fromRGB(255, 220, 90), 30, 2)
	Ses.cal("level", 1, 1, p)
end
function X.dalga(c, r, hiz, renk)
	local n = math.clamp(math.floor(r * 0.8), 18, 48)
	local k = R(renk)
	local l = halkaPar(n, k, 1, 0.15)
	local s = r / hiz
	yap(s, function(u, t)
		halkaKoy(l, c, math.max(0.5, hiz * t), 1.8, 3.2 * (1 - u * 0.5))
		sayGor(l, 0.15 + math.max(0, u - 0.75) * 3)
	end, gecici(l))
	Ses.cal("slam", 0.8, 0.8, c, 240)
	salla(0.35, c)
end
local HAVUZ: { [string]: { any } } = { ates = { "#ff7a2a", "ates" }, zehir = { "#a8ff4a", "duman" }, lav = { "#ff5a1a", "ates" }, buz = { "#bfefff", "kiv" } }
function X.havuz(c, r, sure, tip)
	local q = HAVUZ[tip] or HAVUZ.ates
	local k = R(q[1])
	local d = disk(c, r, k, 0.35)
	local d2 = disk(c + V(0, 0.08, 0), r * 0.7, k:Lerp(BEYAZ, 0.35), 0.45)
	local e = Instance.new("ParticleEmitter")
	e.Texture = DOKU[q[2]]
	e.Color = ColorSequence.new(k)
	e.LightEmission = if tip == "zehir" then 0.3 else 0.9
	e.Size = NumberSequence.new(1.6, 0)
	e.Transparency = NumberSequence.new(0.3, 1)
	e.Lifetime = NumberRange.new(0.6, 1.1)
	e.Speed = NumberRange.new(3, 8)
	e.EmissionDirection = Enum.NormalId.Right
	e.Rate = math.clamp(r * 4, 10, 50) * kalite
	e.Parent = d
	yap(sure, function(u, t)
		local w = r * 2 * math.min(1, t * 4) * (1 + math.sin(t * 5) * 0.02)
		d.Size = V(0.3, w, w)
		d2.Size = V(0.3, w * 0.7, w * 0.7)
		local s = math.max(0, u - 0.85) / 0.15
		d.Transparency, d2.Transparency = 0.35 + s * 0.65, 0.45 + s * 0.55
		if u > 0.85 then
			e.Enabled = false
		end
	end, gecici({ d, d2 }))
end

-- mermiler: sunucudaki hesabın aynısı
local function mermiGovde(tip: string, renk: Color3, s: number): any
	-- { parça, yerel duruş }
	if tip == "arrow" then
		return { { pr("k", V(0.16, 0.16, 3) * s, C(), Color3.fromRGB(150, 104, 66), M.Wood), C() }, { pr("k", V(0.4, 0.4, 0.7) * s, C(), renk), C(0, 0, -1.6 * s) }, { pr("k", V(0.7, 0.1, 0.6) * s, C(), BEYAZ, M.Fabric), C(0, 0, 1.3 * s) } }
	elseif tip == "knife" then
		return { { pr("k", V(0.12, 0.5, 1.8) * s, C(), Color3.fromRGB(210, 200, 235), M.Metal), C(0, 0, -0.5 * s) }, { pr("k", V(0.24, 0.24, 0.8) * s, C(), renk), C(0, 0, 0.7 * s) } }
	elseif tip == "spirit" then
		return { { pr("k", V(0.3, 0.3, 5) * s, C(), renk), C() }, { pr("k", V(1, 0.24, 1) * s, C(), renk:Lerp(BEYAZ, 0.4)), C(0, 0, -2.8 * s) * A(0, math.pi / 4, 0) } }
	elseif tip == "bomb" then
		return { { pr("y", V(1.5, 1.5, 1.5) * s, C(), Color3.fromRGB(44, 40, 52), M.Metal), C() }, { pr("y", V(0.5, 0.5, 0.5) * s, C(), Color3.fromRGB(255, 170, 60)), C(0, 0.9 * s, 0) } }
	elseif tip == "hilal" then
		local l: { any } = {}
		for i = -2, 2 do
			table.insert(l, { pr("k", V(1.7, 0.4, 1.2) * s, C(), renk, M.Neon, 0.1), C(i * 1.4 * s, 0, math.abs(i) * 0.7 * s) * A(0, -i * 0.42, 0) })
		end
		return l
	elseif tip == "star" then
		return { { pr("k", V(1, 1, 1) * s, C(), renk), A(0.8, 0.6, 0) }, { pr("k", V(1, 1, 1) * s, C(), renk:Lerp(BEYAZ, 0.6)), A(0, 0.4, 0.8) } }
	elseif tip == "ates" then
		return { { pr("y", V(1.6, 1.6, 1.6) * s, C(), Color3.fromRGB(255, 130, 40)), C() }, { pr("y", V(1, 1, 1) * s, C(), Color3.fromRGB(255, 226, 140)), C(0, 0, -0.4 * s) } }
	elseif tip == "bos" then
		return {}
	end
	return { { pr("y", V(1.3, 1.3, 1.3) * s, C(), renk), C() }, { pr("y", V(0.8, 0.8, 0.8) * s, C(), renk:Lerp(BEYAZ, 0.7)), C(0, 0, -0.3 * s) } }
end
local MRENK: { [string]: string } = { arrow = "#e8e2d0", star = "#8fb4ff", knife = "#d9b8ff", orb = "#6affd8", spirit = "#5affc8", bomb = "#ff9a4a", ates = "#ff8a2a", hilal = "#3fc4ff" }
function X.mermi(p, id, tip, v, g, omur, renk, olcek, ev, don)
	local k = R(renk or MRENK[tip] or "#ffffff")
	local l = mermiGovde(tip, k, olcek or 1)
	local m = { p = p, v = v, g = g or 0, t = 0, omur = omur or 3, l = l, ev = ev, don = don or 6, tip = tip }
	if l[1] and tip ~= "bomb" then
		local par = l[1][1] :: BasePart
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		local w = 0.35 * (olcek or 1)
		a0.Position, a1.Position = V(0, w, 0), V(0, -w, 0)
		a0.Parent, a1.Parent = par, par
		local iz = Instance.new("Trail")
		iz.Attachment0, iz.Attachment1 = a0, a1
		iz.Color = ColorSequence.new(k)
		iz.LightEmission = 0.8
		iz.Lifetime = 0.22
		iz.Transparency = NumberSequence.new(0.35, 1)
		iz.FaceCamera = true
		iz.Parent = par
	end
	mermiler[id] = m
	if tip == "arrow" then
		Ses.cal("bow", 0.8, 1, p)
	elseif tip == "star" or tip == "orb" then
		Ses.cal("cast", 0.6, 1.2, p)
	elseif tip == "ates" then
		Ses.cal("fire", 0.6, 1, p)
	elseif tip == "knife" then
		Ses.cal("swing_fast", 0.5, 1.2, p)
	end
end
local function mermiSil(id: number, p: Vector3?)
	local m = mermiler[id]
	if m then
		mermiler[id] = nil
		for _, q in m.l do
			birak(q[1])
		end
		if p and m.tip ~= "bos" then
			sac(p, 8, Color3.fromRGB(255, 236, 200), { boy = 0.7, hiz = 12, omur = 0.35 })
			if m.tip == "arrow" then
				Ses.cal("arrow_hit", 0.5, 1, p)
			end
		end
	end
end
function X.mermison(p, id)
	mermiSil(id, p)
end
local function hedefYer(ev: number): Vector3?
	if ev < 0 then
		local p = game:GetService("Players"):GetPlayerByUserId(-ev)
		local h = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		return h and (h :: BasePart).Position
	end
	local e = I.canliBul and I.canliBul(ev)
	return e and e.part.Position
end

-- toplama ve inşa
local function kirinti(p: Vector3, renk: Color3, mal: Enum.Material, n: number)
	for _ = 1, math.max(2, math.floor(n * kalite)) do
		local b = rnd(0.3, 0.8)
		local q = pr("k", V(b, b, b), C(p), renk, mal, 0)
		local v = V(rnd(-12, 12), rnd(10, 24), rnd(-12, 12))
		local po, r = p, V(rnd(-8, 8), rnd(-8, 8), rnd(-8, 8))
		yap(rnd(0.5, 0.9), function(u, t, dt)
			v += V(0, -80 * dt, 0)
			po += v * dt
			q.CFrame = C(po) * A(r.X * t, r.Y * t, r.Z * t)
			q.Transparency = math.max(0, u * 3 - 2)
		end, gecici({ q }))
	end
end
function X.tas(p)
	kirinti(p, Color3.fromRGB(140, 138, 140), M.Rock, 7)
	Ses.cal("dig_stone", 0.8, 1, p)
end
function X.dal(p)
	kirinti(p, Color3.fromRGB(130, 90, 56), M.Wood, 7)
	Ses.cal("dig_wood", 0.8, 1, p)
end
function X.kaz(p, k)
	kirinti(p, I.N.renk(k), I.N.malzeme(k), 5)
	local b = I.Bloklar[k]
	Ses.cal(if b and b.tool == "axe" then "dig_wood" elseif b and b.tool == "pickaxe" then "dig_stone" else "dig_soft", 0.7, 1, p)
end
function X.kirik(p, k)
	kirinti(p, I.N.renk(k), I.N.malzeme(k), 14)
	Ses.cal("agac_kir", 0.6, 1.2, p)
	Ses.cal("pop", 0.6, 1, p)
end
function X.koy(p, _)
	sac(p, 8, Color3.fromRGB(230, 210, 180), { doku = "duman", boy = 1.2, uc = 1.4, hiz = 8, omur = 0.5, g = 0, isik = 0, say = 0.5 })
	Ses.cal("dig_soft", 0.6, 0.8, p)
end
function X.kir(p, m, agac)
	-- ağaç devrilir, kaya dağılır
	if agac and typeof(m) == "Instance" and m:IsA("Model") then
		local ok = pcall(function()
			local k = m:Clone()
			k.Parent = KOK
			for _, q in k:GetDescendants() do
				if q:IsA("BasePart") then
					q.CanCollide, q.CanQuery, q.CanTouch, q.Transparency = false, false, false, if q.Transparency >= 1 then 0 else q.Transparency
				end
			end
			local h = I.yer()
			local d = V(p.X - h.X, 0, p.Z - h.Z)
			d = if d.Magnitude > 0.2 then d.Unit else V(1, 0, 0)
			local eks = V(d.Z, 0, -d.X)
			local k0 = k:GetPivot()
			local t0 = C(p)
			yap(1.5, function(u)
				local a = math.min(1, u / 0.62) ^ 2.2 * 1.5
				k:PivotTo(t0 * CFrame.fromAxisAngle(eks, a) * t0:Inverse() * k0)
			end, function()
				sac(p + d * 10, 20, Color3.fromRGB(120, 150, 80), { doku = "duman", boy = 3, uc = 1.6, hiz = 14, omur = 1, g = -4, isik = 0, say = 0.5 })
				k:Destroy()
			end)
		end)
		if ok then
			Ses.cal("agac_kir", 1, 1, p)
			return
		end
	end
	kirinti(p + V(0, 2, 0), if agac then Color3.fromRGB(130, 90, 56) else Color3.fromRGB(140, 138, 140), if agac then M.Wood else M.Rock, 16)
	Ses.cal(if agac then "agac_kir" else "dig_stone", 1, 0.7, p)
end
function X.oldu(p)
	sac(p, 30, Color3.fromRGB(180, 200, 255), { boy = 1.4, hiz = 12, omur = 1.6, g = 12 })
	Ses.cal("die", 1, 1, p)
end
function X.ye(p)
	sac(p + V(0, 1.4, 0), 8, Color3.fromRGB(230, 180, 110), { boy = 0.4, hiz = 8, omur = 0.5 })
	Ses.cal("eat", 0.8, 1, p)
end
local IKSIR: { [string]: string } = { p_heal = "#ff5a66", p_stam = "#7ee65f", p_fire = "#ff9234", p_might = "#c460ff", p_moon = "#96beff" }
function X.iksir(p, _, k)
	local r = R(IKSIR[k] or "#ffffff")
	sac(p, 26, r, { boy = 0.9, hiz = 12, omur = 1.1, g = 16 })
	dalga(zemin(p), 6, 0.5, r)
	Ses.cal("drink", 0.8, 1, p)
end
function X.isinlan(p)
	local c = zemin(p)
	sutun(c, 4, 44, 1, Color3.fromRGB(150, 200, 255))
	sac(p, 30, Color3.fromRGB(170, 210, 255), { boy = 1, hiz = 18, omur = 0.9, g = 20 })
	Ses.cal("cast", 1, 0.7, p)
end
function X.yumurta(p)
	sac(p, 34, Color3.fromRGB(255, 200, 110), { boy = 1.1, hiz = 22, omur = 1 })
	Ses.cal("drake", 1, 1, p)
end
function X.ors(p)
	sac(p + V(0, 0.6, 0), 30, Color3.fromRGB(255, 180, 70), { boy = 0.7, hiz = 30, omur = 0.7 })
	Ses.cal("upgrade", 1, 1, p)
end
X.ses = function(p, ad, g, h)
	Ses.cal(ad, g, h, p, if ad == "kukre" or ad == "ulu" then 420 else 170)
end
function X.topladi(p, renk)
	sac(p, 24, R(renk), { boy = 1, hiz = 16, omur = 0.9, g = 14 })
	dalga(p - V(0, 1.6, 0), 8, 0.5, R(renk))
	Ses.cal("quest", 0.8, 1.2, p)
end
function X.sandikac(p, _, no)
	sac(p + V(0, 2, 0), 40, Color3.fromRGB(255, 216, 110), { boy = 1, hiz = 24, omur = 1.2 })
	sutun(p, 2.4, 26, 0.9, Color3.fromRGB(255, 214, 110))
	Ses.cal("chest", 1, 1, p)
	I.yay("sandikacildi", no)
end
function X.golge(p)
	sac(p, 24, Color3.fromRGB(110, 80, 160), { doku = "duman", boy = 2.4, uc = 1.7, hiz = 9, omur = 0.8, g = 4, isik = 0.1, say = 0.3 })
	Ses.cal("dash", 0.8, 0.8, p)
end

-- patlamalar ve dev etkileri
X.patlama = function(p, r, renk)
	patlama(p, r, R(renk))
end
function X.sarsinti(p, r, renk)
	local k = R(renk)
	dalga(p, r * 1.2, 0.6, k, 2.4)
	for i = 1, math.floor(9 * (0.5 + kalite * 0.5)) do
		local a = i * 0.7
		local q = zemin(p + V(math.cos(a), 0, math.sin(a)) * r * rnd(0.45, 0.95))
		local b = rnd(1.4, 3) * math.clamp(r / 14, 0.7, 2.4)
		local t = pr("k", V(b, b * 0.8, b), C(q), Color3.fromRGB(116, 104, 98), M.Slate)
		local ac = A(rnd(-0.6, 0.6), a, rnd(-0.6, 0.6))
		yap(rnd(1, 1.5), function(u)
			local y = if u < 0.1 then u / 0.1 elseif u > 0.7 then (1 - u) / 0.3 else 1
			t.CFrame = C(q + V(0, b * (y - 0.75), 0)) * ac
		end, gecici({ t }))
	end
	sac(p, 18, Color3.fromRGB(170, 150, 130), { doku = "duman", boy = r * 0.22 + 1, uc = 1.7, hiz = r * 1.4, omur = 1, g = -4, isik = 0, say = 0.4, yay = 80 })
	Ses.cal("slam", 1, math.clamp(12 / (r + 2), 0.55, 1), p, 260)
	salla(math.clamp(r / 26, 0.25, 0.9), p)
end
function X.girdap(p, r, renk, sure)
	local k = R(renk)
	local l = halkaPar(18, k, 1, 0.2)
	local l2 = halkaPar(14, k:Lerp(BEYAZ, 0.4), 1, 0.3)
	local s = sure or 0.9
	yap(s, function(u, t)
		local q = (t * 1.4) % 1
		halkaKoy(l, p, math.max(0.6, r * (1 - q)), 1, 1.2, t * 4)
		halkaKoy(l2, p, math.max(0.6, r * (1 - (q + 0.5) % 1)), 0.8, 0.9, -t * 5)
		sayGor(l, 0.2 + u * 0.7)
		sayGor(l2, 0.3 + u * 0.6)
	end, function()
		gecici(l)()
		gecici(l2)()
	end)
	Ses.cal("pull", 0.8, 1, p, 240)
end
-- uyarılar: kızıl dolan halka
function X.tele(p, r, T, renk)
	local k = R(renk or "#ff4a3a")
	local n = math.clamp(math.floor(r * 1.4), 16, 40)
	local l = halkaPar(n, k, 0.6, 0.05)
	halkaKoy(l, p, r, 0.7, 0.5)
	local d = disk(p, 0.5, k, 0.55)
	yap(T, function(u, t)
		d.Size = V(0.3, r * 2 * u + 0.1, r * 2 * u + 0.1)
		d.Transparency = 0.72 - u * 0.25 + math.sin(t * 16) * 0.05
	end, function()
		gecici(l)()
		birak(d)
	end)
	Ses.cal("warn", 0.35, 1, p, 120)
end
function X.teleyay(p, yaw, r, yarim, T, renk)
	local k = R(renk or "#ff4a3a")
	local l = {}
	local n = math.clamp(math.floor(yarim * 14), 6, 30)
	for i = 1, n do
		local a = yaw + ((i - 0.5) / n - 0.5) * 2 * yarim
		local y = O.yon(a)
		l[i] = pr("k", V(2 * yarim / n * r * 0.62, 0.25, 0.4), CFrame.lookAt(p + V(0, 0.3, 0), p + y + V(0, 0.3, 0)), k, M.Neon, 0.6)
	end
	local ken = { pr("k", V(0.6, 0.5, r), CFrame.lookAt(p + O.yon(yaw - yarim) * r / 2 + V(0, 0.3, 0), p + O.yon(yaw - yarim) * r + V(0, 0.3, 0)), k), pr("k", V(0.6, 0.5, r), CFrame.lookAt(p + O.yon(yaw + yarim) * r / 2 + V(0, 0.3, 0), p + O.yon(yaw + yarim) * r + V(0, 0.3, 0)), k) }
	yap(T, function(u, t)
		for i, q in l do
			local a = yaw + ((i - 0.5) / n - 0.5) * 2 * yarim
			local y = O.yon(a)
			local e = math.max(0.4, r * u)
			q.Size = V(2 * yarim / n * r * 0.62, 0.25, e)
			q.CFrame = CFrame.lookAt(p + y * e / 2 + V(0, 0.3, 0), p + y * (e + 1) + V(0, 0.3, 0))
			q.Transparency = 0.7 - u * 0.2 + math.sin(t * 16) * 0.05
		end
	end, function()
		gecici(l)()
		gecici(ken)()
	end)
	Ses.cal("warn", 0.35, 1, p, 120)
end
function X.telehat(p, yaw, uz, en, T, renk)
	local k = R(renk or "#ff4a3a")
	local y = O.yon(yaw)
	local s = V(-y.Z, 0, y.X)
	local ust = V(0, 0.3, 0)
	local b = CFrame.lookAt(p + ust, p + ust + y)
	local l = { pr("k", V(0.6, 0.5, uz), b * C(en / 2, 0, -uz / 2), k), pr("k", V(0.6, 0.5, uz), b * C(-en / 2, 0, -uz / 2), k), pr("k", V(en, 0.3, 1), b, k, M.Neon, 0.6) }
	s = s
	yap(T, function(u, t)
		local e = math.max(0.4, uz * u)
		l[3].Size = V(en, 0.3, e)
		l[3].CFrame = b * C(0, 0, -e / 2)
		l[3].Transparency = 0.7 - u * 0.2 + math.sin(t * 16) * 0.05
	end, gecici(l))
	Ses.cal("warn", 0.35, 1, p, 120)
end
function X.telehalka(p, ic, dis, T, renk)
	local k = R(renk or "#ff4a3a")
	local l = halkaPar(math.clamp(math.floor(dis), 18, 40), k, 0.6, 0.05)
	halkaKoy(l, p, dis, 0.7, 0.5)
	local l2 = halkaPar(math.clamp(math.floor(ic), 14, 34), Color3.fromRGB(120, 255, 150), 0.6, 0.05)
	halkaKoy(l2, p, math.max(1, ic), 0.7, 0.5)
	local l3 = halkaPar(28, k, 0.4, 0.5)
	yap(T, function(u, t)
		halkaKoy(l3, p, ic + (dis - ic) * u, (dis - ic) * 0.12 + 0.4, 0.3)
		sayGor(l3, 0.5 + math.sin(t * 16) * 0.1)
	end, function()
		gecici(l)()
		gecici(l2)()
		gecici(l3)()
	end)
	Ses.cal("warn", 0.35, 1, p, 120)
end
X["biç"] = function(p, yaw, r, yarim, renk)
	yay(p, yaw, r, yarim, R(renk), 0.34, 3)
	yay(p, yaw, r * 0.8, yarim, R(renk):Lerp(BEYAZ, 0.5), 0.28, 4.4)
	Ses.cal("swing_heavy", 1, 0.8, p, 220)
end
function X.yarik(p, r, renk)
	local k = R(renk)
	local l = {}
	for i = 1, 6 do
		local a = i * 1.047 + rnd(-0.3, 0.3)
		local uz = r * rnd(0.6, 1)
		local y = O.yon(a)
		local q = p + y * uz / 2
		l[i] = pr("k", V(rnd(0.5, 1.1), 0.4, uz), CFrame.lookAt(q + V(0, 0.15, 0), q + y + V(0, 0.15, 0)), k)
	end
	yap(1.3, function(u)
		sayGor(l, math.max(0, u * 1.6 - 0.6))
	end, gecici(l))
	sutun(p, r * 0.4, 16, 0.5, k)
	sac(p, 16, k, { boy = 1.2, hiz = 26, omur = 0.7, yay = 40 })
	Ses.cal("slam", 0.9, 0.9, p, 240)
	salla(0.35, p)
end
function X.yarikhat(p, yaw, uz, en, renk)
	local k = R(renk)
	local y = O.yon(yaw)
	local n = math.clamp(math.floor(uz / 5), 3, 16)
	for i = 0, n - 1 do
		sonra(i * 0.03, function()
			local q = zemin(p + y * (i + 0.5) * uz / n)
			dikenler(q, en * 0.4, Color3.fromRGB(110, 98, 96), 3, en * 0.5 + 1.6, 1, M.Slate)
			sac(q, 5, k, { boy = 1.1, hiz = 20, omur = 0.6, yay = 40 })
		end)
	end
	Ses.cal("slam", 1, 0.8, p, 260)
	salla(0.5, p)
end
local DUS: { [string]: { any } } = {
	[""] = { "#ffb070", "y" }, buz = { "#c8f2ff", "c", M.Ice }, asit = { "#b6ff3a", "y" }, isik = { "#fff2b0", "k" }, kaya = { "#7c7068", "k", M.Slate }, kiymik = { "#c8b8a8", "c", M.Slate }, dis = { "#fff4e0", "c", M.SmoothPlastic }, yildiz = { "#ffe27a", "k" }, ates = { "#ff8a2a", "y" }, lav = { "#ff5a1a", "y" },
	spor = { "#d86ae0", "y" }, obsidyen = { "#3a2c50", "c", M.Slate }, tac = { "#ff8ac8", "k", M.Fabric }, mizrak = { "#e8b03a", "k", M.Metal }, tuy = { "#ff7a2a", "k", M.Fabric },
}
function X.dus(p, md, T, olcek, renk, kaynak)
	local q = DUS[md] or DUS[""]
	local s = (olcek or 1) * 2.2
	local k = if renk then R(renk) else R(q[1])
	local boy = if md == "mizrak" then V(0.5, 0.5, 7) * s * 0.5 elseif md == "tuy" or md == "tac" then V(0.9, 0.2, 2.4) * s * 0.8 elseif q[2] == "c" then V(0.8, 2.2, 0.8) * s else V(1, 1, 1) * s
	local bas = if typeof(kaynak) == "Vector3" then kaynak else p + V(rnd(-14, 14), 70, rnd(-14, 14))
	local t = pr(q[2], boy, C(bas), k, q[3], 0)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V(0, s * 0.3, 0), V(0, -s * 0.3, 0)
	a0.Parent, a1.Parent = t, t
	local iz = Instance.new("Trail")
	iz.Attachment0, iz.Attachment1 = a0, a1
	iz.Color, iz.LightEmission, iz.Lifetime, iz.Transparency, iz.FaceCamera = ColorSequence.new(k), 0.7, 0.3, NumberSequence.new(0.4, 1), true
	iz.Parent = t
	local yk = typeof(kaynak) == "Vector3"
	yap(math.max(0.1, T), function(u, z)
		local e = if yk then bas:Lerp(p, u) + V(0, math.sin(u * math.pi) * 16, 0) else bas:Lerp(p, u * u)
		if md == "mizrak" or md == "tuy" or q[2] == "c" then
			t.CFrame = CFrame.lookAt(e, p + V(0, -1, 0)) * (if q[2] == "c" then A(-math.pi / 2, 0, 0) else C())
		else
			t.CFrame = C(e) * A(z * 6, z * 5, 0)
		end
	end, gecici({ t }))
end
local function dagil(p: Vector3, r: number, k: Color3, mal: Enum.Material, ses: string)
	kirinti(p, k, mal, 7)
	sac(p, 10, k, { boy = 0.9, hiz = 18, omur = 0.5 })
	dalga(p, r, 0.35, k)
	Ses.cal(ses, 0.6, 1.1, p, 140)
end
function X.buzpat(p, r, renk)
	dagil(p, r, R(renk or "#c8f2ff"), M.Ice, "ice")
end
function X.asit(p, r, renk)
	dagil(p, r, R(renk or "#b6ff3a"), M.Neon, "splash")
end
function X.isikpat(p, r, renk)
	local k = R(renk or "#fff2b0")
	sutun(p, r * 0.5, 30, 0.4, k)
	dalga(p, r, 0.4, k)
	sac(p, 12, k, { boy = 1, hiz = 20, omur = 0.5 })
	Ses.cal("zap", 0.6, 1, p, 160)
end
function X.nova(p, r, renk)
	local k = R(renk)
	local t = pr("y", V(1, 1, 1), C(p), k, M.ForceField, 0)
	yap(0.6, function(u)
		t.Size = V(1, 1, 1) * r * 2 * (1 - (1 - u) ^ 2)
		t.Transparency = u * 0.9
	end, gecici({ t }))
	dalga(p, r, 0.6, k, 3)
	Ses.cal("explode", 0.8, 0.8, p, 260)
	salla(0.5, p)
end
function X.ofke(p, r, renk)
	X.nova(p, r, renk)
	for i = 1, 3 do
		sonra(i * 0.16, function()
			dalga(p, r * 1.4, 0.7, R(renk), 3)
		end)
	end
	Ses.cal("kukre", 1, 0.8, p, 420)
	salla(1, p)
end
function X.kok(p, r, renk)
	dikenler(p, r, R(renk or "#6a4a2c"), 7, r * 0.9 + 2, 1.4, M.Wood)
	sac(p, 12, Color3.fromRGB(140, 110, 80), { doku = "duman", boy = 2, uc = 1.4, hiz = 12, omur = 0.8, g = 0, isik = 0, say = 0.5 })
	Ses.cal("agac_kir", 0.9, 0.9, p, 200)
	salla(0.25, p)
end
function X.kol(p, r, renk)
	local k = R(renk or "#c65cff")
	local l = {}
	for i = 1, 6 do
		l[i] = pr("s", V(3, 2.6 - i * 0.3, 2.6 - i * 0.3), C(p), k, M.SmoothPlastic)
	end
	yap(1.2, function(u, t)
		local y = if u < 0.15 then u / 0.15 elseif u > 0.7 then (1 - u) / 0.3 else 1
		local q = C(p - V(0, 16 * (1 - y), 0))
		for i, z in l do
			q = q * A(0, 0, math.sin(t * 5 + i * 0.7) * 0.2) * C(0, 2.6, 0)
			z.CFrame = q * A(0, 0, math.pi / 2)
		end
	end, gecici(l))
	dalga(p, r, 0.4, k)
	Ses.cal("splash", 0.8, 0.7, p, 200)
end
function X.meteor(p, r, T, renk)
	X.tele(p, r, T, "#ff6a3a")
	local k = R(renk)
	local bas = p + V(rnd(-30, 30), 120, rnd(-30, 30))
	local t = pr("y", V(1, 1, 1) * r * 0.5, C(bas), Color3.fromRGB(70, 50, 48), M.CrackedLava)
	local t2 = pr("y", V(1, 1, 1) * r * 0.62, C(bas), k, M.Neon, 0.5)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.LightEmission, e.Color = DOKU.ates, 0.9, ColorSequence.new(k, Color3.fromRGB(120, 40, 20))
	e.Size, e.Transparency = NumberSequence.new(r * 0.6, 0), NumberSequence.new(0.2, 1)
	e.Lifetime, e.Rate, e.Speed = NumberRange.new(0.4, 0.7), 40 * kalite, NumberRange.new(1, 4)
	e.Parent = t
	yap(T, function(u)
		local q = bas:Lerp(p, math.max(0, u - 0.25) / 0.75)
		t.CFrame, t2.CFrame = C(q), C(q)
	end, gecici({ t, t2 }))
	Ses.cal("goktas_in", 0.8, 1, p, 260)
end
X.simsek = function(p, q, renk)
	local k = R(renk or "#cfe0ff")
	if typeof(q) == "Vector3" then
		simsek(p, q, k, 0.6)
	else
		simsek(p + V(rnd(-14, 14), 130, rnd(-14, 14)), p, k, 1.3)
		sutun(p, 2.6, 60, 0.25, k)
		dalga(p, 9, 0.4, k)
		sac(p, 18, k, { boy = 0.9, hiz = 30, omur = 0.4 })
		I.yay("cakti", p)
	end
	Ses.cal("thunder", if typeof(q) == "Vector3" then 0.4 else 1, 1, p, 500)
	salla(0.35, p)
end
--- dönen huni: n halka kat
local function huni(r: number, boy: number, k: Color3, n: number): ((Vector3, number) -> (), () -> ())
	local l: { any } = {}
	for i = 1, n do
		local u = i / n
		for j = 0, 2 do
			local w = r * (0.28 + u * u * 1.1)
			table.insert(l, { pr("k", V(w * 1.5, boy / n * 1.25, w * 0.5), C(0, -500, 0), k:Lerp(BEYAZ, rnd(0, 0.25)), M.SmoothPlastic, 0.45 + u * 0.2), u, j * 2.094 + i * 0.5, w })
		end
	end
	return function(p: Vector3, t: number)
		for _, q in l do
			local u, w = q[2], q[4]
			local a = q[3] + t * (9 - u * 5)
			local kx, kz = math.sin(t * 1.7 + u * 4) * u * r * 0.5, math.cos(t * 1.3 + u * 3) * u * r * 0.5
			q[1].CFrame = C(p.X + kx + math.cos(a) * w, p.Y + u * boy, p.Z + kz + math.sin(a) * w) * A(0, -a + math.pi / 2, 0.12)
		end
	end, function()
		for _, q in l do
			birak(q[1])
		end
	end
end
F.huni = huni
function X.hortum(bas, yaw, sure, hiz, r, tip, faz)
	local k = if tip == "ates" then Color3.fromRGB(255, 120, 40) else Color3.fromRGB(226, 190, 120)
	local koy, sil = huni(r, r * 4.4, k, 8)
	local yn = O.yon(yaw)
	local yan = V(-yn.Z, 0, yn.X)
	yap(sure, function(_, t)
		koy(bas + yn * hiz * t + yan * math.sin(t * 1.6 + (faz or 0)) * 16, t)
	end, sil)
	Ses.cal("pull", 1, 0.8, bas, 260)
end
function X.kollar(p, n, r, t0, t1, y0, w, renk)
	local k = R(renk)
	local l = {}
	for i = 1, n do
		l[i] = pr("k", V(3, 0.6, r), C(p), k, M.Neon, 0.7)
	end
	yap(t1, function(_, t)
		local ac = t >= t0
		for i, q in l do
			local a = y0 + math.max(0, t - t0) * w + (i - 1) / n * TAU
			local y = O.yon(a)
			q.Size = if ac then V(3, 4.5, r) else V(1.4, 0.4, r)
			q.CFrame = CFrame.lookAt(p + y * r / 2 + V(0, if ac then 2.2 else 0.4, 0), p + y * r + V(0, if ac then 2.2 else 0.4, 0))
			q.Transparency = if ac then 0.15 + math.sin(t * 20) * 0.08 else 0.6
		end
	end, gecici(l))
	Ses.cal("ray", 1, 1, p, 300)
end
function X.saat(p, r, sure)
	local l = halkaPar(36, Color3.fromRGB(255, 200, 80), 1, 0.2)
	halkaKoy(l, p, r, 1, 0.6)
	local a, b = pr("k", V(3, 3.6, r), C(p), Color3.fromRGB(255, 220, 120), M.Neon, 0.1), pr("k", V(4, 3.6, r * 0.65), C(p), Color3.fromRGB(255, 160, 50), M.Neon, 0.1)
	yap(sure, function(_, t)
		for i, q in { { a, t * 1.1, r }, { b, -0.62 * t, r * 0.65 } } :: { any } do
			local y = O.yon(q[2])
			q[1].CFrame = CFrame.lookAt(p + y * q[3] / 2 + V(0, 1.9, 0), p + y * q[3] + V(0, 1.9, 0))
			i = i
		end
	end, function()
		gecici(l)()
		birak(a)
		birak(b)
	end)
end
function X.kafes(p, r, sure, bosluk)
	local l: { any } = {}
	local n = 26
	for i = 1, n do
		local a = i / n * TAU
		if math.abs(O.acifark(O.yaw(math.cos(a), math.sin(a)), bosluk)) > 0.42 then
			table.insert(l, { pr("c", V(2.4, 12, 2.4), C(p), Color3.fromRGB(255, 244, 224), M.SmoothPlastic), a })
		end
	end
	yap(sure, function(u, t)
		local y = math.min(1, t * 4) * (if u > 0.9 then (1 - u) * 10 else 1)
		for _, q in l do
			q[1].CFrame = C(p.X + math.cos(q[2]) * r, p.Y - 6 + 12 * y - 6 * (1 - y), p.Z + math.sin(q[2]) * r) * A(0, -q[2], 0)
		end
	end, function()
		for _, q in l do
			birak(q[1])
		end
	end)
	Ses.cal("slam", 1, 0.8, p, 260)
end
function X.disli(p, yaw, uz, hiz)
	local l: { any } = {}
	local s = 9
	l[1] = { pr("s", V(3, s * 1.7, s * 1.7), C(p), Color3.fromRGB(184, 122, 42), M.Metal), A(0, 0, 0) }
	l[2] = { pr("s", V(3.4, s * 0.8, s * 0.8), C(p), Color3.fromRGB(255, 190, 70), M.Neon), A(0, 0, 0) }
	for i = 0, 7 do
		local a = i / 8 * TAU
		l[i + 3] = { pr("k", V(2.8, 3, 3), C(p), Color3.fromRGB(138, 90, 36), M.Metal), A(a, 0, 0) * C(0, s * 0.95, 0) }
	end
	local y = O.yon(yaw)
	yap(uz / hiz, function(_, t)
		local q = zemin(p + y * hiz * t) + V(0, s * 0.95, 0)
		local b = CFrame.lookAt(q, q + y) * A(-hiz * t / s, 0, 0)
		for _, z in l do
			z[1].CFrame = b * z[2]
		end
	end, function()
		for _, z in l do
			birak(z[1])
		end
	end)
	Ses.cal("agac_kir", 0.8, 0.6, p, 240)
end
function X.gunes(p, r, T)
	local u0 = p + V(0, 46, 0)
	local a, b = pr("y", V(1, 1, 1), C(u0), Color3.fromRGB(16, 10, 18), M.SmoothPlastic), pr("y", V(1, 1, 1), C(u0), Color3.fromRGB(255, 180, 60), M.Neon, 0.4)
	yap(T, function(u, t)
		local s = r * 0.8 * math.min(1, u * 1.6)
		a.Size, b.Size = V(1, 1, 1) * s, V(1, 1, 1) * s * (1.16 + math.sin(t * 9) * 0.03)
	end, function()
		gecici({ a, b })()
		patlama(p, r * 0.6, Color3.fromRGB(255, 190, 80))
		dalga(p, r, 0.8, Color3.fromRGB(255, 190, 80), 4)
	end)
	X.tele(p, r, T, "#ffb03a")
end
function X.topla(p, r, T, renk)
	local k = R(renk)
	local l: { any } = {}
	for i = 1, 16 do
		l[i] = { pr("y", V(0.9, 0.9, 0.9), C(p), k), rnd(0, TAU), rnd(-0.4, 1.2), rnd(0, 0.5) }
	end
	yap(T, function(u)
		for _, q in l do
			local e = math.clamp((u - q[4]) / (1 - q[4]), 0, 1)
			local d = r * (1 - e)
			q[1].CFrame = C(p + V(math.cos(q[2] + e * 3) * d, q[3] * d, math.sin(q[2] + e * 3) * d))
			q[1].Transparency = if e <= 0 then 1 else 0.1
		end
	end, function()
		for _, q in l do
			birak(q[1])
		end
	end)
	Ses.cal("dolum", 1, 1, p, 300)
end
function X.sersem(p, t)
	local l = {}
	for i = 1, 5 do
		l[i] = pr("k", V(1.2, 1.2, 1.2), C(p), Color3.fromRGB(255, 224, 110))
	end
	yap(t, function(_, z)
		for i, q in l do
			local a = z * 3 + i / 5 * TAU
			q.CFrame = C(p + V(math.cos(a) * 5, 2 + math.sin(z * 4 + i) * 0.6, math.sin(a) * 5)) * A(z * 4, z * 3, 0)
		end
	end, gecici(l))
end
function X.sutun(p, r, boy, sure, renk)
	sutun(p, r, boy, sure, R(renk))
end
-- süren ışınlar: sunucu her adımda ucu bildirir
local isinlar: { [any]: any } = {}
function X.isin(p, id, renk, r)
	local q = isinlar[id]
	if not q then
		q = { a = pr("s", V(1, 1, 1), C(p), R(renk), M.Neon, 0.25), b = pr("s", V(1, 1, 1), C(p), R(renk):Lerp(BEYAZ, 0.75), M.Neon, 0), p = p, r = r }
		isinlar[id] = q
	end
	q.h, q.t = p, os.clock()
	if math.random() < 0.4 then
		sac(p, 4, R(renk), { boy = 1.4, hiz = 22, omur = 0.5 })
		salla(0.18, p)
	end
end
function X.solu(p, yaw, r, renk)
	local k = R(renk)
	local y = O.yon(yaw)
	local t = al("k")
	t.Size, t.Transparency = V(2, 2, 0.4), 1
	t.CFrame = CFrame.lookAt(p + V(0, 3, 0), p + V(0, 2, 0) + y * 10)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.LightEmission, e.Color = DOKU.ates, 0.9, ColorSequence.new(k:Lerp(BEYAZ, 0.4), k)
	e.Size, e.Transparency = NumberSequence.new(1.6, r * 0.2), NumberSequence.new(0.2, 1)
	e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.5, 0.6), NumberRange.new(r * 1.7, r * 1.9), Vector2.new(16, 8)
	e.EmissionDirection = Enum.NormalId.Front
	e.Rate = 0
	e.Parent = t
	t.Parent = KOK
	e:Emit(math.floor(10 * kalite) + 3)
	sonra(0.9, function()
		birak(t)
	end)
end
function X.canoldu(p, tur, renk)
	local k = R(renk)
	sac(p, 22, k, { boy = 1.2, hiz = 18, omur = 0.8 })
	sac(p, 8, Color3.fromRGB(70, 60, 80), { doku = "duman", boy = 2, uc = 1.6, hiz = 8, omur = 0.9, g = 6, isik = 0, say = 0.4 })
	Ses.cal(if I.Canavarlar[tur] and I.Canavarlar[tur].ai == "passive" then "animal" else "pop", 0.8, 0.8, p)
end
function X.devoldu(p, _, renk, h)
	local k = R(renk)
	for i = 0, 7 do
		sonra(i * 0.45, function()
			patlama(p + V(rnd(-0.4, 0.4) * h, rnd(0.1, 0.9) * h, rnd(-0.4, 0.4) * h), h * 0.22 + 3, k)
		end)
	end
	sonra(3.8, function()
		X.ofke(p, h * 1.2 + 14, renk)
		sutun(p, h * 0.3 + 3, 160, 2.4, k)
	end)
end
function X.devdogdu(p, _, renk, h)
	sutun(p, h * 0.3 + 4, 180, 2.6, R(renk))
	for i = 0, 3 do
		sonra(i * 0.5, function()
			X.sarsinti(p, h * 0.6 + 8 + i * 5, renk)
		end)
	end
	Ses.cal("kukre", 1, 0.8, p, 700)
end
function X.tutus(p)
	sac(p, 30, Color3.fromRGB(255, 140, 50), { doku = "ates", boy = 3, hiz = 20, omur = 0.9, g = 20 })
	Ses.cal("fire", 1, 1, p, 200)
end
function X.ayiniyor(_, sure)
	I.yay("ayiniyor", sure)
end
function X.taret(p, sure)
	local l = { pr("k", V(3, 1.2, 3), C(p + V(0, 0.6, 0)), Color3.fromRGB(90, 90, 104), M.Slate), pr("k", V(1.4, 3, 1.4), C(p + V(0, 2.6, 0)), Color3.fromRGB(120, 118, 130), M.Slate), pr("y", V(1.8, 1.8, 1.8), C(p + V(0, 5, 0)), Color3.fromRGB(95, 224, 255)) }
	local hl = halkaPar(14, Color3.fromRGB(95, 224, 255), 0.4, 0.2)
	yap(sure, function(u, t)
		l[3].CFrame = C(p + V(0, 5 + math.sin(t * 3) * 0.3, 0)) * A(0, t * 2, 0)
		halkaKoy(hl, p + V(0, 4.8, 0), 2.2, 0.3, 0.3, t * 2)
		if u > 0.95 then
			sayGor(l, (u - 0.95) * 20)
		end
	end, function()
		gecici(l)()
		gecici(hl)()
	end)
	Ses.cal("craft", 0.8, 0.8, p)
end
function X.anim(_, uid, ad, ko)
	I.yay("anim", uid, ad, ko)
	local p = game:GetService("Players"):GetPlayerByUserId(uid)
	local h = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not h or p == I.oyuncu then
		return -- kendi vuruşunu Kontrol gecikmesiz oynatır
	end
	F.savur(h.CFrame, ad, ko)
end
--- kılıç izi ve ses (kendi oyuncun ve başkaları)
local SESAD: { [string]: string } = { sword = "swing", dagger = "swing_fast", hammer = "swing_heavy", spear = "stab", axe = "swing", pickaxe = "swing", shovel = "swing", yumruk = "swing_fast", yuvarlan = "dash", at = "swing_fast" }
function F.savur(cf: CFrame, ad: string, ko: number?)
	local s = SESAD[ad]
	if s then
		Ses.cal(s, 0.7, 1, cf.Position)
	end
	if ad == "sword" or ad == "dagger" or ad == "axe" or ad == "hammer" then
		local r = if ad == "hammer" then 8 elseif ad == "dagger" then 5 else 7
		sonra(if ad == "hammer" then 0.2 else 0.08, function()
			local yaw = O.yaw(cf.LookVector.X, cf.LookVector.Z)
			local k = if ad == "hammer" then Color3.fromRGB(255, 220, 160) else Color3.fromRGB(240, 246, 255)
			if ko == 2 and ad ~= "dagger" then
				-- dikey son vuruş
				local l = {}
				for i = 1, 9 do
					l[i] = pr("k", V(0.3, 1.3, 1.2), C(), k, M.Neon, 0.3)
				end
				yap(0.22, function(u)
					for i, p in l do
						local a = 1.7 - (i / 9) * 2 * math.min(1, u * 2)
						p.CFrame = cf * A(a, 0, 0) * C(0, 0.6, -r)
						p.Transparency = 0.3 + u * 0.7
					end
				end, gecici(l))
			else
				yay(cf.Position - V(0, 1.4, 0), yaw, r, if ad == "dagger" then 0.8 else 1.1, k, 0.18, if ko == 1 then 1 else 2)
			end
		end)
	elseif ad == "spear" then
		sonra(0.08, function()
			local p = pr("k", V(0.3, 0.3, 9), cf * C(0.8, 0.2, -6), Color3.fromRGB(240, 246, 255), M.Neon, 0.3)
			yap(0.16, function(u)
				p.CFrame = cf * C(0.8, 0.2, -5 - u * 3)
				p.Transparency = 0.3 + u * 0.7
			end, gecici({ p }))
		end)
	end
end

-- ── yetenek görselleri ──
local Y: { [string]: (Vector3, number, Vector3, Color3) -> () } = {}
function Y.kor(p, yaw, _, k)
	sonra(0.16, function()
		for i = 0, 2 do
			sonra(i * 0.05, function()
				yay(p, yaw, 14 + i * 3, 1.2, k:Lerp(Color3.fromRGB(255, 220, 120), i * 0.25), 0.38, 1.6 + i)
			end)
		end
		sac(p + O.yon(yaw) * 9 + V(0, 2, 0), 26, k, { doku = "ates", boy = 2.6, hiz = 18, omur = 0.7, g = 14, en = 10 })
	end)
end
function Y.hucum(p, yaw, _, k)
	sac(p + V(0, 2, 0), 24, k, { boy = 1.1, hiz = 24, omur = 0.5 })
	dalga(p, 9, 0.4, k)
	Ses.cal("dash", 1, 0.8, p)
	yaw = yaw
end
function Y.duvar(p, _, _, k)
	local l = {}
	for i = 1, 8 do
		l[i] = pr("k", V(6, 9, 0.6), C(p), k, M.ForceField, 0.1)
	end
	yap(2.2, function(u, t)
		local y = math.min(1, t * 5) * (if u > 0.7 then (1 - u) / 0.3 else 1)
		for i, q in l do
			local a = i / 8 * TAU + t * 0.7
			q.CFrame = C(p + V(math.cos(a) * 9, 4.5 * y, math.sin(a) * 9)) * A(0, -a + math.pi / 2, 0)
			q.Transparency = 0.2 + (1 - y) * 0.8
		end
	end, gecici(l))
	dalga(p, 27, 0.8, k)
	Ses.cal("parry", 1, 0.6, p)
end
function Y.meteor(p, _, _, k)
	sutun(p, 4, 40, 0.7, k)
	sac(p, 30, k, { doku = "ates", boy = 2.4, hiz = 26, omur = 0.8, g = 10 })
	Ses.cal("fire", 1, 0.8, p)
end
function Y.adim(p, _, _, _)
	X.golge(p + V(0, 3, 0))
end
function Y.yelpaze(p, yaw, _, k)
	yay(p, yaw, 9, 0.7, k, 0.25, 3)
end
function Y.duman(p, _, _, _)
	for i = 0, 3 do
		sonra(i * 0.08, function()
			sac(p + V(rnd(-4, 4), 2, rnd(-4, 4)), 16, Color3.fromRGB(110, 100, 140), { doku = "duman", boy = 5, uc = 1.6, hiz = 10, omur = 1.4, g = 3, isik = 0.05, say = 0.2 })
		end)
	end
	Ses.cal("dash", 1, 0.6, p)
end
function Y.binpence(p, _, _, k)
	for i = 0, 13 do
		sonra(0.1 + i * 0.135, function()
			local h = I.yer()
			local c = if (h - p).Magnitude < 60 then h - V(0, 2.4, 0) else p
			yay(c, rnd(0, TAU), 15, 0.8, if i % 2 == 0 then k else Color3.fromRGB(200, 120, 255), 0.22, rnd(1, 6))
			Ses.cal("swing_fast", 0.5, 1.3, c)
		end)
	end
end
function Y.delici(p, yaw, _, k)
	yay(p, yaw, 6, 0.5, k, 0.3, 3)
	Ses.cal("shoot", 1, 0.7, p)
end
function Y.sicra(p, _, _, k)
	dalga(p, 8, 0.4, k)
	Ses.cal("dash", 1, 1.2, p)
end
function Y.yagmur(_, _, T, k)
	local l = halkaPar(26, k, 0.6, 0.2)
	halkaKoy(l, T, 18.6, 0.6, 0.4)
	yap(4.4, function(_, t, dt)
		if math.random() < dt * 26 * kalite then
			local a, d = rnd(0, TAU), math.sqrt(math.random()) * 18
			local q = T + V(math.cos(a) * d, 0, math.sin(a) * d)
			local o = pr("k", V(0.2, 5, 0.2), C(q + V(0, 50, 0)), k:Lerp(BEYAZ, 0.4))
			yap(0.28, function(u)
				o.CFrame = C(q + V(0, 50 * (1 - u) + 2, 0))
			end, function()
				birak(o)
				sac(q, 3, k, { boy = 0.6, hiz = 12, omur = 0.3 })
			end)
		end
		t = t
	end, gecici(l))
end
function Y.yildirim(p, _, _, k)
	sac(p + V(0, 3, 0), 24, k, { boy = 0.9, hiz = 26, omur = 0.4 })
end
function Y.yildiz(p, _, _, k)
	sac(p + V(0, 4, 0), 20, k, { boy = 1, hiz = 16, omur = 0.6, g = 0 })
end
function Y.ayaz(p, _, _, k)
	sonra(0.3, function()
		dalga(p, 26, 0.6, k, 3)
		dikenler(p, 24, Color3.fromRGB(190, 238, 255), 22, 7, 2.2)
		Ses.cal("ice", 1, 0.8, p)
	end)
end
function Y.sifa(p, _, _, k)
	local l = halkaPar(26, k, 0.6, 0.1)
	halkaKoy(l, p, 19, 0.7, 0.5)
	local d = disk(p, 19, k, 0.8)
	yap(6, function(u, t)
		halkaKoy(l, p, 19, 0.7, 0.5, t * 0.6)
		d.Transparency = 0.8 + math.max(0, u - 0.85) * 1.3
		if math.random() < 0.25 then
			local a, q = rnd(0, TAU), rnd(0, 17)
			sac(p + V(math.cos(a) * q, 1, math.sin(a) * q), 1, k, { boy = 1.1, hiz = 6, omur = 1.2, g = 12 })
		end
	end, function()
		gecici(l)()
		birak(d)
	end)
	Ses.cal("heal", 1, 1, p)
end
function Y.cokus(_, _, T, k)
	local l = halkaPar(30, k, 0.6, 0.2)
	halkaKoy(l, T, 26, 0.8, 0.5)
	yap(2.6, function(u)
		sayGor(l, 0.2 + u * 0.7)
	end, gecici(l))
end
function Y.ruhmizrak(p, yaw, _, k)
	yay(p, yaw, 7, 0.4, k, 0.3, 3)
	Ses.cal("cast", 1, 0.8, p)
end
function Y.kapan(_, _, T, k)
	sonra(0.26, function()
		dikenler(T, 17, Color3.fromRGB(70, 130, 60), 18, 7, 2.8, M.Grass)
		dalga(T, 17, 0.5, k)
		Ses.cal("agac_kir", 1, 1.1, T)
	end)
end
function Y.nefes(p, _, _, k)
	for i = 0, 2 do
		sonra(i * 0.18, function()
			dalga(p, 33, 0.9, k, 2)
		end)
	end
	sac(p + V(0, 2, 0), 44, k, { boy = 1.1, hiz = 24, omur = 1.3, g = 10, en = 14 })
	Ses.cal("heal", 1, 0.8, p)
end
function Y.ata(p, yaw, _, k)
	-- ruh ejderi: baştan kuyruğa akan parçalar
	local y = O.yon(yaw)
	local l = {}
	for i = 1, 16 do
		local s = if i == 1 then 5 elseif i == 2 then 3.4 else 4.6 - i * 0.24
		l[i] = pr(if i == 1 then "k" else "y", V(s, s, s * (if i == 1 then 1.4 else 1)), C(p), k:Lerp(BEYAZ, if i == 1 then 0.4 else i * 0.02), M.Neon, 0.25)
	end
	local kn = { pr("c", V(1, 9, 5), C(p), k, M.Neon, 0.35), pr("c", V(1, 9, 5), C(p), k, M.Neon, 0.35) }
	yap(2.2, function(u, t)
		for i, q in l do
			local s = t * 78 - 27 - i * 3.6
			local r = p + y * s + V(0, 6 + math.sin(t * 7 - i * 0.55) * 3, 0) + V(-y.Z, 0, y.X) * math.sin(t * 5 - i * 0.4) * 4
			q.CFrame = CFrame.lookAt(r, r + y)
			q.Transparency = if s < -30 then 1 else 0.25 + math.max(0, u - 0.8) * 3.7
		end
		for i, q in kn do
			local yn = if i == 1 then 1 else -1
			q.CFrame = l[4].CFrame * C(yn * 3, 1, 0) * A(0, 0, -yn * (1 + math.sin(t * 12) * 0.5)) * C(0, 4.5, 0)
		end
	end, function()
		gecici(l)()
		gecici(kn)()
	end)
	Ses.cal("roar_storm", 1, 1.1, p, 300)
end
function Y.sarsinti(p, _, _, k)
	sac(p, 14, k, { boy = 1, hiz = 16, omur = 0.4 })
	Ses.cal("swing_heavy", 1, 0.8, p)
end
function Y.taret(p, _, _, k)
	sac(p, 12, k, { boy = 0.9, hiz = 14, omur = 0.5 })
end
function Y.zirh(p, _, _, k)
	sac(p + V(0, 2, 0), 34, k, { doku = "ates", boy = 2.2, hiz = 12, omur = 0.9, g = 14 })
	dalga(p, 10, 0.5, k)
	Ses.cal("fire", 1, 0.9, p)
end
function Y.dagkiran(p, _, _, k)
	dalga(p, 10, 0.4, k)
	Ses.cal("swing_heavy", 1, 0.7, p)
end
function X.yetenek(p, key, uid, yaw, T, renk)
	I.yay("anim", uid, "yetenek", key)
	local f = Y[key]
	if f then
		f(p, yaw, T, R(renk))
	end
end

--- sunucudan gelen görsel
function F.fx(tip: string, p: Vector3, ...: any)
	local f = X[tip]
	if f then
		local ok, h = pcall(f, p, ...)
		if not ok then
			warn(`[efekt] {tip}: {h}`)
		end
	end
end

-- ── her kare ──
Run.PreRender:Connect(function(dt)
	dt = math.min(dt, 0.1)
	for i = #isler, 1, -1 do
		local q = isler[i]
		q.t += dt
		local u = math.min(1, q.t / q.s)
		local ok = pcall(q.f, u, q.t, dt)
		if u >= 1 or not ok then
			table.remove(isler, i)
			if q.son then
				pcall(q.son)
			end
		end
	end
	for id, m in mermiler do
		m.t += dt
		if m.t > m.omur + 0.4 then
			mermiSil(id)
			continue
		end
		if m.ev then
			local h = hedefYer(m.ev)
			if h then
				local hz = m.v.Magnitude
				m.v = (m.v.Unit:Lerp((h - m.p).Unit, math.min(1, dt * m.don))).Unit * hz
			end
		end
		m.v += V(0, -m.g * dt, 0)
		m.p += m.v * dt
		local b = if m.v.Magnitude > 0.1 then CFrame.lookAt(m.p, m.p + m.v) else C(m.p)
		if m.tip == "star" or m.tip == "bomb" then
			b *= A(m.t * 9, m.t * 7, 0)
		elseif m.tip == "knife" then
			b *= A(-m.t * 16, 0, 0)
		end
		for _, q in m.l do
			q[1].CFrame = b * q[2]
		end
	end
	local n = os.clock()
	for id, q in isinlar do
		if n - q.t > 0.25 then
			birak(q.a)
			birak(q.b)
			isinlar[id] = nil
		else
			local e = I.canliBul and I.canliBul(id)
			local bas = if e then e.agiz or e.part.Position else q.p
			local d = (q.h - bas).Magnitude
			if d > 1 then
				local cf = CFrame.lookAt((bas + q.h) / 2, q.h) * A(0, math.pi / 2, 0)
				local w = q.r * 1.3 * (1 + math.sin(n * 40) * 0.1)
				q.a.Size, q.b.Size = V(d, w, w), V(d, w * 0.5, w * 0.5)
				q.a.CFrame, q.b.CFrame = cf, cf
			end
		end
	end
	F.sallanti = math.max(0, F.sallanti - dt * 1.9)
end)
I.uzerine("sallan", function(g, s)
	for i = 0, math.floor((s or 0.4) / 0.2) do
		sonra(i * 0.2, function()
			salla(g)
		end)
	end
end)
F.dalga, F.sutun, F.yay, F.disk, F.halkaPar, F.halkaKoy = dalga, sutun, yay, disk, halkaPar, halkaKoy
D, H, TS = D, H, TS
return F
