--!strict
-- Oyuncular: giriş, kahraman seçimi, doğma, zırh ve silah görünümü, açlık/ısı/öz, çanta işlemleri, üretim, dükkân
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Ortak = RS:WaitForChild("Ortak")
local E = require(Ortak:WaitForChild("EsyaModel") :: ModuleScript) :: any
local Tarifler = require(Ortak:WaitForChild("Veri"):WaitForChild("Tarifler") :: ModuleScript) :: any
local Siniflar = require(Ortak:WaitForChild("Veri"):WaitForChild("Siniflar") :: ModuleScript) :: any
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local Kayit = require(script.Parent:WaitForChild("Kayit") :: ModuleScript) :: any
local Yapilar = require(script.Parent:WaitForChild("Yapilar") :: ModuleScript) :: any
local K, D, H, Esyalar = S.K, S.D, S.H, S.Esyalar
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local U = {}
S.Oyuncular = U
U.istek = {} :: { [string]: (any, ...any) -> () }
local I = U.istek
type Oy = any

-- ── görünüm ──
local function temizle(kar: Model, ad: string)
	local f = kar:FindFirstChild(ad)
	if f then
		f:Destroy()
	end
end
function U.eldeki(oy: Oy)
	local kar = oy.kar
	if not kar or not kar.Parent then
		return
	end
	temizle(kar, "EldekiEsya")
	temizle(kar, "Kalkan")
	local s = oy.c.inv[oy.c.hot]
	kar:SetAttribute("Eldeki", if s then s.k else "")
	local sag = kar:FindFirstChild("RightHand") or kar:FindFirstChild("Right Arm")
	if s and sag then
		local m = E.eldeki(s.k)
		m.Name = "EldekiEsya"
		local ek = sag:FindFirstChild("RightGripAttachment")
		m:PivotTo(sag.CFrame * (if ek then ek.CFrame else C(0, -1, 0) * A(-math.pi / 2, 0, 0)))
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") then
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1 = sag, p
				w.Parent = p
				p.Anchored = false
			end
		end

		m.Parent = kar
	end
	local e = s and Esyalar[s.k]
	local ikiEl = e and e.type == "weapon" and (e.kind == "bow" or e.kind == "hammer" or e.kind == "spear")
	local off = oy.c.eq.off
	local sol = kar:FindFirstChild("LeftLowerArm") or kar:FindFirstChild("Left Arm")
	if off and sol then
		local m = E.eldeki(off.k)
		m.Name = "Kalkan"
		if ikiEl then -- iki elli silahta sırtta taşınır
			local g = kar:FindFirstChild("UpperTorso") or kar:FindFirstChild("Torso")
			sol = g or sol
			m:PivotTo((sol :: BasePart).CFrame * C(0, 0, (sol :: BasePart).Size.Z / 2 + 0.35) * A(0, math.pi, 0))
		else
			m:PivotTo((sol :: BasePart).CFrame * C(-(sol :: BasePart).Size.X / 2 - 0.25, -0.2, 0) * A(0, math.pi / 2, 0))
		end
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") then
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1 = sol :: BasePart, p
				w.Parent = p
				p.Anchored = false
			end
		end
		m.Parent = kar
	end
end

function U.zirh(oy: Oy)
	local kar = oy.kar
	if not kar or not kar.Parent then
		return
	end
	temizle(kar, "Zirh")
	if oy.c.ayar.zirhGizle then
		return
	end
	local m = Instance.new("Model")
	m.Name = "Zirh"
	for _, y in { "helm", "chest", "legs", "boots" } do
		local s = oy.c.eq[y]
		if s then
			for _, q in E.zirh(s.k) do
				local uz = kar:FindFirstChild(q[1]) or kar:FindFirstChild(q[2])
				if uz and uz:IsA("BasePart") and not (kar:FindFirstChild(q[1]) == nil and q[1]:find("Lower")) then
					local b = uz.Size
					local p = Instance.new("Part")
					p.Size = b * q[3]
					p.Color, p.Material = q[5], q[6]
					p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
					p.CFrame = uz.CFrame * C(b * q[4]) * A(q[7], 0, q[8])
					p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
					local w = Instance.new("WeldConstraint")
					w.Part0, w.Part1 = uz, p
					w.Parent = p
					p.Parent = m
				end
			end
		end
	end
	m.Parent = kar
end

