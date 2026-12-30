--!strict
-- Ejder Ekspresi, Şafak Rampası'ndaki roket ve yel değirmenleri
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local F = require(script.Parent:WaitForChild("Efekt") :: ModuleScript) :: any
local Ses = require(script.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local CS = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local D, H, X = I.D, I.H, I.X
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local T = {}
local VAGON = { 0, -34, -62, -90 }
T.VAGON = VAGON
local KOK = Instance.new("Folder")
KOK.Name = "TrenRoket"
KOK.Parent = workspace

-- ── tren ──
local arac: { any } = {}
local yol = 0
local duman = Instance.new("ParticleEmitter")
duman.Texture = F.DOKU.duman
duman.Color = ColorSequence.new(Color3.fromRGB(226, 224, 228), Color3.fromRGB(150, 146, 156))
duman.Size = NumberSequence.new(2, 9)
duman.Transparency = NumberSequence.new(0.25, 1)
duman.Lifetime = NumberRange.new(1.6, 2.6)
duman.Speed = NumberRange.new(9, 14)
duman.Acceleration = V(0, 4, 0)
duman.EmissionDirection = Enum.NormalId.Top
duman.Rate = 0
local baca = Instance.new("Part")
baca.Name = "Baca"
baca.Anchored, baca.CanCollide, baca.CanQuery, baca.CanTouch, baca.Transparency, baca.Size = true, false, false, false, 1, V(1.4, 0.4, 1.4)
duman.Parent = baca
baca.Parent = KOK
local sonDur: number? = nil
local dudT = 0
--- oyuncunun vagondaki yeri
function T.koltuk(v: number): CFrame
	local s = D.hat.tren(I.zaman())
	return D.hat.arac(s, VAGON[v], 9)
end
local function tren(dt: number, kp: Vector3)
	local s, hiz, dur, _, _, kalan = D.hat.tren(I.zaman())
	local bas = D.hat.yer(s)
	local uz = (bas - kp).Magnitude
	if uz > 1100 then
		for _, a in arac do
			a.model:Destroy()
		end
		arac = {}
		duman.Rate = 0
		Ses.ortam("tren", 0)
		sonDur = dur
		return
	end
	if #arac < 4 then
		local r = X.kur(X.vagon(#arac + 1), 1, "Vagon" .. #arac + 1)
		r.model.Parent = KOK
		-- vagonların zemini ve yanları tutar: üstünde yürünebilir
		table.insert(arac, r)
	end
	yol += hiz * dt
	for i, r in arac do
		local cf = D.hat.arac(s, VAGON[i], 9)
		local a = A(-yol / 1.6, 0, 0)
		for ad, n in r.no do
			if ad:sub(1, 1) == "t" then
				r.r[n] = a
			end
		end
		if hiz > 1 then
			cf *= A(0, 0, math.sin(yol * 0.11 + i) * 0.006) * C(0, math.abs(math.sin(yol * 0.23 + i * 2)) * 0.06, 0)
		end
		workspace:BulkMoveTo(r.parca, X.durus(r, cf), Enum.BulkMoveMode.FireCFrameChanged)
		if i == 1 then
			baca.CFrame = cf * C(0, 13.4, -6)
		end
	end
	duman.Rate = if hiz > 1 then 14 + hiz * 0.12 else 4
	Ses.ortam("tren", math.clamp(1.1 - uz / 300, 0, 0.7) * math.clamp(hiz / 40, 0, 1))
	if dur ~= sonDur then
		if uz < 420 then
			if dur then
				Ses.cal("fren", 0.7, 1, bas, 420)
				Ses.cal("kapi", 0.5, 1, bas, 200)
			else
				Ses.cal("duduk", 1, 1, bas, 600)
			end
		end
		sonDur = dur
	end
	if dur and kalan < 5 and os.clock() > dudT and uz < 300 then
		dudT = os.clock() + 8
		Ses.cal("duduk", 0.7, 1.05, bas, 500)
	end
end

-- ── roket ──
local roket: any = nil
local alev: BasePart? = nil
local sonSay = 99
local function roketKare(kp: Vector3)
	local s = D.yer.rampa
	local yer = V(s.x, s.y + 3, s.z)
	local uz = ((yer - kp) * V(1, 0, 1)).Magnitude
	local d = H.roket(I.zaman())
	local yuk = if d <= 0 then 0 else 3.2 * d * d + d * 2
	if uz > 1000 or yuk > 2600 then
		if roket then
			roket.model:Destroy()
			roket = nil
			if alev then
				alev:Destroy()
				alev = nil
			end
			Ses.ortam("roket", 0)
		end
		return
	end
	if not roket then
		roket = X.kur(X.roket(), 1.2, "Roket")
		roket.model.Parent = KOK
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = true, false, false, false, 1, V(8, 1, 8)
		for i, q in { { F.DOKU.ates, 9, Color3.fromRGB(255, 196, 96), 0.6, 0.95 }, { F.DOKU.duman, 16, Color3.fromRGB(236, 232, 232), 2.6, 0 } } :: { any } do
			local e = Instance.new("ParticleEmitter")
			e.Name = if i == 1 then "Alev" else "Duman"
			e.Texture, e.Color, e.LightEmission = q[1], ColorSequence.new(q[3]), q[5]
			e.Size, e.Transparency = NumberSequence.new(q[2], q[2] * (if i == 1 then 0.2 else 2.6)), NumberSequence.new(0.1, 1)
			e.Lifetime, e.Speed = NumberRange.new(q[4] * 0.7, q[4]), NumberRange.new(40, 70)
			e.EmissionDirection, e.SpreadAngle = Enum.NormalId.Bottom, Vector2.new(if i == 1 then 8 else 40, if i == 1 then 8 else 40)
			e.Rate = 0
			e.Parent = p
		end
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = Color3.fromRGB(255, 190, 100), 60, 0
		l.Parent = p
		p.Parent = KOK
		alev = p
	end
	local tit = if d > -4 and d < 12 then math.sin(os.clock() * 50) * 0.12 else 0
	local cf = C(yer + V(tit, yuk, 0)) * A(math.min(0.24, yuk * 0.00012), 0, 0)
	workspace:BulkMoveTo(roket.parca, X.durus(roket, cf), Enum.BulkMoveMode.FireCFrameChanged)
	local p: any = alev
	p.CFrame = cf * C(0, 1, 0)
	local at = d > -3 and d < 40
	p.Alev.Rate = if at then 70 else 0
	p.Duman.Rate = if at and yuk < 500 then 46 elseif d > -H.ROKET.geri and d <= 0 then 6 else 0
	p.PointLight.Brightness = if at then 5 else 0
	if at then
		F.salla(0.7 * math.clamp(1 - uz / 520, 0, 1) * math.clamp(1 - yuk / 900, 0, 1))
	end
	Ses.ortam("roket", if at then math.clamp(1.2 - uz / 700, 0, 1) * math.clamp(1 - yuk / 1500, 0, 1) else 0)
	-- geri sayım
	if d < 0 and d > -10.5 and uz < 420 then
		local n = math.ceil(-d)
		if n ~= sonSay then
			sonSay = n
			I.yay("gerisayim", n)
			Ses.cal("geri", 0.8, 1)
		end
	elseif d >= 0 and sonSay ~= 0 then
		sonSay = 0
		if d < 3 and uz < 420 then
			I.yay("gerisayim", 0)
			Ses.cal("atesle", 1, 1)
		end
	end
end

-- ── değirmenler ──
local kanat: { [Instance]: any } = {}
local function kanatEkle(m: Instance)
	if m:IsA("Model") then
		local y = m:GetAttribute("Yon")
		if typeof(y) == "CFrame" then
			kanat[m] = { y = y, g = m:GetPivot(), a = math.random() * 6 }
		end
	end
end
for _, m in CS:GetTagged("Degirmen") do
	kanatEkle(m)
end
CS:GetInstanceAddedSignal("Degirmen"):Connect(kanatEkle)
CS:GetInstanceRemovedSignal("Degirmen"):Connect(function(m)
	kanat[m] = nil
end)

local kare = 0
Run.PreRender:Connect(function(dt)
	kare += 1
	local kam = workspace.CurrentCamera
	if not kam then
		return
	end
	local kp = kam.CFrame.Position
	tren(math.min(dt, 0.1), kp)
	roketKare(kp)
	for m, q in kanat do
		if (q.y.Position - kp).Magnitude < 420 then
			q.a += dt * 0.5 * (1 + (I.havaSid or 0))
			;(m :: Model):PivotTo(q.y * A(0, 0, q.a) * q.y:Inverse() * q.g)
		end
	end
end)
return T
