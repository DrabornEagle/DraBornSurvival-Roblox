--!strict
-- İstemci başlangıcı: ağ iletileri, menü, görev nesneleri, yarış kapıları, müzik
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local SG = game:GetService("StarterGui")
local PPS = game:GetService("ProximityPromptService")
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local Ses = require(script.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local F = require(script.Parent:WaitForChild("Efekt") :: ModuleScript) :: any
require(script.Parent:WaitForChild("Canlandir") :: ModuleScript)
local G = require(script.Parent:WaitForChild("Gokyuzu") :: ModuleScript) :: any
local Tren = require(script.Parent:WaitForChild("TrenRoket") :: ModuleScript) :: any
require(script.Parent:WaitForChild("Poz") :: ModuleScript)
require(script.Parent:WaitForChild("Kontrol") :: ModuleScript)
local Ara = script.Parent:WaitForChild("Arayuz")
local K = require(Ara:WaitForChild("Kit") :: ModuleScript) :: any
local Hud = require(Ara:WaitForChild("Hud") :: ModuleScript) :: any
local Harita = require(Ara:WaitForChild("Harita") :: ModuleScript) :: any
require(Ara:WaitForChild("Paneller") :: ModuleScript)
local Menu = require(Ara:WaitForChild("Menu") :: ModuleScript) :: any
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local O, D, Bul = I.O, I.D, I.Bul

Harita.kucukKur(Hud.kok)
for _, k in { Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health, Enum.CoreGuiType.EmotesMenu } do
	task.spawn(function()
		for _ = 1, 20 do
			if pcall(SG.SetCoreGuiEnabled, SG, k, false) then
				break
			end
			task.wait(0.5)
		end
	end)
end
task.spawn(function() -- yeniden doğmayı oyun yönetir
	for _ = 1, 20 do
		if pcall(SG.SetCore, SG, "ResetButtonCallback", false) then
			break
		end
		task.wait(0.5)
	end
end)

-- ── sunucudan gelenler ──
local T: { [string]: (...any) -> () } = {}
function T.fx(tip, p, ...)
	F.fx(tip, p, ...)
end
function T.kar(c)
	-- sıra dışı gelen ayarlar kendi ayarımızı ezmesin
	if I.c and I.c.ayar then
		for k, v in I.c.ayar do
			c.ayar[k] = v
		end
	end
	I.c = c
	I.d = I.K.turet(c)
	I.yay("kar", c)
end
function T.durum(st, mp, food, warm, bf)
	I.st, I.mp, I.food, I.warm, I.bf = st, mp, food, warm, bf or {}
	I.yay("durum")
end
function T.hesap(h)
	I.hesap = h
	I.eglence = h.eglence
	I.yay("hesap", h)
end
local yeniKah = false
function T.basladi(b)
	I.eglence = b.eglence
	yeniKah = b.yeni
end
function T.dogdu(p)
	I.oldu = false
	I.yay("dogdu", p)
	if not I.oyunda then
		I.oyunda = true
		Menu.kapat()
		Hud.ac(true)
		if yeniKah then
			task.delay(2.4, function()
				I.yay("bayrak", "Ejder Ocağı", "Göğsündeki kor uyandı", "#ffc95e", 4)
				task.wait(5)
				I.yay("ipucu", if I.dokunmatik() then "Başında ! olan köylüye yaklaş ve konuş. Haritadaki sarı nokta seni ona götürür." else "Başında ! olan köylüye yaklaş, E ile konuş. Haritadaki sarı nokta seni ona götürür.", "#ffe0b0")
			end)
		end
	end
	local k = workspace.CurrentCamera
	local h = I.hum()
	if h and not Menu.acik then
		k.CameraSubject = h
	end
end
function T.oldun(kayip)
	I.oldu = true
	I.yay("oldun", kayip)
end
function T.sesli(ad)
	Ses.cal(if ad == "zafer" then "level" else "warn", 1, 1)
end
function T.panel(ad, ek)
	I.yay("panelsunucu", ad, ek)
end
function T.bindin(v)
	I.tren = v
	I.yay("bindin", v)
end
function T.indin()
	I.tren = nil
	local h = I.hum()
	if h then
		h.Sit = false
		h:ChangeState(Enum.HumanoidStateType.Jumping)
	end
	I.yay("indin")
end
function T.ucus(v)
	I.ucus = v == true
	I.yay("ucus", v)
end
local yarK: any = nil
function T.yaris(koy, n, i, kalan)
	I.yaris = if koy then { koy = koy, n = n, i = i, t = os.clock() + kalan } else nil
	yarK = I.yaris
	I.yay("yaris", koy, n, i, kalan)
end
function T.bak(p)
	local h = I.hrp()
	if h and typeof(p) == "Vector3" then
		local d = p - h.Position
		if V(d.X, 0, d.Z).Magnitude > 0.5 then
			h.CFrame = C(h.Position) * A(0, O.yaw(d.X, d.Z), 0)
		end
	end
end
function T.uyku()
	I.uyu = true
	I.yay("uyku")
	task.delay(3.4, function()
		I.uyu = false
	end)
end
function T.zafer(ad, unvan, renk)
	G.zorMuzik = "win"
	task.delay(14, function()
		G.zorMuzik = nil
	end)
	I.yay("zafer", ad, unvan, renk)
end
local function gelen(tip: any, ...: any)
	local f = T[tip]
	if f then
		f(...)
	else
		I.yay(tip, ...)
	end
end
local Ag = RS:WaitForChild("Ag");
(Ag:WaitForChild("Olay") :: RemoteEvent).OnClientEvent:Connect(gelen);
(Ag:WaitForChild("Hizli") :: UnreliableRemoteEvent).OnClientEvent:Connect(gelen)

-- ── dev müziği ──
I.uzerine("devyakin", function(p: any)
	G.devMuzik = if p then p:GetAttribute("Muzik") or "boss_dev" else nil
end)

-- ── görev nesneleri: yalnız görevi süren oyuncu görür ──
local KOK = Instance.new("Folder")
KOK.Name = "Gorevlik"
KOK.Parent = workspace
type Nes = { m: Model, p: Vector3, id: string, i: number, t: string, f: number, o: CFrame }
local nesler: { [string]: Nes } = {}
local function nesneKur(t: string, p: Vector3): Model
	local m = Instance.new("Model")
	local P = I.P
	local o = C(p)
	local par: BasePart
	if t == "sandik" then
		par = P.kutu(m, V(3.4, 2.4, 2.6), o * C(0, 1.2, 0), Color3.fromRGB(164, 108, 58), Enum.Material.WoodPlanks)
		P.kutu(m, V(3.6, 0.4, 2.8), o * C(0, 2.4, 0), Color3.fromRGB(96, 104, 120), Enum.Material.Metal)
	elseif t == "su" then
		par = P.silindir(m, 0.4, 5, o * C(0, 0.3, 0), Color3.fromRGB(80, 200, 255), Enum.Material.Neon)
		P.silindir(m, 0.3, 7.4, o * C(0, 0.15, 0), Color3.fromRGB(70, 140, 190), Enum.Material.Glass)
	elseif t == "tohum" then
		par = P.yumru(m, V(1.5, 2.1, 1.5), o * C(0, 1.4, 0), Color3.fromRGB(150, 255, 130), Enum.Material.Neon)
		P.kutu(m, V(0.3, 1.3, 0.3), o * C(0, 2.7, 0) * A(0, 0, 0.4), Color3.fromRGB(80, 160, 70), Enum.Material.Grass)
	elseif t == "mantar" then
		par = P.silindir(m, 1.5, 1.2, o * C(0, 0.75, 0), Color3.fromRGB(246, 236, 220), Enum.Material.SmoothPlastic)
		P.yumru(m, V(3, 1.9, 3), o * C(0, 1.8, 0), Color3.fromRGB(196, 96, 230), Enum.Material.SmoothPlastic)
		for _, q in { -1, 1 } do
			P.yumru(m, V(0.26, 0.34, 0.2), o * C(q * 0.28, 0.95, -0.6), Color3.fromRGB(24, 18, 30), Enum.Material.SmoothPlastic)
		end
	else -- çuval
		par = P.yumru(m, V(2.8, 3, 2.4), o * C(0, 1.4, 0), Color3.fromRGB(222, 202, 160), Enum.Material.Fabric)
		P.silindir(m, 0.7, 1.1, o * C(0, 3, 0), Color3.fromRGB(170, 120, 70), Enum.Material.Fabric)
	end
	P.isik(par, Color3.fromRGB(255, 226, 140), 14, 1.4)
	local huz = P.silindir(m, 46, 0.7, o * C(0, 23, 0), Color3.fromRGB(255, 226, 140), Enum.Material.Neon)
	huz.Transparency = 0.72
	for _, q in m:GetDescendants() do
		if q:IsA("BasePart") then
			q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow = false, false, false, false
		end
	end
	m.PrimaryPart = par
	m.Parent = KOK
	return m
end
local function nesneTazele()
	local ist: { [string]: boolean } = {}
	local c = I.c
	for id, s in c.quests do
		local g = I.K.gorevHarita[id]
		if g and s.s == 0 then
			for _, h in g.goal do
				if h.t == "bul" then
					for i, p in Bul.bul(g, h.n) do
						if not (s.b and s.b[i]) then
							local k = id .. i
							ist[k] = true
							if not nesler[k] then
								local m = nesneKur(h.k, p)
								nesler[k] = { m = m, p = p, id = id, i = i, t = h.k, f = i * 1.7, o = C(-p) * m:GetPivot() }
							end
						end
					end
				end
			end
		end
	end
	for k, n in nesler do
		if not ist[k] then
			n.m:Destroy()
			nesler[k] = nil
		end
	end
end
I.uzerine("kar", nesneTazele)

-- ── yarış kapıları ──
local kapi: { m: Model, i: number, koy: string }? = nil
local function kapiCiz()
	local y = yarK
	if not y then
		if kapi then
			kapi.m:Destroy()
			kapi = nil
		end
		return
	end
	if kapi and kapi.i == y.i and kapi.koy == y.koy then
		return
	end
	if kapi then
		kapi.m:Destroy()
	end
	local l = Bul.kapilar(y.koy, y.n)
	local m = Instance.new("Model")
	for s = 0, 1 do -- şimdiki ve sıradaki
		local p = l[y.i + s]
		if p then
			local on = l[y.i + s - 1] or V(D.yer[y.koy].x, p.Y, D.yer[y.koy].z)
			local d = p - on
			local o = C(p) * A(0, O.yaw(d.X, d.Z), 0)
			local r = if s == 0 then Color3.fromRGB(255, 206, 90) else Color3.fromRGB(110, 200, 220)
			for i = 0, 13 do
				local a = i / 14 * 2 * math.pi
				local q = I.P.kutu(m, V(3.5, 0.9, 0.9), o * C(math.cos(a) * 7.4, 8 + math.sin(a) * 7.4, 0) * A(0, 0, a + math.pi / 2), r, Enum.Material.Neon)
				q.CanCollide, q.CanQuery, q.CastShadow = false, false, false
				q.Transparency = if s == 0 then 0 else 0.55
			end
			if s == 0 then
				local q = I.P.silindir(m, 70, 1, C(p) * C(0, 40, 0), r, Enum.Material.Neon)
				q.CanCollide, q.CanQuery, q.CastShadow, q.Transparency = false, false, false, 0.65
			end
		end
	end
	m.Parent = KOK
	kapi = { m = m, i = y.i, koy = y.koy }
end

-- ── trene binme düğmesi ──
local binF = K.dugme("Trene bin", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -150), Size = UDim2.new(0, 170, 0, 50), Visible = false, Parent = Hud.kok }, function()
	if I.tren then
		I.iste("in_")
	else
		I.iste("bin")
	end