function U.tazele(oy: Oy)
	oy.d = K.turet(oy.c)
	if oy.hum then
		oy.hum.MaxHealth = oy.d.hp
		oy.hum.Health = math.min(oy.hum.Health, oy.d.hp)
	end
	oy.c.mp = math.min(oy.c.mp, oy.d.mp)
	oy.kirli = true
end

local function pencereler(oy: Oy)
	if oy.p:FindFirstChild("leaderstats") then
		oy.p.leaderstats.Seviye.Value = oy.c.lv
		local n = 0
		for _ in oy.c.bosses do
			n += 1
		end
		oy.p.leaderstats.Dev.Value = n
	end
end

--- kaydı istemciye gönderir (çanta, görev, seviye)
function U.esitle(oy: Oy)
	local c = oy.c
	S.yolla(oy, "kar", {
		cls = c.cls, lv = c.lv, xp = c.xp, sp = c.sp, stats = c.stats, coin = c.coin, inv = c.inv, eq = c.eq, hot = c.hot, quests = c.quests, seen = c.seen, bosses = c.bosses,
		moons = c.moons, kills = c.kills, drake = c.drake, nights = c.nights, track = c.track, done = c.done, ayar = c.ayar, sandik = oy.sandik and c.chests[oy.sandik] or nil, sandikK = oy.sandik,
	})
	pencereler(oy)
end

-- ── doğma ──
local function dogumYeri(oy: Oy): Vector3
	local s = oy.c.spawn
	if type(s) == "table" and #s == 3 then
		return V(s[1], s[2] + 4, s[3])
	end
	local a = S.rnd:NextNumber(0, 6.28)
	local h = D.yer.home
	return V(h.x + math.cos(a) * 24, h.y + 4, h.z + math.sin(a) * 24)
end

function U.dogur(oy: Oy, yer: Vector3?)
	if oy.doguyor or not oy.p.Parent then
		return
	end
	oy.doguyor = true
	local hedef = yer or dogumYeri(oy)
	-- arazi hazır değilse bekle
	local t = os.clock()
	while not S.Arazi.hazirMi(hedef.X, hedef.Z) and os.clock() - t < 40 do
		task.wait(0.1)
	end
	pcall(function()
		oy.p:RequestStreamAroundAsync(hedef, 4)
	end)
	local ok, h = pcall(function()
		oy.p:LoadCharacterAsync()
	end)
	if not ok then
		warn("[doğma] " .. tostring(h))
		oy.doguyor = false
		return
	end
	local kar = oy.p.Character or oy.p.CharacterAdded:Wait()
	local hum = kar:WaitForChild("Humanoid", 10) :: Humanoid
	local hrp = kar:WaitForChild("HumanoidRootPart", 10) :: BasePart
	if not hum or not hrp then
		oy.doguyor = false
		return
	end
	local can = kar:FindFirstChild("Health") -- kendiliğinden iyileşme betiği: açlık sistemi bunu üstlenir
	if can and can:IsA("BaseScript") then
		can:Destroy()
	end
	oy.kar, oy.hum, oy.hrp = kar, hum, hrp
	oy.p.ReplicationFocus = nil -- artık karakteri izlesin
	oy.d = K.turet(oy.c)
	hum.MaxHealth = oy.d.hp
	hum.Health = if oy.c.hp > 5 and not oy.oldu then math.min(oy.c.hp, oy.d.hp) else oy.d.hp
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.BreakJointsOnDeath = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
	oy.oldu = false
	oy.st = 100
	oy.bf = {}
	oy.guvenliT = os.clock() + 4
	kar:PivotTo(C(hedef))
	kar:SetAttribute("Sinif", oy.c.cls)
	kar:SetAttribute("Sv", oy.c.lv)
	hum.Died:Connect(function()
		if not oy.oldu then
			S.oyOldu(oy, nil)
		end
	end)
	U.eldeki(oy)
	U.zirh(oy)
	U.esitle(oy)
	S.yolla(oy, "dogdu", hedef)
	oy.doguyor = false
	S.oldu("dogdu", oy)
end

S.oyOldu = function(oy: Oy, _: any)
	if oy.oldu then
		return
	end
	oy.oldu = true
	oy.bf = {}
	local kayip = math.min(oy.c.coin, math.floor(oy.c.coin * 0.08))
	if S.eglence then
		kayip = 0
	end
	oy.c.coin -= kayip
	oy.c.food = math.max(oy.c.food, 45)
	oy.c.warm = 60
	oy.c.mp = oy.d.mp * 0.6
	if oy.hrp then
		S.fx(oy.hrp.Position, "oldu")
	end
	if oy.hum and oy.hum.Health > 0 then
		oy.hum.Health = 0
	end
	S.yolla(oy, "oldun", kayip)
	S.sonra(5, function()
		task.spawn(U.dogur, oy)
	end)
