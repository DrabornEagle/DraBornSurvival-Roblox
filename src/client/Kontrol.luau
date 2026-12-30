--!strict
-- Kontroller: hareket hızı, vuruş, yay, kalkan, kaçınma, yetenek, hedef kilidi, blok kurma, kazma, uçuş, tren yolculuğu, kamera
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local F = require(script.Parent:WaitForChild("Efekt") :: ModuleScript) :: any
local Poz = require(script.Parent:WaitForChild("Poz") :: ModuleScript) :: any
local Canlandir = require(script.Parent:WaitForChild("Canlandir") :: ModuleScript) :: any
local Tren = require(script.Parent:WaitForChild("TrenRoket") :: ModuleScript) :: any
local Ses = require(script.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local O, D = I.O, I.D
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local K = {}
K.kosu = false
K.basili = false
K.blokla = false
local vurT, komboT, kombo, gerT, kacT, kulT, yerT = 0, 0, 0, 0, 0, 0, 0
local yuzT, yuzY = 0, 0 -- hedefe dönük kalma
local don = 0 -- blok yönü
local fareP: Vector3? = nil
local isinP = RaycastParams.new()
isinP.FilterType = Enum.RaycastFilterType.Exclude
isinP.IgnoreWater = true
local function suz(): RaycastParams
	isinP.FilterDescendantsInstances = { I.kar() or F.kok, F.kok, Canlandir.kok, workspace:WaitForChild("Canlilar"), workspace:WaitForChild("Esyalar") }
	return isinP
end
local function can(): boolean
	local h = I.hum()
	return I.oyunda and h ~= nil and h.Health > 0 and not I.oldu
end
local function sersem(): boolean
	return I.bf.sersem ~= nil
end

-- ── nişan ──
--- bakış ışını: fare varsa imleçten, yoksa ekran ortasından
local function bakis(): Ray
	local kam = workspace.CurrentCamera
	if not I.dokunmatik() and not I.kol() and UIS.MouseEnabled then
		local m = UIS:GetMouseLocation()
		return kam:ViewportPointToRay(m.X, m.Y)
	end
	local v = kam.ViewportSize
	return kam:ViewportPointToRay(v.X / 2, v.Y * 0.46)
end
local function fareli(): boolean
	return not I.dokunmatik() and not I.kol() and UIS.MouseEnabled
end
local function on(): Vector3
	local h = I.hrp()
	local y = h and h.CFrame.LookVector or V(0, 0, -1)
	return V(y.X, 0, y.Z).Unit
end
--- vuruş/büyü hedefi: önce kilit, sonra yakın düşman, sonra imleç ya da bakış yönü
local function hedef(menzil: number, genis: number?): (Vector3, BasePart?)
	local h = I.hrp() :: BasePart
	local kl = I.kilit :: BasePart?
	if kl and kl.Parent and (kl.Position - h.Position).Magnitude < menzil + 60 then
		return kl.Position, kl
	end
	if fareli() then
		local r = bakis()
		-- imlecin üstündeki canlı
		local en, b = 1e9, nil
		for p, e in I.canlar do
			if e.k ~= "ol" then
				local q = p.Position - r.Origin
				local t = q:Dot(r.Direction)
				local uz = (r.Origin + r.Direction * t - p.Position).Magnitude - math.max(p.Size.X, p.Size.Y) * 0.6
				if t > 0 and uz < 2.4 and t < en and (p.Position - h.Position).Magnitude < menzil + e.boy then
					en, b = t, p
				end
			end
		end
		if b then
			return (b :: BasePart).Position, b
		end
		local c = workspace:Raycast(r.Origin, r.Direction * 500, suz())
		local p = if c then c.Position else r.Origin + r.Direction * 260
		return p, nil
	end
	local kam = workspace.CurrentCamera
	local bk = kam.CFrame.LookVector
	local hm = I.hum()
	local yon = if hm and hm.MoveDirection.Magnitude > 0.2 then hm.MoveDirection else on()
	local b = Canlandir.hedef(h.Position, yon, menzil, genis or -0.4) or Canlandir.hedef(h.Position, bk, menzil, 0.2)
	if b then
		return b.Position, b
	end
	return h.Position + on() * math.min(menzil, 40), nil
end
K.hedef = hedef
local function don_(p: Vector3, sure: number)
	local h = I.hrp()
	if h then
		local d = p - h.Position
		if V(d.X, 0, d.Z).Magnitude > 0.6 then
			yuzY, yuzT = O.yaw(d.X, d.Z), os.clock() + sure
		end
	end
end
local function kilitNo(p: BasePart?): number?
	return if p then p:GetAttribute("Id") :: number else nil
end

--- işaret edilen yapı ya da kazılacak nokta
local function kazi(): (any, Vector3?)
	local h = I.hrp() :: BasePart
	local bas = h.Position + V(0, 1.6, 0)
	local yn: Vector3
	if fareli() then
		local r = bakis()
		local c = workspace:Raycast(r.Origin, r.Direction * 120, suz())
		if not c or (c.Position - h.Position).Magnitude > 22 then
			return nil, nil
		end
		yn = c.Position + r.Direction * 0.4 - bas
	else
		yn = workspace.CurrentCamera.CFrame.LookVector * 16
	end
	local c = workspace:Raycast(bas, yn.Unit * math.min(21, yn.Magnitude + 0.6), suz())
	if not c and not fareli() then
		c = workspace:Raycast(bas + on() * 3.4, V(0, -8, 0), suz())
	end
	if not c then
		return nil, nil
	end
	local m: Instance? = c.Instance
	while m and m ~= workspace do
		if m:IsA("Model") and m:GetAttribute("Blok") then
			return m, c.Position
		end
		m = m.Parent
	end
	if c.Instance == workspace.Terrain then
		return c.Position - c.Normal * 1.2, c.Position
	end
	return nil, nil
end
K.kazi = kazi

-- ── vuruş ──
local function vurus()
	local h = I.hrp()
	if not h or not can() or sersem() or I.tren then
		return
	end
	local n = os.clock()
	local _, e = I.eldeki()
	local tur = e and e.kind
	local silah = e and (e.type == "weapon" or e.type == "tool")
	local bekle = if silah then e.spd else 0.45
	if n - vurT < bekle * 0.9 then
		return
	end
	vurT = n
	local menzil = if tur == "bow" then 190 elseif tur == "staff" then 130 else (if silah then e.reach else 2.4) * 2.7 + 7
	local p, q = hedef(menzil, if tur == "bow" or tur == "staff" then 0.1 else nil)
	don_(p, 0.36)
	if tur == "bow" then
		local ger = math.clamp((n - gerT) / 0.75, 0.25, 1)
		if q then -- yerçekimi ve hareket payı
			local hz = 90 + 130 * ger
			local ev = I.canlar[q]
			local t = (p - h.Position).Magnitude / hz
			p += V(0, 17 * t * t - 3 * t, 0)
			if ev and ev.v then
				p += ev.v * t
			end
		end
		Poz.oynat(I.oyuncu, "ok", 0)
		I.iste("vur", p, kilitNo(q))
		return
	end
	kombo = if n - komboT < bekle + 0.75 then (kombo + 1) % 3 else 0
	komboT = n
	local ad = if tur == "staff" then "asa" else (tur or "yumruk")
	Poz.oynat(I.oyuncu, ad, kombo)
	F.savur(h.CFrame, ad, kombo)
	if not Poz.HAR[ad] then
		Poz.oynat(I.oyuncu, "yumruk", kombo)
	end
	local b = nil
	if not q then
		b = (kazi())
	end
	I.iste("vur", p, kilitNo(q), b)
	if q and tur ~= "staff" then -- hedefe küçük atılım
		local d = (p - h.Position) * V(1, 0, 1)
		local uz = d.Magnitude - (q :: BasePart).Size.X / 2
		if uz > 4 and uz < 13 then
			h.AssemblyLinearVelocity = d.Unit * math.min(44, uz * 5) + V(0, h.AssemblyLinearVelocity.Y, 0)
		end
	end
end
local function ger()
	gerT = os.clock()
	K.geriyor = true
	Poz.oynat(I.oyuncu, "ger", 0)
	Ses.cal("bow_draw", 0.5)
	I.iste("ger")
end

-- ── blok yerleştirme ──
local hayal: Model? = nil
local hayalK: string? = nil
local hayalYer: { number }? = nil
local function hayalSil()
	if hayal then
		hayal:Destroy()
	end
	hayal, hayalK, hayalYer = nil, nil, nil
end
local function hayalKare(k: string)
	if hayalK ~= k then
		hayalSil()
		local m = I.N.kur(k, C())
		for _, t in m:GetTags() do
			m:RemoveTag(t)
		end
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
				p.Transparency = math.max(p.Transparency, 0.45)
			elseif p:IsA("Light") or p:IsA("ParticleEmitter") then
				p:Destroy()
			end
		end
		m.WorldPivot = C()
		m.Parent = F.kok
		hayal, hayalK = m, k
	end
	local h = I.hrp() :: BasePart
	local bas, yn, uz
	if fareli() then
		local r = bakis()
		bas, yn, uz = r.Origin, r.Direction, 160
	else
		bas, yn, uz = h.Position + V(0, 1.8, 0), workspace.CurrentCamera.CFrame.LookVector, 20
	end
	local c = workspace:Raycast(bas, yn * uz, suz())
	if not c and not fareli() then
		c = workspace:Raycast(h.Position + on() * 6 + V(0, 3, 0), V(0, -14, 0), suz())
	end
	hayalYer = nil
	if c and (c.Position - h.Position).Magnitude < 30 then
		local p = c.Position + c.Normal * 1.9
		local x, y, z = math.floor(p.X / 4), math.floor(p.Y / 4 + 0.0), math.floor(p.Z / 4)
		if c.Normal.Y > 0.6 then
			y = math.floor((c.Position.Y + 1.6) / 4)
		end
		local cf = C(x * 4 + 2, y * 4, z * 4 + 2) * A(0, don * math.pi / 2, 0)
		if hayal then
			hayal:PivotTo(cf)
		end
		hayalYer = { x, y, z }
	elseif hayal then
		hayal:PivotTo(C(0, -900, 0))
	end
end
function K.dondur()
	don = (don + 1) % 4
	Ses.cal("click", 0.6)
end
local function yerlestir()
	local n = os.clock()
	if n < yerT or not hayalYer then
		return
	end
	yerT = n + 0.17
	local y = hayalYer :: { number }
	don_(V(y[1] * 4 + 2, 0, y[3] * 4 + 2), 0.3)
	Poz.oynat(I.oyuncu, "yumruk", 0)
	I.iste("yerlestir", y[1], y[2], y[3], don)
end

--- eldeki eşyayı kullan (yemek, iksir, bomba, çağırma taşı)
local function kullan()
	local n = os.clock()
	if n < kulT then
		return
	end
	kulT = n + 0.55
	local _, e = I.eldeki()
	if e and e.type == "throw" then
		local h = I.hrp() :: BasePart
		local p = hedef(90)
		don_(p, 0.4)
		local d = p - h.Position
		local yn = V(d.X, 0, d.Z)
		I.iste("nisan", if yn.Magnitude > 0.5 then yn.Unit * math.clamp(yn.Magnitude / 50, 0.51, 1.3) else on())
		Poz.oynat(I.oyuncu, "at", 0)
	end
	I.iste("kullan")
end
--- eldeki eşyaya göre ana eylem: "vur" | "koy" | "kullan" | "ger"
function K.eylem(): string
	local _, e = I.eldeki()
	if not e then
		return "vur"
	end
	if e.type == "block" then
		return "koy"
	elseif e.type == "food" or e.type == "potion" or e.type == "throw" or e.type == "call" or e.k == "egg" then
		return "kullan"
	elseif e.kind == "bow" then
		return "ger"
	end
	return "vur"
end
function K.basla()
	if not can() then
		return
	end
	K.basili = true
	local a = K.eylem()
	if a == "ger" then
		if os.clock() - vurT > 0.3 then
			ger()
		end
	elseif a == "koy" then
		yerlestir()
	elseif a == "kullan" then
		kullan()
	else
		vurus()
	end
end
function K.birak()
	K.basili = false
	if K.geriyor then
		K.geriyor = false
		vurus()
	end
end
function K.gerilme(): number
	return if K.geriyor then math.clamp((os.clock() - gerT) / 0.75, 0, 1) else 0
end

-- ── kaçınma, kalkan, koşu, kilit, yetenek ──
local atil: any = nil
function K.kac()
	local n = os.clock()
	local h, hm = I.hrp(), I.hum()
	if not h or not hm or not can() or n < kacT or I.st < 16 or sersem() or I.tren then
		if I.st < 16 and can() and n > kacT then
			I.yay("nefesyok")
		end
		return
	end
	kacT = n + 0.64
	local d = if hm.MoveDirection.Magnitude > 0.1 then hm.MoveDirection else on()
	atil = { v = d.Unit * 58 + V(0, h.AssemblyLinearVelocity.Y, 0), t = n + 0.3 }
	yuzY, yuzT = O.yaw(d.X, d.Z), n + 0.42
	Poz.oynat(I.oyuncu, "yuvarlan", 0)
	F.savur(h.CFrame, "yuvarlan", 0)
	K.geriyor = false
	I.iste("kac")
end
function K.blok(v: boolean)
	if v and (not can() or I.tren) then
		return
	end
	if K.blokla ~= v then
		K.blokla = v
		I.iste("blok", v)
		local k = I.kar()
		if k then
			k:SetAttribute("Blok", v)
		end
	end
end
function K.kos(v: boolean?)
	local y = if v == nil then not K.kosu else v
	if y and I.st < 4 then
		y = false
	end
	if y ~= K.kosu then
		K.kosu = y
		I.iste("kos", y)
		I.yay("kosu", y)
	end
end
function K.kilitle()
	if I.kilit then
		I.kilit = nil
	else
		local h = I.hrp()
		if h then
			I.kilit = Canlandir.hedef(h.Position, workspace.CurrentCamera.CFrame.LookVector, 130, -0.2)
			if I.kilit then
				Ses.cal("click", 0.8, 1.3)
			else
				I.yay("soyle", "Yakında hedef yok", "#c9b8c4")
			end
		end
	end
	I.yay("kilit", I.kilit)
end
function K.yetenek(no: number)
	if not can() or sersem() or not I.c or I.tren then
		return
	end
	local sk = I.Siniflar.Harita[I.c.cls].skills[no]
	if not sk then
		return
	end
	if I.c.lv < sk.lv then
		I.yay("soyle", `{sk.name}: seviye {sk.lv} gerekli`, "#ff9a7a")
		return
	end
	local q = I.cd[no]
	if q and q[1] > os.clock() then
		return
	end
	if I.mp < sk.mp and not I.eglence then
		I.yay("soyle", "Özün yetmiyor", "#8fb4ff")
		Ses.cal("error", 0.6)
		return
	end
	local p, b = hedef(75)
	don_(p, 0.6)
	I.iste("yetenek", no, p, kilitNo(b))
end
function K.sec(no: number)
	if I.c and I.c.hot ~= no and no >= 1 and no <= 8 then
		I.c.hot = no
		I.iste("sec", no)
		I.yay("sec", no)
		K.geriyor = false
		Ses.cal("click", 0.4, 1.2)
	end
end
--- çantadaki en iyi can iksiri
function K.iksir()
	if not can() or not I.c then
		return
	end
	for i, s in I.c.inv do
		if s and s.k == "p_heal" then
			I.iste("kullan", i)
			return
		end
	end
	I.yay("soyle", "Can iksirin yok. Kazanda yapabilirsin", "#ff9a7a")
end

-- ── girdiler ──
local function yazi(): boolean
	return UIS:GetFocusedTextBox() ~= nil
end
local SAYI = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4, [Enum.KeyCode.Five] = 5, [Enum.KeyCode.Six] = 6, [Enum.KeyCode.Seven] = 7, [Enum.KeyCode.Eight] = 8 }
local YET = { [Enum.KeyCode.Z] = 1, [Enum.KeyCode.X] = 2, [Enum.KeyCode.C] = 3, [Enum.KeyCode.V] = 4, [Enum.KeyCode.DPadLeft] = 1, [Enum.KeyCode.DPadUp] = 2, [Enum.KeyCode.DPadRight] = 3, [Enum.KeyCode.DPadDown] = 4 }
local PANEL = { [Enum.KeyCode.B] = "canta", [Enum.KeyCode.U] = "uretim", [Enum.KeyCode.J] = "gorev", [Enum.KeyCode.K] = "karakter", [Enum.KeyCode.M] = "harita", [Enum.KeyCode.P] = "menu", [Enum.KeyCode.ButtonSelect] = "canta" }
UIS.InputBegan:Connect(function(g, islendi)
	local k = g.KeyCode
	if yazi() then
		return
	end
	if PANEL[k] and I.oyunda then
		I.yay("panelac", PANEL[k])
		return
	end
	if islendi or not I.oyunda then
		return
	end
	local t = g.UserInputType
	if I.panel then
		return
	end
	if t == Enum.UserInputType.MouseButton1 or k == Enum.KeyCode.ButtonR2 then
		K.basla()
	elseif t == Enum.UserInputType.MouseButton2 and false then
		K.blok(true)
	elseif k == Enum.KeyCode.F or k == Enum.KeyCode.ButtonL2 then
		K.blok(true)
	elseif k == Enum.KeyCode.Q or k == Enum.KeyCode.ButtonB then
		K.kac()
	elseif k == Enum.KeyCode.LeftShift or k == Enum.KeyCode.ButtonL3 then
		K.kos(if k == Enum.KeyCode.LeftShift then true else nil)
	elseif k == Enum.KeyCode.T or t == Enum.UserInputType.MouseButton3 or k == Enum.KeyCode.ButtonR3 then
		K.kilitle()
	elseif k == Enum.KeyCode.R then
		K.dondur()
	elseif k == Enum.KeyCode.H or k == Enum.KeyCode.ButtonY then
		K.iksir()
	elseif k == Enum.KeyCode.ButtonL1 then
		K.sec((I.c.hot - 2) % 8 + 1)
	elseif k == Enum.KeyCode.ButtonR1 then
		K.sec(I.c.hot % 8 + 1)
	elseif SAYI[k] then
		K.sec(SAYI[k])
	elseif YET[k] then
		K.yetenek(YET[k])
	end
end)
UIS.InputEnded:Connect(function(g)
	local k, t = g.KeyCode, g.UserInputType
	if t == Enum.UserInputType.MouseButton1 or k == Enum.KeyCode.ButtonR2 then
		K.birak()
	elseif k == Enum.KeyCode.F or k == Enum.KeyCode.ButtonL2 then
		K.blok(false)
	elseif k == Enum.KeyCode.LeftShift then
		K.kos(false)
	end
end)
UIS.InputChanged:Connect(function(g, islendi)
	-- Ctrl + tekerlek: kısayol değiştir (tekerlek tek başına kamerayı yakınlaştırır)
	if g.UserInputType == Enum.UserInputType.MouseWheel and not islendi and UIS:IsKeyDown(Enum.KeyCode.LeftControl) and I.c then
		K.sec((I.c.hot - 1 - math.sign(g.Position.Z)) % 8 + 1)
	end
end)

