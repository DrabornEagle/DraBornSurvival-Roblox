--!strict
-- Gökyüzü: gece-gündüz, on bir yüzlü ay, hava, afet görüntüleri, sis, bulut, gece ışıkları, müzik seçimi
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local F = require(script.Parent:WaitForChild("Efekt") :: ModuleScript) :: any
local Ses = require(script.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local L = game:GetService("Lighting")
local CS = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local O, D, H, X = I.O, I.D, I.H, I.X
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local smooth = O.smooth :: (number, number, number) -> number
local G = {}
G.menu = false -- menüdeyken saat sabitlenir
local function bul(sinif: string, ad: string): any
	local o = L:FindFirstChild(ad)
	if not o then
		o = Instance.new(sinif :: any)
		o.Name = ad
		o.Parent = L
	end
	return o
end
local hava, renk, parilti = bul("Atmosphere", "Hava"), bul("ColorCorrectionEffect", "Renk"), bul("BloomEffect", "Parilti")
local bulut: any = Instance.new("Clouds")
bulut.Cover, bulut.Density, bulut.Color = 0.5, 0.35, Color3.new(1, 1, 1)
bulut.Parent = workspace.Terrain
local KOK = Instance.new("Folder")
KOK.Name = "Gokyuzu"
KOK.Parent = workspace
local rgb = Color3.fromRGB

-- ── gece ışıkları ──
local lambalar: { [BasePart]: Color3 } = {}
local geceG = -1
local function lamba(p: BasePart, o: number)
	local r = lambalar[p]
	p.Material = if o > 0.4 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Color = r:Lerp(rgb(90, 88, 96), (1 - o) * 0.55)
	for _, l in p:GetChildren() do
		if l:IsA("Light") then
			l.Enabled = o > 0.2
		end
	end
end
local function lambaEkle(p: Instance)
	if p:IsA("BasePart") then
		lambalar[p] = p.Color
		if geceG >= 0 then
			lamba(p, geceG)
		end
	end
end
for _, p in CS:GetTagged("GeceIsik") do
	lambaEkle(p)
end
CS:GetInstanceAddedSignal("GeceIsik"):Connect(lambaEkle)
CS:GetInstanceRemovedSignal("GeceIsik"):Connect(function(p)
	lambalar[p :: BasePart] = nil
end)

-- ── ay ──
local AYU = 480 -- kameradan uzaklık
local ayRig: any = nil
local ayKey: string? = nil
local ayInis: number? = nil
local function ayKur(key: string)
	if ayKey == key then
		return
	end
	ayKey = key
	if ayRig then
		ayRig.model:Destroy()
	end
	ayRig = X.kur(X.ay(key), 3.4, "Ay")
	for _, p in ayRig.model:GetChildren() do
		if p:IsA("BasePart") then
			p.CastShadow = false
		end
	end
	ayRig.model.Parent = KOK
end
I.uzerine("ayiniyor", function()
	ayInis = os.clock()
	Ses.cal("ulu", 1, 0.6)
end)

-- ── yağışlar ──
local yagis = Instance.new("Part")
yagis.Name = "Yagis"
yagis.Anchored, yagis.CanCollide, yagis.CanQuery, yagis.CanTouch, yagis.Transparency = true, false, false, false, 1
yagis.Size = V(70, 1, 70)
yagis.Parent = KOK
local function yay(ad: string, o: { [string]: any }): ParticleEmitter
	local e: any = Instance.new("ParticleEmitter")
	e.Name = ad
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Rate = 0
	e.LightInfluence = 0.6
	for k, v in o do
		e[k] = v
	end
	e.Parent = yagis
	return e
end
local KIV, DUM = F.DOKU.kiv, F.DOKU.duman
local E: { [string]: any } = {
	rain = { yay("Yagmur", { Texture = KIV, Color = ColorSequence.new(rgb(190, 215, 240)), Size = NumberSequence.new(0.5), Squash = NumberSequence.new(2.4), Speed = NumberRange.new(84, 100), Lifetime = NumberRange.new(0.55), Transparency = NumberSequence.new(0.45), Orientation = Enum.ParticleOrientation.FacingCameraWorldUp }), 420 },
	snow = { yay("Kar", { Texture = KIV, Color = ColorSequence.new(rgb(255, 255, 255)), Size = NumberSequence.new(0.42), Speed = NumberRange.new(11, 16), Lifetime = NumberRange.new(3.4), Transparency = NumberSequence.new(0.1, 0.4), SpreadAngle = Vector2.new(14, 14), RotSpeed = NumberRange.new(-60, 60) }), 190 },
	dust = { yay("Toz", { Texture = DUM, Color = ColorSequence.new(rgb(222, 178, 118)), Size = NumberSequence.new(7, 13), Speed = NumberRange.new(10, 20), Lifetime = NumberRange.new(2.2), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(1, 1) }), Acceleration = V(26, 0, 8), LightEmission = 0 }), 34 },
	spore = { yay("Spor", { Texture = KIV, Color = ColorSequence.new(rgb(214, 150, 255), rgb(120, 255, 220)), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(1, 0) }), Speed = NumberRange.new(2, 6), Lifetime = NumberRange.new(5, 7), LightEmission = 1, SpreadAngle = Vector2.new(50, 50), Acceleration = V(0.6, 0.3, 0.4) }), 34 },
	ash = { yay("Kul", { Texture = DUM, Color = ColorSequence.new(rgb(96, 88, 92)), Size = NumberSequence.new(0.4), Speed = NumberRange.new(6, 10), Lifetime = NumberRange.new(5), Transparency = NumberSequence.new(0.1, 0.6), SpreadAngle = Vector2.new(20, 20), LightEmission = 0 }), 60 },
}
E.sand = E.dust
E.storm = E.rain
-- { sis yoğunluğu, sis rengi, bulut örtüsü, ışık kısma }
local HAVA: { [string]: { any } } = {
	clear = { 0, rgb(200, 215, 235), 0.45, 0 }, rain = { 0.1, rgb(150, 164, 182), 0.85, 0.28 }, storm = { 0.16, rgb(112, 124, 146), 1, 0.45 }, snow = { 0.15, rgb(220, 230, 242), 0.85, 0.12 }, sand = { 0.24, rgb(226, 188, 122), 0.6, 0.2 }, dust = { 0.18, rgb(206, 142, 98), 0.55, 0.16 },
	spore = { 0.07, rgb(176, 138, 214), 0.6, 0.12 }, ash = { 0.12, rgb(118, 100, 104), 0.8, 0.26 },
}