end

-- ── giriş ──
local odakP: Part? = nil
local function odak(v: Vector3): Part
	if not odakP then
		local q = Instance.new("Part")
		q.Name = "Odak"
		q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Transparency = true, false, false, false, 1
		q.Size, q.Position = V(1, 1, 1), v
		q.Parent = workspace
		odakP = q
	end
	return odakP :: Part
end
local function yeniOy(p: Player): Oy
	return { p = p, hesap = nil, c = nil, d = nil, bf = {}, iT = 0, guvenliT = 0, st = 100, blok = false, blokT = 0, cd = {}, vurT = 0, hasarT = 0, kos = false, kova = 40, kovaT = os.clock(), kombo = 0, komboT = 0 }
end

local function ozet(c: any): any
	if type(c) ~= "table" then
		return false
	end
	local n = 0
	for _ in c.bosses do
		n += 1
	end
	return { cls = c.cls, lv = c.lv, done = c.done, dev = n, gece = c.nights }
end
function U.hesapYolla(oy: Oy)
	S.yolla(oy, "hesap", { yuva = { ozet(oy.hesap.yuva[1]), ozet(oy.hesap.yuva[2]), ozet(oy.hesap.yuva[3]) }, son = oy.hesap.son, eglence = S.eglence, kayit = oy.kayitVar })
end

function U.geldi(p: Player)
	local oy = yeniOy(p)
	oy.hesap, oy.kayitVar = { yuva = { false, false, false }, ayar = {} }, false
	oy.yukleniyor = true
	U.bekleyen[p] = oy
	-- menüde karakter yok: dünya ana köyün çevresinden yüklensin
	local h0 = D.yer.home
	p.ReplicationFocus = odak(V(h0.x, h0.y + 6, h0.z))
	local h, var = Kayit.yukle(p.UserId)
	oy.hesap, oy.kayitVar = h, var
	oy.yukleniyor = false
	local l = Instance.new("Folder")
	l.Name = "leaderstats"
	for _, k in { "Seviye", "Dev" } do
		local v = Instance.new("IntValue")
		v.Name = k
		v.Parent = l
	end
	l.Parent = p
	if oy.istedi then
		U.hesapYolla(oy)
	end
end
U.bekleyen = {} :: { [Player]: Oy }

--- istemci hazır: menüyü göster
function U.hazir(p: Player)
	local oy = U.bekleyen[p]
	if not oy then
		return
	end
	oy.istedi = true
	if not oy.yukleniyor then
		U.hesapYolla(oy)
	end
end

function U.basla(p: Player, yuva: any, sinif: any)
	local oy = U.bekleyen[p]
	if not oy or oy.yukleniyor or oy.basladi then
		return
	end
	if type(yuva) ~= "number" or yuva % 1 ~= 0 or yuva < 1 or yuva > 3 then
		return
	end
	oy.basladi = true
	local c
	if S.eglence then
		c = K.yeni(if Siniflar.Harita[sinif] then sinif else "sovalye", true)
	else
		c = oy.hesap.yuva[yuva]
		if type(sinif) == "string" and Siniflar.Harita[sinif] and not c then
			c = K.yeni(sinif)
			oy.yeniKah = true
		end
		if type(c) ~= "table" then
			oy.basladi = false
			return
		end
		c = K.onar(c)
		oy.hesap.yuva[yuva] = c
		oy.hesap.son = yuva
	end
	oy.yuva = yuva
	oy.c = c
	oy.d = K.turet(c)
	oy.tanri = false
	U.bekleyen[p] = nil
	S.oyuncular[p] = oy
	S.yolla(oy, "basladi", { yeni = oy.yeniKah == true, eglence = S.eglence })
	U.dogur(oy)
	S.oldu("girdi", oy)
	S.gorevTazele(oy)
end

function U.sil(p: Player, yuva: any)
	local oy = U.bekleyen[p]
	if oy and not oy.yukleniyor and not S.eglence and type(yuva) == "number" and oy.hesap.yuva[yuva] then
		oy.hesap.yuva[yuva] = false
		U.hesapYolla(oy)
		if oy.kayitVar then
			oy.hesap.damga = os.time()
			Kayit.kaydet(p.UserId, oy.hesap)
		end
	end
end