-- ── sunucudan gelen itişler ──
local cek: any = nil
I.uzerine("itme", function(v)
	local h = I.hrp()
	if h then
		h.AssemblyLinearVelocity += v
	end
end)
I.uzerine("cek", function(v)
	cek = { v = v, t = os.clock() + 0.24 }
end)
I.uzerine("atil", function(v, s)
	local h = I.hrp()
	if h then
		h.AssemblyLinearVelocity = v
		atil = { v = v, t = os.clock() + s }
	end
end)
local ucus: any = nil
I.uzerine("ucur", function(hd)
	local h = I.hrp()
	if h and typeof(hd) == "Vector3" then
		local p0 = h.Position
		local uz = (hd - p0).Magnitude
		ucus = { a = p0, b = V((p0.X + hd.X) / 2, math.max(p0.Y, hd.Y) + uz * 0.22 + 20, (p0.Z + hd.Z) / 2), c = hd, t = 0, s = math.clamp(uz / 95, 1.2, 3.4) }
		Ses.cal("dash", 1, 0.6)
	end
end)
I.uzerine("dogdu", function()
	I.oldu, I.kilit = false, nil
	K.kosu, K.blokla, K.geriyor, atil, cek, ucus = false, false, false, nil, nil, nil
end)
I.uzerine("isinlandi", function()
	I.kilit = nil
end)
I.uzerine("yoruldu", function()
	K.kos(false)
end)
I.uzerine("oldun", function()
	I.oldu, I.kilit = true, nil
	K.blokla, K.geriyor, K.basili = false, false, false
end)