-- ── hortum, kum hortumu ──
local hunCiz: { any } = {}
local function hortumlar(n: number, b: number, s: number, t: number, kum: boolean)
	while #hunCiz < n do
		local koy, sil = F.huni(17, 120, if kum then rgb(224, 186, 116) else rgb(148, 152, 166), 13)
		table.insert(hunCiz, { koy, sil })
	end
	while #hunCiz > n do
		local q = table.remove(hunCiz)
		q[2]()
	end
	for i = 1, n do
		local x, z = H.hortum(t, b, s, i - 1)
		local p = V(x, D.yukseklik(x, z), z)
		hunCiz[i][1](p, t)
		if math.random() < 0.3 then
			F.sac(p + V(0, 3, 0), 3, if kum then rgb(214, 176, 110) else rgb(130, 126, 124), { doku = "duman", boy = 9, uc = 1.6, hiz = 30, omur = 1.1, g = 14, isik = 0, say = 0.5, en = 16 })
		end
	end
end

-- ── oyuncu ışığı: mağarada ve gecede yolu biraz aydınlatır ──
local el = Instance.new("PointLight")
el.Name = "Goz"
el.Color, el.Range, el.Brightness, el.Shadows = rgb(255, 226, 184), 26, 0, false
-- ışık kendi parçasında durur: karakter yok olunca onunla gitmesin
local elP = Instance.new("Part")
elP.Name = "GozIsigi"
elP.Anchored, elP.CanCollide, elP.CanQuery, elP.CanTouch, elP.Transparency, elP.Size = true, false, false, false, 1, Vector3.new(0.2, 0.2, 0.2)
el.Parent = elP
elP.Parent = KOK