function U.kaydet(oy: Oy)
	if S.eglence or not oy.kayitVar or not oy.c then
		return
	end
	local c = oy.c
	if oy.hum and oy.hum.Health > 0 then
		c.hp = math.floor(oy.hum.Health)
	end
	if S.Insa then
		c.builds = S.Insa.yaz(oy)
	end
	oy.hesap.damga = os.time()
	Kayit.kaydet(oy.p.UserId, oy.hesap)
	Kayit.puan(oy.p.UserId, "seviye", c.lv)
	local n, m = 0, 0
	for _ in c.bosses do
		n += 1
	end
	for _ in c.moons do
		m += 1
	end
	Kayit.puan(oy.p.UserId, "dev", n)
	Kayit.puan(oy.p.UserId, "ay", m)
end

function U.gitti(p: Player)
	local oy = S.oyuncular[p]
	U.bekleyen[p] = nil
	if oy then
		S.oyuncular[p] = nil
		S.oldu("cikti", oy)
		U.kaydet(oy)
		if S.Insa then
			S.Insa.kaldir(oy)
		end
	end
end

-- ── çanta ──
local function yuva(c: any, y: any): (any, any)
	if type(y) == "number" and y % 1 == 0 and y >= 1 and y <= K.CANTA then
		return c.inv, y
	elseif type(y) == "string" and table.find(K.GIYIM, y) then
		return c.eq, y
	end
	return nil, nil
end
local function giyer(k: string, y: string): boolean
	local e = Esyalar[k]
	return e ~= nil and e.type == "armor" and e.slot == y
end

function I.sec(oy: Oy, i: any)
	if type(i) == "number" and i % 1 == 0 and i >= 1 and i <= K.KISAYOL then
		oy.c.hot = i
		oy.kombo = 0
		oy.gerT = nil
		U.eldeki(oy)
		oy.kirli = true
	end
end
function I.tasi(oy: Oy, a: any, b: any)
	local c = oy.c
	local ta, ka = yuva(c, a)
	local tb, kb = yuva(c, b)
	if type(b) == "string" and b:sub(1, 1) == "s" and oy.sandik then -- sandığa
		local sn = tonumber(b:sub(2))
		local l = c.chests[oy.sandik]
		if l and sn and sn >= 1 and sn <= 20 and ta == c.inv then
			ta[ka], l[sn] = l[sn] or false, ta[ka]
			oy.kirli = true
			U.eldeki(oy)
		end
		return
	elseif type(a) == "string" and a:sub(1, 1) == "s" and oy.sandik then
		local sn = tonumber(a:sub(2))
		local l = c.chests[oy.sandik]
		if l and sn and l[sn] and tb == c.inv then
			tb[kb], l[sn] = l[sn], tb[kb] or false
			oy.kirli = true
			U.eldeki(oy)
		end
		return
	end
	if not ta or not tb or (ta == tb and ka == kb) then
		return
	end
	local x, y = ta[ka], tb[kb]
	if not x then
		return
	end
	if tb == c.eq and not giyer(x.k, kb) or ta == c.eq and y and not giyer(y.k, ka) then
		return
	end
	if y and x.k == y.k and (x.u or 0) == (y.u or 0) and Esyalar[x.k].stack > 1 then
		local q = math.min(x.n, Esyalar[x.k].stack - y.n)
		y.n += q
		x.n -= q
		if x.n <= 0 then
			ta[ka] = false
		end
	else
		ta[ka], tb[kb] = y or false, x
	end
	if ta == c.eq or tb == c.eq then
		U.zirh(oy)
		U.tazele(oy)
	end
	U.eldeki(oy)
	oy.kirli = true
end
function I.giy(oy: Oy, i: any)
	local s = type(i) == "number" and oy.c.inv[i]
	local e = s and Esyalar[s.k]
	if e and e.type == "armor" then
		I.tasi(oy, i, e.slot)
	end
end
function I.cikar(oy: Oy, y: any)
	if type(y) == "string" and oy.c.eq[y] then
		for i = 1, K.CANTA do
			if not oy.c.inv[i] then
				I.tasi(oy, y, i)
				return
			end
		end
		S.soyle(oy, "Çantan dolu!", "#ff9a7a")
	end
end
function I.bol(oy: Oy, i: any)
	local s = type(i) == "number" and oy.c.inv[i]
	if s and s.n > 1 then
		for j = 1, K.CANTA do
			if not oy.c.inv[j] then
				local q = s.n // 2
				s.n -= q
				oy.c.inv[j] = { k = s.k, n = q, u = s.u }
				oy.kirli = true
				return
			end
		end
	end