-- ── fizik öncesi ──
local ucusY = 0
K.yuksel, K.alcal = false, false
Run.PreSimulation:Connect(function(dt)
	local h, hm = I.hrp(), I.hum()
	if not h or not hm or not I.oyunda then
		return
	end
	local n = os.clock()
	if I.tren then
		local c = Tren.koltuk(I.tren) * C(0, 6.2, 0)
		h.CFrame = c
		h.AssemblyLinearVelocity = Vector3.zero
		h.AssemblyAngularVelocity = Vector3.zero
		if not hm.Sit then
			hm.Sit = true
		end
		return
	end
	if ucus then
		ucus.t += dt
		local u = math.min(1, ucus.t / ucus.s)
		local q = u * u * (3 - 2 * u)
		local p = (ucus.a :: Vector3):Lerp(ucus.b, q):Lerp((ucus.b :: Vector3):Lerp(ucus.c, q), q)
		local d = p - h.Position
		h.CFrame = C(p) * A(0, if d.Magnitude > 0.05 then O.yaw(d.X, d.Z) else 0, 0)
		h.AssemblyLinearVelocity = Vector3.zero
		if math.random() < 0.6 then
			F.sac(p, 3, Color3.fromRGB(170, 255, 240), { boy = 1, hiz = 8, omur = 0.7, g = 0 })
		end
		if u >= 1 then
			ucus = nil
			h.AssemblyLinearVelocity = V(0, -10, 0)
		end
		return
	end
	-- uçuş (eğlence)
	if I.ucus then
		local d = hm.MoveDirection
		local hd = (if K.yuksel or UIS:IsKeyDown(Enum.KeyCode.Space) then 1 else 0) - (if K.alcal or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then 1 else 0)
		ucusY += (hd * 46 - ucusY) * math.min(1, dt * 8)
		h.AssemblyLinearVelocity = d * (if K.kosu then 120 else 62) + V(0, ucusY + workspace.Gravity * dt * 0.5, 0)
	end
	-- hız
	local def = I.d
	local hiz = 17 * (def and def.spd or 1)
	if K.kosu then
		hiz *= 1.55
		if I.st < 1 then
			K.kos(false)
		end
	end
	if I.bf.yavas then
		hiz *= 0.55
	end
	if K.blokla then
		hiz *= 0.45
	elseif K.geriyor then
		hiz *= 0.6
	elseif n - vurT < 0.3 then
		hiz *= 0.7
	end
	if sersem() or I.uyu then
		hiz = 0
	end
	hm.WalkSpeed = hiz
	if atil then
		if n > atil.t then
			atil = nil
		else
			local v = atil.v
			h.AssemblyLinearVelocity = V(v.X, h.AssemblyLinearVelocity.Y, v.Z)
		end
	end
	if cek then
		if n > cek.t then
			cek = nil
		else
			local v = cek.v * dt
			local c = workspace:Raycast(h.Position, v.Unit * 2.4, suz())
			if not c then
				h.CFrame += v
			end
		end
	end
	-- hedefe dönük dur
	local kl = I.kilit :: BasePart?
	if kl and (not kl.Parent or (kl.Position - h.Position).Magnitude > 190 or (I.canlar[kl] and I.canlar[kl].k == "ol")) then
		I.kilit = nil
		I.yay("kilit", nil)
		-- sıradaki düşmana geç
		local y = Canlandir.hedef(h.Position, workspace.CurrentCamera.CFrame.LookVector, 60, -1)
		if y and I.Canavarlar[y:GetAttribute("Tur")] and I.Canavarlar[y:GetAttribute("Tur")].ai ~= "passive" or y and y:GetAttribute("Dev") then
			I.kilit = y
			I.yay("kilit", y)
		end
		kl = nil
	end
	local yz: number? = nil
	if n < yuzT then
		yz = yuzY
	elseif kl and (K.blokla or K.geriyor) then
		local d = kl.Position - h.Position
		yz = O.yaw(d.X, d.Z)
	elseif K.geriyor then
		local d = hedef(190, 0.1) - h.Position
		yz = O.yaw(d.X, d.Z)
	end
	hm.AutoRotate = yz == nil
	if yz and hm.Health > 0 then
		local _, y0 = h.CFrame:ToOrientation()
		local y1 = y0 + O.acifark(yz, y0) * math.min(1, dt * 18)
		h.CFrame = C(h.Position) * A(0, y1, 0)
	end
	-- basılı tutunca sürdür
	if K.basili and can() and not I.panel then
		local a = K.eylem()
		if a == "vur" then
			vurus()
		elseif a == "koy" then
			yerlestir()
		elseif a == "ger" and not K.geriyor and n - vurT > (select(2, I.eldeki()).spd or 0.6) then
			ger()
		end
	end
	if K.geriyor and K.eylem() ~= "ger" then
		K.geriyor = false
	end
end)