local yagS, sis, sisR, ort, kis = 0, 0.26, rgb(200, 215, 235), 0.45, 0
local kapT, kap = 0, false
local cakT, cak = 0, 0
local ayYuk = 0
local sonTip = "clear"
local isinP = RaycastParams.new()
isinP.FilterType = Enum.RaycastFilterType.Exclude
isinP.IgnoreWater = true
local kare = 0
local muzT = 0
G.devMuzik = nil :: string?
G.zorMuzik = nil :: string?

local function muzikSec(p: Vector3, f: number, afet: string?, magara: boolean): string
	if G.zorMuzik then
		return G.zorMuzik :: string
	end
	if G.devMuzik then
		return G.devMuzik :: string
	end
	if I.tren then
		return "yolculuk"
	end
	if afet then
		return "afet"
	end
	if magara then
		return "cave"
	end
	if math.abs(p.X) < 170 and math.abs(p.Z) < 170 and not H.geceMi(f) then
		return "ocak"
	end
	if H.geceMi(f) then
		return "night"
	end
	if f > 0.95 or f < 0.07 then
		return "safak"
	end
	return I.Biyomlar[I.iklim + 1].music
end

I.uzerine("cakti", function()
	cak = 1
end)

Run.PreRender:Connect(function(dt)
	dt = math.min(dt, 0.1)
	kare += 1
	local kam = workspace.CurrentCamera
	if not kam then
		return
	end
	local kp = kam.CFrame.Position
	local t = I.zaman()
	local gun, f = H.gun(t)
	if G.menu then
		f = 0.605 + (os.clock() * 0.0004) % 0.02
	end
	L.ClockTime = H.saat(f)
	local gece = smooth(0.6, 0.655, f) * smooth(0.998, 0.945, f) -- 0 gündüz 1 gece
	local ay = H.ay(gun)
	local b = D.iklim(kp.X, kp.Z)
	I.iklim = b
	local yer = D.yukseklik(kp.X, kp.Z)
	local der = smooth(8, 26, yer - kp.Y) -- yerin altı
	local tip, sid = H.hava(t, b)
	if gece > 0.6 and ay.hava ~= "" and not G.menu then
		tip, sid = if ay.hava == "simsek" then "storm" else ay.hava, 0.6
	end
	local afet, ag, as = H.olay(t, b)
	if afet and ag <= 0 then
		afet = nil
	end
	if afet == "tipi" then
		tip, sid = "snow", 1.6
	elseif afet == "firtina" or afet == "simsek" or afet == "hortum" then
		tip, sid = "storm", 1.2
	elseif afet == "kumhortum" then
		tip, sid = "sand", 1.4
	elseif afet == "goktasi" then
		tip, sid = "ash", 1
	end
	I.havaTip, I.havaSid, I.afet = tip, sid, afet
	-- yukarısı kapalı mı
	if os.clock() > kapT then
		kapT = os.clock() + 0.35
		isinP.FilterDescendantsInstances = { F.kok, KOK, I.kar() or KOK, workspace:WaitForChild("Canlilar") }
		kap = workspace:Raycast(kp + V(0, 1, 0), V(0, 80, 0), isinP) ~= nil
	end
	-- yağış
	local kal = I.ayar("efekt", 1) :: number
	yagis.CFrame = C(kp.X, kp.Y + (if tip == "rain" or tip == "storm" or tip == "snow" then 26 else 14), kp.Z) + kam.CFrame.LookVector * V(14, 0, 14)
	for k, e in E do
		if k ~= "storm" and k ~= "sand" then
			local ac = (E[tip] == e) and not kap and der < 0.4
			e[1].Rate = if ac then e[2] * math.min(sid, 1.6) * kal else 0
		end
	end
	sonTip = tip
	local h = HAVA[tip] or HAVA.clear
	yagS += (sid - yagS) * math.min(1, dt * 0.6)
	local hs = math.min(1.5, sid)
	sis += (0.24 + h[1] * hs + gece * 0.03 + der * 0.1 - sis) * math.min(1, dt * 0.7)
	sisR = sisR:Lerp(h[2]:Lerp(I.Biyomlar[b + 1] and Color3.fromRGB(table.unpack(I.Biyomlar[b + 1].map)) or h[2], 0.12), math.min(1, dt * 0.7))
	ort += ((if tip == "clear" then 0.45 else 0.45 + (h[3] - 0.45) * math.min(1, hs)) - ort) * math.min(1, dt * 0.4)
	kis += (h[4] * math.min(1, hs) - kis) * math.min(1, dt * 0.7)
	-- şimşek ışığı
	if tip == "storm" and os.clock() > cakT and der < 0.5 then
		cakT = os.clock() + 5 + math.random() * 12
		cak = 0.8
		task.delay(0.6 + math.random() * 1.6, function()
			Ses.cal("thunder", 0.6, 0.8 + math.random() * 0.3)
		end)
	end
	cak = math.max(0, cak - dt * 3.6)
	if kare % 2 == 0 then
		local gokR = if ay.gok then Color3.new(math.min(1, ay.gok[1] * 0.42), math.min(1, ay.gok[2] * 0.42), math.min(1, ay.gok[3] * 0.42)) else rgb(96, 100, 148)
		local ayI = Color3.new(math.min(1, ay.isik[1] * 0.74), math.min(1, ay.isik[2] * 0.76), math.min(1, ay.isik[3] * 0.86))
		hava.Density = math.clamp(sis, 0.1, 0.62)
		hava.Haze = 1 + yagS * 1.4
		hava.Color = sisR:Lerp(gokR, gece * 0.78)
		hava.Decay = rgb(106, 124, 160):Lerp(gokR:Lerp(Color3.new(0, 0, 0), 0.45), gece)
		hava.Glare = 0.2 * (1 - gece)
		L.Brightness = (2.5 * (1 - kis) * (1 - gece) + 1.15 * gece) * (1 - der * 0.6) + cak * 3
		L.OutdoorAmbient = rgb(128, 128, 138):Lerp(gokR:Lerp(rgb(92, 96, 134), 0.5), gece):Lerp(rgb(20, 20, 28), der * 0.7):Lerp(Color3.new(1, 1, 1), cak * 0.5)
		L.Ambient = rgb(74, 74, 84):Lerp(rgb(56, 58, 82), gece):Lerp(rgb(34, 34, 46), der)
		L.EnvironmentDiffuseScale = 0.6 * (1 - gece * 0.5) * (1 - der * 0.8)
		L.EnvironmentSpecularScale = 0.6 * (1 - der * 0.7)
		renk.TintColor = Color3.new(1, 1, 1):Lerp(ayI, gece * (1 - der) * 0.85)
		renk.Saturation = 0.12 - kis * 0.2 + gece * 0.06
		renk.Brightness = gece * 0.03
		parilti.Intensity = 0.5 + gece * 0.4
		bulut.Cover, bulut.Density = math.clamp(ort - gece * 0.12, 0, 1), 0.3 + kis * 0.9
		bulut.Color = rgb(255, 255, 255):Lerp(rgb(120, 126, 142), kis * 1.6):Lerp(gokR:Lerp(rgb(60, 62, 84), 0.4), gece)
	end
	-- lambalar: yumuşak geçiş, yalnız değişince
	local gq = math.floor(gece * 5 + 0.5) / 5
	if gq ~= geceG and kare % 20 == 0 then
		geceG = gq
		task.spawn(function()
			local n = 0
			for p in lambalar do
				lamba(p, gq)
				n += 1
				if n % 60 == 0 then
					task.wait()
				end
			end
		end)
	end
	-- el ışığı
	local hrp = I.hrp()
	if hrp then
		elP.CFrame = hrp.CFrame
		el.Brightness = math.max(gece * 0.7, der * 1.1)
	end
	-- ay
	local inik = false
	for q in I.canlar or {} do
		if q:GetAttribute("Tur") == "disliay" then
			inik = true
			break
		end
	end
	local hd = if (gece > 0.02 and not inik) then 1 else 0
	ayYuk += (hd - ayYuk) * math.min(1, dt * 0.7)
	if ayYuk > 0.02 then
		ayKur(ay.key)
		if kare % 3 == 0 then
			local u = math.clamp((f - 0.6) / 0.4, 0, 1)
			local aci = -0.9 + u * 1.8
			local yuk = 0.36 + math.sin(u * math.pi) * 0.42
			local uz = AYU
			local olc = ayYuk
			if ayInis then
				local q = (os.clock() - (ayInis :: number)) / 9
				if q >= 1 then
					ayInis = nil
				else
					uz = AYU * (1 - q * 0.62)
					yuk = yuk * (1 - q * 0.5)
				end
			end
			local yn = V(math.sin(aci) * math.cos(yuk), math.sin(yuk), -math.cos(aci) * math.cos(yuk))
			local p = kp + yn * uz - V(0, 46 + (1 - olc) * 260, 0)
			local cf = CFrame.lookAt(p, V(kp.X, p.Y - (p.Y - kp.Y) * 0.35, kp.Z))
			local rig = ayRig
			local sn = os.clock()
			X.dondur(rig, "govde", A(0, math.sin(sn * 0.3) * 0.06, math.sin(sn * 0.23) * 0.05))
			X.dondur(rig, "cene", A(-(0.12 + math.max(0, math.sin(sn * 0.5)) * 0.3), 0, 0))
			for i = 0, 6 do
				X.dondur(rig, "tas" .. i, A(0, sn * (0.12 + i * 0.012), 0))
			end
			X.dondur(rig, "disl", A(sn * 0.6, 0, 0))
			X.dondur(rig, "disr", A(-sn * 0.6, 0, 0))
			X.dondur(rig, "kanl", A(0, 0, math.sin(sn * 1.4) * 0.3))
			X.dondur(rig, "kanr", A(0, 0, -math.sin(sn * 1.4) * 0.3))
			workspace:BulkMoveTo(rig.parca, X.durus(rig, cf), Enum.BulkMoveMode.FireCFrameChanged)
		end
	elseif ayRig then
		ayRig.model:Destroy()
		ayRig, ayKey = nil, nil
	end
	-- hortumlar
	if afet == "hortum" or afet == "kumhortum" then
		hortumlar(if afet == "kumhortum" then 2 else 1, b, as, t, afet == "kumhortum")
		if hrp then
			local x, z = H.hortum(t, b, as, 0)
			Ses.ortam("kasirga", math.clamp(1.2 - (V(x, 0, z) - hrp.Position * V(1, 0, 1)).Magnitude / 260, 0, 0.8))
		end
	else
		if #hunCiz > 0 then
			hortumlar(0, b, 0, t, false)
		end
		Ses.ortam("kasirga", 0)
	end
	-- ortam sesleri ve müzik
	if kare % 6 == 0 then
		local ic = if kap or der > 0.4 then 0.3 else 1
		Ses.ortam("yagmur", if tip == "rain" or tip == "storm" then 0.4 * math.min(1, sid) * ic else 0)
		Ses.ortam("tipi", if tip == "snow" and sid > 0.8 then 0.5 * ic else 0)
		Ses.ortam("ruzgar", math.max(if tip == "sand" or tip == "dust" then 0.4 * ic else 0, smooth(120, 230, kp.Y) * 0.35))
		if os.clock() > muzT then
			muzT = os.clock() + 1.2
			Ses.muzik(if I.oyunda then muzikSec(kp, f, afet, der > 0.6) else "menu")
		end
	end
end)
G.havaTip = function()
	return sonTip
end
return G