end
function I.at(oy: Oy, i: any)
	local s = type(i) == "number" and oy.c.inv[i]
	if s and S.canli(oy) then
		oy.c.inv[i] = false
		local p = oy.hrp.Position + oy.hrp.CFrame.LookVector * 11
		S.dusur(p, s.k, s.n, s.u)
		oy.doluT = os.clock() + 1.5
		U.eldeki(oy)
		oy.kirli = true
	end
end
function I.diz(oy: Oy) -- kısayol dışındakileri sırala
	local c = oy.c
	local l = {}
	for i = K.KISAYOL + 1, K.CANTA do
		if c.inv[i] then
			table.insert(l, c.inv[i])
			c.inv[i] = false
		end
	end
	local sira = { weapon = 1, tool = 2, armor = 3, throw = 4, potion = 5, food = 6, call = 7, misc = 8, mat = 9, block = 10 }
	table.sort(l, function(a, b)
		local x, y = Esyalar[a.k], Esyalar[b.k]
		if x.type ~= y.type then
			return (sira[x.type] or 11) < (sira[y.type] or 11)
		elseif a.k ~= b.k then
			return a.k < b.k
		end
		return a.n > b.n
	end)
	for _, s in l do
		if Esyalar[s.k].stack > 1 then
			K.ver(c, s.k, s.n, s.u)
		else
			for i = K.KISAYOL + 1, K.CANTA do
				if not c.inv[i] then
					c.inv[i] = s
					break
				end
			end
		end
	end
	oy.kirli = true
end

local ETKI: { [string]: any } = { might = { 60, 0.25, "Hiddet", "#a45cff" }, moon = { 120, 1, "Ay Işığı", "#cfe0ff" }, warm = { 180, 1, "Kor Direnci", "#ff8a2a" }, wind = { 45, 1, "Rüzgâr", "#7ed957" } }
function I.kullan(oy: Oy, i: any)
	i = i or oy.c.hot
	local s = type(i) == "number" and oy.c.inv[i]
	local e = s and Esyalar[s.k]
	local g = os.clock()
	if not e or not S.canli(oy) or (oy.kulT or 0) > g then
		return
	end
	local function harca()
		s.n -= 1
		if s.n <= 0 then
			oy.c.inv[i] = false
			U.eldeki(oy)
		end
		oy.kirli = true
	end
	if e.type == "food" then
		if oy.c.food >= 99 and oy.hum.Health >= oy.d.hp then
			S.soyle(oy, "Karnın tok")
			return
		end
		oy.kulT = g + 0.9
		harca()
		oy.c.food = math.min(100, oy.c.food + (e.food or 0))
		S.iyilestir(oy, e.hp or 0)
		if s.k == "stew" then
			S.etki(oy, "warm", 90, 1, "Kor Direnci", "#ff8a2a")
		elseif s.k == "skewer" then
			S.etki(oy, "might", 60, 0.12, "Hiddet", "#a45cff")
		end
		S.fx(oy.hrp.Position, "ye", oy.p.UserId)
	elseif e.type == "potion" then
		oy.kulT = g + 1.1
		harca()
		if e.fx == "heal" then
			S.iyilestir(oy, oy.d.hp * 0.45)
		else
			local q = ETKI[e.fx]
			S.etki(oy, e.fx, q[1], q[2], q[3], q[4], s.k)
			if e.fx == "wind" then
				oy.st = 100
			end
		end
		S.fx(oy.hrp.Position, "iksir", oy.p.UserId, s.k)
	elseif s.k == "scroll" then
		oy.kulT = g + 3
		if g - oy.hasarT < 4 then
			S.soyle(oy, "Savaşırken tılsım çalışmaz!", "#ff9a7a")
			return
		end
		harca()
		S.fx(oy.hrp.Position, "isinlan")
		local h = D.yer.home
		U.isinla(oy, V(h.x + 20, h.y + 4, h.z + 16))
	elseif s.k == "egg" then
		oy.kulT = g + 1
		harca()
		oy.c.drake = (oy.c.drake + 1) % 6
		oy.kar:SetAttribute("Ejder", oy.c.drake)
		S.fx(oy.hrp.Position, "yumurta")
		S.soyle(oy, "Yavru ejderin renk değiştirdi!", "#ffe14d")
	elseif e.type == "armor" then
		I.giy(oy, i)
	elseif e.type == "call" then
		S.Dev.cagir(oy, s.k)
	elseif e.type == "throw" then
		S.Dovus.bomba(oy)
	end