-- ── kazı işareti ve blok hayali ──
local isaret = F.pr("y", V(3.4, 3.4, 3.4), C(0, -900, 0), Color3.fromRGB(255, 206, 110), Enum.Material.ForceField, 0.2)
Run.Heartbeat:Connect(function()
	local _, e = I.eldeki()
	if can() and e and e.type == "block" and not I.panel and not I.tren then
		hayalKare((I.eldeki()).k)
	elseif hayalK then
		hayalSil()
	end
	if can() and e and e.type == "tool" and (e.kind == "pickaxe" or e.kind == "shovel") and not I.panel then
		local b, p = kazi()
		isaret.CFrame = if typeof(b) == "Vector3" and p then C(p) else C(0, -900, 0)
	else
		isaret.CFrame = C(0, -900, 0)
	end
end)

-- ── kamera: sarsıntı, koşu açısı, kilit takibi ──
local once: CFrame? = nil
Run:BindToRenderStep("KameraOnce", Enum.RenderPriority.Camera.Value - 1, function()
	local k = workspace.CurrentCamera
	if once and k and k.CameraType == Enum.CameraType.Custom then
		k.CFrame = once
	end
	once = nil
end)
local fov = 70
Run:BindToRenderStep("KameraSonra", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
	local k = workspace.CurrentCamera
	if not k or k.CameraType ~= Enum.CameraType.Custom or not I.oyunda then
		return
	end
	local h = I.hrp()
	local hm = I.hum()
	local kosuyor = K.kosu and hm and hm.MoveDirection.Magnitude > 0.1
	fov += ((I.ayar("fov", 70) :: number) + (if kosuyor then 7 else 0) - K.gerilme() * 8 - fov) * math.min(1, dt * 6)
	k.FieldOfView = fov
	local kl = I.kilit :: BasePart?
	if kl and h and I.ayar("kilitkamera", true) then
		local f = k.Focus.Position
		local uz = (k.CFrame.Position - f).Magnitude
		if uz > 1.5 then
			local boy = I.canlar[kl] and I.canlar[kl].boy or 4
			local d = kl.Position + V(0, math.min(boy * 0.1, 8), 0) - f
			local bk = k.CFrame.LookVector
			local hy = O.yaw(d.X, d.Z)
			local y = O.yaw(bk.X, bk.Z)
			local ey = math.asin(math.clamp(bk.Y, -0.99, 0.99))
			local he = math.clamp(math.atan2(d.Y, V(d.X, 0, d.Z).Magnitude) * 0.55 - 0.24, -0.75, 0.45)
			local q = math.min(1, dt * 3.2)
			y += O.acifark(hy, y) * q
			ey += (he - ey) * q * 0.7
			local yn = V(-math.sin(y) * math.cos(ey), math.sin(ey), -math.cos(y) * math.cos(ey))
			k.CFrame = CFrame.lookAt(f - yn * uz, f)
		end
	end
	once = k.CFrame
	local s = F.sallanti * (I.ayar("sarsinti", 1) :: number)
	if s > 0.01 then
		local t = os.clock() * 31
		local g = s * s
		k.CFrame *= C(math.noise(t, 1) * g * 1.4, math.noise(t, 7) * g * 1.4, 0) * A(math.noise(t, 13) * g * 0.05, math.noise(t, 19) * g * 0.05, math.noise(t, 23) * g * 0.06)
	end
end)
fareP, D = fareP, D
return K