end)
local binYazi = "Trene bin"

local sayac = 0
Run.Heartbeat:Connect(function(dt)
	if not I.oyunda then
		return
	end
	sayac += dt
	local p = I.yer()
	local t = os.clock()
	for _, n in nesler do
		local d = (n.p - p).Magnitude
		if d < 320 then
			local z = if n.t == "mantar" then math.abs(math.sin(t * (if d < 40 then 7 else 2.4) + n.f)) * (if d < 40 then 2.2 else 0.7) elseif n.t == "tohum" then 0.6 + math.sin(t * 2 + n.f) * 0.5 else 0
			n.m:PivotTo(C(n.p + V(0, z, 0)) * A(0, t * (if n.t == "tohum" then 1.6 else 0) + n.f, 0) * n.o)
		end
	end
	if sayac < 0.2 then
		return
	end
	sayac = 0
	for _, n in nesler do
		if O.duzUzak(n.p, p) < 9 and math.abs(n.p.Y - p.Y) < 16 then
			I.iste("bulundu", n.id, n.i)
		end
	end
	kapiCiz()
	-- tren
	local v, yz = false, "Trene bin"
	if I.tren then
		v, yz = true, "Trenden in"
	else
		local _, _, dur = D.hat.tren(I.zaman())
		if dur then
			for i = 2, 4 do
				if (Tren.koltuk(i).Position - p).Magnitude < 32 then
					v = true
				end
			end
		end
	end
	if yz ~= binYazi then
		binYazi = yz
		K.dugmeYazi(binF, yz)
	end
	binF.Visible = v and not I.panel and not I.oldu
end)

-- panel ya da menü açıkken etkileşim balonları kapalı
local function istemler()
	PPS.Enabled = I.panel == nil and not Menu.acik and not I.oldu
end
Run.Heartbeat:Connect(istemler)

-- ── başla ──
Menu.ac()
I.iste("hazir")
I.oyuncu:WaitForChild("PlayerGui"):SetAttribute("Istemci", true)