end

function U.isinla(oy: Oy, p: Vector3)
	if not S.canli(oy) then
		return
	end
	oy.guvenliT = os.clock() + 2.5
	pcall(function()
		oy.p:RequestStreamAroundAsync(p, 3)
	end)
	if oy.kar and oy.kar.Parent then
		oy.kar:PivotTo(C(p) * oy.hrp.CFrame.Rotation)
		S.yolla(oy, "isinlandi", p)
	end
end

-- ── istasyon, üretim, dükkân ──
function U.istasyonlar(oy: Oy): { [string]: boolean }
	local o: { [string]: boolean } = { el = true }
	if oy.hrp then
		local p = oy.hrp.Position
		for _, m in game:GetService("CollectionService"):GetTagged("Istasyon") do
			local pp = (m :: Model).PrimaryPart
			if pp and m:IsDescendantOf(workspace) and (pp.Position - p).Magnitude < 22 then
				o[m:GetAttribute("Istasyon") :: string] = true
			end
		end
	end
	return o
end
function I.uret(oy: Oy, n: any, adet: any)
	local r = type(n) == "number" and Tarifler.Liste[n]
	if not r or not S.canli(oy) then
		return
	end
	local ist = U.istasyonlar(oy)
	local yap = math.clamp(if type(adet) == "number" then math.floor(adet) else 1, 1, 25)
	local top = 0
	for _ = 1, yap do
		local ok, ne = K.uret(oy.c, r, ist, S.eglence)
		if not ok then
			if top == 0 then
				S.soyle(oy, ne, "#ff9a7a")
			end
			break
		end
		top += 1
	end
	if top > 0 then
		S.yolla(oy, "uretti", r.out, r.n * top)
		S.gorevIlerlet(oy, "craft", r.out, top)
		S.xp(oy, math.min(40, (2 + r.lv) * math.min(top, 5)))
		S.gorevTazele(oy)
		U.eldeki(oy)
		oy.kirli = true
	end
end
function I.guclendir(oy: Oy, y: any)
	local t, k = yuva(oy.c, y)
	local s = t and t[k]
	if not s then
		return
	end
	if not U.istasyonlar(oy).anvil and not S.eglence then
		S.soyle(oy, "Rün Örsü’nün yanında olmalısın", "#ff9a7a")
		return
	end
	local r = K.guclendir(oy.c, s, S.rnd:NextNumber(), S.eglence)
	S.yolla(oy, "guclendi", r, s.k, s.u or 0)
	if r == "ok" then
		S.gorevIlerlet(oy, "up")
		S.fx(oy.hrp.Position, "ors")
		U.tazele(oy)
	end
	oy.kirli = true
end
local function npcYakin(oy: Oy, k: string): boolean
	local y = Yapilar.npcYer[k]
	return y ~= nil and S.canli(oy) and (oy.hrp.Position - y.Position).Magnitude < 26
end
U.npcYakin = npcYakin
function I.al(oy: Oy, npc: any, n: any, adet: any)
	local l = type(npc) == "string" and Tarifler.Dukkan[npc]
	local q = l and type(n) == "number" and l[n]
	if not q or not npcYakin(oy, npc) then
		return
	end
	local say = math.clamp(if type(adet) == "number" then math.floor(adet) else 1, 1, 50)
	if not K.al(oy.c, "coin", q[2] * say) then
		S.soyle(oy, "Altının yetmiyor", "#ff9a7a")
		return
	end
	S.ver(oy, q[1], say)
	S.yolla(oy, "ses", "coin")
end
function U.satis(k: string, u: number?): number
	return math.max(1, math.floor((Esyalar[k].price or 1) * 0.45 * (1 + 0.15 * (u or 0))))
end
function I.sat(oy: Oy, npc: any, i: any, hepsi: any)
	local s = type(i) == "number" and oy.c.inv[i]
	if not s or type(npc) ~= "string" or not Tarifler.Dukkan[npc] or not npcYakin(oy, npc) then
		return
	end
	if s.k:sub(1, 5) == "call_" and s.k == "call_zeval" then
		return
	end
	local n = if hepsi then s.n else 1
	s.n -= n
	oy.c.coin += U.satis(s.k, s.u) * n
	if s.n <= 0 then
		oy.c.inv[i] = false
		U.eldeki(oy)
	end
	oy.kirli = true
	S.yolla(oy, "ses", "coin")
end
function I.sifa(oy: Oy, npc: any)
	if type(npc) ~= "string" or not npcYakin(oy, npc) then
		return
	end
	S.iyilestir(oy, oy.d.hp)
	oy.c.mp = oy.d.mp
	oy.c.food = math.max(oy.c.food, 60)
	oy.c.warm = 60
	for _, k in { "yan", "zehir", "yavas" } do
		oy.bf[k] = nil
	end
	S.fx(oy.hrp.Position, "iksir", oy.p.UserId, "p_heal")
end
function I.puan(oy: Oy, k: any)
	local c = oy.c
	if c.sp > 0 and type(k) == "string" and c.stats[k] and c.stats[k] < 40 then
		c.stats[k] += 1
		c.sp -= 1
		U.tazele(oy)
	end
end
function I.ayar(oy: Oy, k: any, v: any)
	if type(k) == "string" and #k < 20 and (type(v) == "number" or type(v) == "boolean") then
		local n = 0
		for _ in oy.c.ayar do
			n += 1
		end
		if n < 24 or oy.c.ayar[k] ~= nil then
			oy.c.ayar[k] = v
			if k == "zirhGizle" then
				U.zirh(oy)
			end
			oy.kirli = true
		end
	end
end
function I.iz(oy: Oy, id: any)
	if type(id) == "string" and K.gorevHarita[id] then
		oy.c.track = id
		oy.kirli = true
	end
end
function I.kos(oy: Oy, v: any)
	oy.kos = v == true
end
function I.sikis(oy: Oy) -- takıldıysan köye dön
	if (oy.sikT or 0) < os.clock() then
		oy.sikT = os.clock() + 60
		local h = D.yer.home
		U.isinla(oy, V(h.x + 20, h.y + 4, h.z + 16))
	else
		S.soyle(oy, "Dakikada bir kez kullanılabilir", "#ff9a7a")
	end
end
--- sandık
function I.sandikAc(oy: Oy, k: any)
	if type(k) ~= "string" then
		oy.sandik = nil
		oy.kirli = true
		return
	end
	local v = S.Insa.sandikMi(oy, k)
	if v and S.canli(oy) and (oy.hrp.Position - v).Magnitude < 18 then
		local l = oy.c.chests[k]
		if not l then
			l = table.create(20, false)
			oy.c.chests[k] = l
		end
		for i = 1, 20 do
			l[i] = l[i] or false
		end
		oy.sandik = k
		oy.kirli = true
		U.esitle(oy)
		S.yolla(oy, "sandik", k)
	end
end

-- ── zamanla değişenler (saniyede 4 kez) ──
local ISI: { [number]: number } = { [0] = 60, 58, 58, 6, 26, 88, 78, 68, 56, 82, 50, 48 }
function U.isi(oy: Oy, t: number): number
	local p = oy.hrp.Position
	local b = D.iklim(p.X, p.Z)
	local _, f = H.gun(t)
	local T = ISI[b]
	if H.geceMi(f) then
		T -= if b == 5 then 46 else 18
	end
	local h, s = H.hava(t, b)
	if h == "rain" or h == "storm" then
		T -= 12 * s
	elseif h == "snow" then
		T -= 18 * s
	end
	local af = H.olay(t, b)
	if af == "tipi" then
		T -= 34
	end
	T += oy.d.warm * 5
	if p.Y > 130 and b ~= 10 then
		T -= 12
	end
	-- ocak, ateş, meşale
	for _, m in game:GetService("CollectionService"):GetTagged("Istasyon") do
		local k = m:GetAttribute("Istasyon")
		if k == "campfire" or k == "furnace" then
			local pp = (m :: Model).PrimaryPart
			if pp and (pp.Position - p).Magnitude < 22 then
				T = math.max(T, 66)
				oy.atesT = os.clock()
				break
			end
		end
	end
	if D.koyde(p.X, p.Z) then
		T = math.clamp(T, 46, 66)
	end
	local s2 = oy.c.inv[oy.c.hot]
	if s2 and s2.k == "torch" then
		T += 12
	end
	if S.etkin(oy, "warm") then
		T = math.clamp(T, 44, 62)
	end
	return T
end

local function durum(oy: Oy, dt: number, t: number)
	local c, d, hum = oy.c, oy.d, oy.hum
	local g = os.clock()
	if not S.canli(oy) then
		return
	end
	local hiz = oy.hrp.AssemblyLinearVelocity
	local kosuyor = oy.kos and V(hiz.X, 0, hiz.Z).Magnitude > 8
	if S.etkin(oy, "wind") or S.eglence then
		oy.st = 100
	elseif kosuyor then
		oy.st = math.max(0, oy.st - 9 * dt)
		if oy.st <= 0 then
			oy.kos = false
			S.yolla(oy, "yoruldu")
		end
	elseif not oy.blok then
		oy.st = math.min(100, oy.st + (if g - oy.vurT > 0.8 then 22 else 7) * dt)
	end
	c.mp = math.min(d.mp, c.mp + d.mp * (if S.eglence then 0.4 else 0.022) * dt)
	if not S.eglence then
		c.food = math.max(0, c.food - (if kosuyor then 0.11 else 0.062) * dt)
	end
	local T = U.isi(oy, t)
	c.warm = math.clamp(c.warm + math.clamp(T - c.warm, -2.2, 3.5) * dt, 0, 100)
	if S.eglence then
		c.warm = 60
	end
	local kayip = 0
	if c.food <= 0 then
		kayip += d.hp * 0.008
	end
	if c.warm < 8 then
		kayip += d.hp * 0.014 + 1
	elseif c.warm > 95 then
		kayip += d.hp * 0.01 + 0.5
	end
	local y = S.etkin(oy, "yan")
	if y then
		kayip += y.v
		if oy.hrp.Position.Y < 0 then
			oy.bf.yan = nil
		end
	end
	local z = S.etkin(oy, "zehir")
	if z then
		kayip += z.v
	end
	if kayip > 0 and not oy.tanri then
		hum.Health = math.max(0, hum.Health - kayip * dt)
		if hum.Health <= 0 then
			S.oyOldu(oy, nil)
			return
		end
	elseif hum.Health < d.hp and g - oy.hasarT > 5 then
		local k = if c.food > 70 then 0.03 elseif c.food > 25 then 0.014 else 0
		if oy.atesT and g - oy.atesT < 2 then
			k += 0.02
		end
		hum.Health = math.min(d.hp, hum.Health + d.hp * k * dt)
	end
	-- keşif
	local yr = D.yakinYer(oy.hrp.Position.X, oy.hrp.Position.Z, 26)
	if yr and not c.seen[yr.key] then
		c.seen[yr.key] = true
		S.yolla(oy, "kesif", yr.ad, yr.tip)
		S.gorevIlerlet(oy, "visit", yr.key)
		S.xp(oy, 30 + c.lv * 6)
		oy.kirli = true
	end
	c.time += dt
end

local birik, birikE, birikK = 0, 0, 0
function U.adim(dt: number)
	birik += dt
	birikE += dt
	birikK += dt
	if birik >= 0.25 then
		local t = S.zaman()
		for _, oy in S.oyuncular do
			local ok, h = pcall(durum, oy, birik, t)
			if not ok then
				warn("[durum] " .. tostring(h))
			end
			local bf = {}
			local g = os.clock()
			for k, b in oy.bf do
				if b.t > g then
					bf[k] = { math.floor((b.t - g) * 10) / 10, b.ad, b.renk, b.s, b.ikon }
				else
					oy.bf[k] = nil
				end
			end
			S.yollaH(oy, "durum", math.floor(oy.st), math.floor(oy.c.mp), math.floor(oy.c.food), math.floor(oy.c.warm), bf)
			if oy.kar and oy.kar.Parent then
				oy.kar:SetAttribute("Gorunmez", S.etkin(oy, "hide") ~= nil)
				oy.kar:SetAttribute("Sv", oy.c.lv)
				if oy.kar:GetAttribute("Ejder") == nil then
					oy.kar:SetAttribute("Ejder", oy.c.drake)
				end
			end
		end
		birik = 0
	end
	if birikE >= 0.2 then
		birikE = 0
		for _, oy in S.oyuncular do
			if oy.kirli then
				oy.kirli = false
				U.esitle(oy)
			end
		end
	end
	if birikK >= 90 then
		birikK = 0
		for _, oy in S.oyuncular do
			task.spawn(U.kaydet, oy)
		end
	end
end

function U.kur()
	Players.PlayerRemoving:Connect(U.gitti)
	Players.PlayerAdded:Connect(U.geldi)
	for _, p in Players:GetPlayers() do
		task.spawn(U.geldi, p)
	end
	game:BindToClose(function()
		local n = 0
		for p, oy in S.oyuncular do
			n += 1
			task.spawn(function()
				S.oyuncular[p] = nil
				U.kaydet(oy)
				n -= 1
			end)
		end
		local t = os.clock()
		while n > 0 and os.clock() - t < 25 do
			task.wait(0.1)
		end
	end)
end

return U
