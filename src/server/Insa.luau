--!strict
-- Blok yerleştirme, kırma, arazi kazma; oyuncunun yapıları kaydedilir ve geri kurulur
local RS = game:GetService("ReplicatedStorage")
local Ortak = RS:WaitForChild("Ortak")
local N = require(Ortak:WaitForChild("Nesne") :: ModuleScript) :: any
local Z = require(Ortak:WaitForChild("Zemin") :: ModuleScript) :: any
local Bloklar = require(Ortak:WaitForChild("Veri"):WaitForChild("Bloklar") :: ModuleScript) :: any
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local U = require(script.Parent:WaitForChild("Oyuncular") :: ModuleScript) :: any
local D, Esyalar, K = S.D, S.Esyalar, S.K
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local B = {}
S.Insa = B
local KOK = workspace:WaitForChild("Yapilar")
local dunya: { [string]: any } = {} -- anahtar → { oy, k, d, m, p, hasar }
B.dunya = dunya
B.SINIR = 1500
type Oy = any

local function an(x: number, y: number, z: number): string
	return `{x},{y},{z}`
end
function B.dolu(p: Vector3): boolean
	for y = -1, 2 do
		if dunya[an(math.floor(p.X / 4), math.floor(p.Y / 4) + y, math.floor(p.Z / 4))] then
			return true
		end
	end
	return false
end
--- korunan bölge mi (köy, arena, istasyon, ray)
function B.korunan(x: number, z: number): string?
	for _, s in D.yerler do
		if (x - s.x) ^ 2 + (z - s.z) ^ 2 < (s.r + 4) ^ 2 then
			return s.ad
		end
	end
	local d = D.hat.yakin(x, z)
	return if d and d < 14 then "demiryolu" else nil
end

local function istem(m: Model, tur: string, yazi: string, ad: string)
	local pp = m.PrimaryPart
	if pp then
		local pr = Instance.new("ProximityPrompt")
		pr.ActionText, pr.ObjectText = yazi, ad
		pr.MaxActivationDistance = 10
		pr.RequiresLineOfSight = false
		pr:SetAttribute("Tur", tur)
		pr:AddTag("Istem")
		pr.Parent = pp
	end
end
B.istem = istem
local ISTEM: { [string]: { string } } = {
	chest = { "sandik", "Aç" }, bed = { "yatak", "Burada uyu" }, door = { "kapi", "Aç / Kapat" }, workbench = { "istasyon", "Üret" }, furnace = { "istasyon", "Üret" }, anvil = { "ors", "Güçlendir" }, cauldron = { "istasyon", "Üret" }, campfire = { "istasyon", "Pişir" },
}
B.ISTEM = ISTEM

local function kur(oy: Oy, k: string, x: number, y: number, z: number, d: number)
	local a = an(x, y, z)
	local m = N.kur(k, C(x * 4 + 2, y * 4, z * 4 + 2) * A(0, d * math.pi / 2, 0), KOK)
	m:SetAttribute("Sahip", oy.p.UserId)
	m:SetAttribute("Blok", a)
	local q = ISTEM[k]
	if q then
		istem(m, q[1], q[2], Esyalar[k].name)
	end
	dunya[a] = { oy = oy, k = k, d = d, m = m, p = V(x * 4 + 2, y * 4 + 2, z * 4 + 2), hasar = 0 }
	oy.yapi[a] = dunya[a]
	oy.yapiN += 1
end

function U.istek.yerlestir(oy: Oy, x: any, y: any, z: any, d: any)
	for _, q in { x, y, z } do
		if type(q) ~= "number" or q % 1 ~= 0 or math.abs(q) > 600 then
			return
		end
	end
	local s = oy.c.inv[oy.c.hot]
	local e = s and Esyalar[s.k]
	local g = os.clock()
	if not e or e.type ~= "block" or not S.canli(oy) or (oy.yerT or 0) > g or not oy.yapi then
		return
	end
	oy.yerT = g + 0.12
	local p = V(x * 4 + 2, y * 4 + 2, z * 4 + 2)
	if (oy.hrp.Position - p).Magnitude > 34 or dunya[an(x, y, z)] then
		return
	end
	if oy.yapiN >= B.SINIR then
		S.soyle(oy, `En çok {B.SINIR} blok kurabilirsin`, "#ff9a7a")
		return
	end
	local yer = B.korunan(p.X, p.Z)
	if yer then
		S.soyle(oy, `{yer} rünlerle korunuyor, burada yapı kurulamaz`, "#ff9a7a")
		return
	end
	if Bloklar[s.k].k ~= "PLANT" and Bloklar[s.k].k ~= "MODEL" then
		for _, q in S.oyuncular do
			if S.canli(q) then
				local h = q.hrp.Position
				if math.abs(h.X - p.X) < 3 and math.abs(h.Z - p.Z) < 3 and math.abs(h.Y - p.Y) < 4.4 then
					return
				end
			end
		end
	end
	local k = s.k
	s.n -= 1
	if s.n <= 0 then
		oy.c.inv[oy.c.hot] = false
		U.eldeki(oy)
	end
	kur(oy, k, x, y, z, if type(d) == "number" then math.floor(d) % 4 else 0)
	S.fx(p, "koy", k)
	S.gorevIlerlet(oy, "place", k)
	oy.kirli = true
end

local function sok(a: string)
	local b = dunya[a]
	if b then
		dunya[a] = nil
		if b.oy.yapi then
			b.oy.yapi[a] = nil
			b.oy.yapiN -= 1
		end
		b.m:Destroy()
	end
end

--- bloğa vuruş; dönen: vuruldu mu
function B.vur(oy: Oy, m: Model, alet: string?, sev: number): boolean
	local a = m:GetAttribute("Blok")
	local b = type(a) == "string" and dunya[a]
	if not b then
		return false
	end
	if b.oy ~= oy and not S.eglence then
		S.soyle(oy, `Bu yapı {b.oy.p.DisplayName} adlı oyuncunun`, "#ff9a7a")
		return true
	end
	local t = Bloklar[b.k]
	local guc = if t.tool and alet == t.tool then 0.5 + sev * 0.4 else 0.3
	if S.eglence then
		guc = 99
	end
	b.hasar += guc
	S.fxh(b.p, "kaz", b.k)
	if b.hasar >= t.hard then
		sok(a)
		S.fx(b.p, "kirik", b.k)
		if not S.eglence then
			S.ver(oy, b.k, 1) -- kendi yapını sökünce bloğun geri gelir
			local l = oy.c.chests[a]
			if l then
				for _, s in l do
					if s then
						S.dusur(b.p, s.k, s.n, s.u, oy)
					end
				end
				oy.c.chests[a] = nil
			end
		end
		if type(oy.c.spawn) == "table" and oy.c.spawn[4] == a then
			oy.c.spawn = false
		end
	end
	return true
end
--- patlama ya da dev: oyuncu yapılarına zarar vermez, yalnız efekt

--- araziyi kaz
function B.kaz(oy: Oy, p: Vector3, alet: string, sev: number): boolean
	if (oy.hrp.Position - p).Magnitude > 22 or p.Y < D.TABAN + 8 then
		return false
	end
	local yer = B.korunan(p.X, p.Z)
	if yer then
		if (oy.uyariT or 0) < os.clock() then
			oy.uyariT = os.clock() + 3
			S.soyle(oy, `{yer} rünlerle korunuyor, kazılamaz`, "#ff9a7a")
		end
		return false
	end
	local h, b = D.kolon(p.X, p.Z)
	local der = math.max(0, h - p.Y)
	local yumusak = der < 14
	if alet == "shovel" and not yumusak or alet == "pickaxe" and sev < 1 and der > 90 then
		S.soyle(oy, if alet == "shovel" then "Taş için kazma gerekli" else "Daha iyi bir kazma gerekli", "#ffb36a")
		return false
	end
	oy.kazG = (oy.kazG or 0) + (if (alet == "shovel") == yumusak then 1 else 0.55) * (0.5 + sev * 0.28)
	S.fxh(p, "kaz", Z.kazi(der, b, 1))
	if oy.kazG >= 1 then
		oy.kazG = 0
		workspace.Terrain:FillBall(p, 3.6 + sev * 0.25, Enum.Material.Air)
		local k = Z.kazi(der, b, S.rnd:NextNumber())
		S.ver(oy, k, 1)
		local r = S.rnd:NextNumber()
		if der > 24 then -- derinde kendiliğinden cevher
			if r < 0.05 then
				S.ver(oy, "coal", 1)
			elseif r < 0.085 and sev >= 1 then
				S.ver(oy, "rawiron", 1)
			elseif r < 0.1 and sev >= 2 then
				S.ver(oy, "rawgold", 1)
			elseif r < 0.106 and sev >= 2 then
				S.ver(oy, "gem", 1)
			end
		elseif b == 9 and r < 0.02 then
			S.ver(oy, "ember", 1)
		end
	end
	return true
end

-- ── kayıt ──
function B.yaz(oy: Oy): string
	local g: { [string]: { string } } = {}
	for a, b in oy.yapi or {} do
		local l = g[b.k]
		if not l then
			l = {}
			g[b.k] = l
		end
		table.insert(l, a .. "," .. b.d)
	end
	local o = {}
	for k, l in g do
		table.insert(o, k .. ":" .. table.concat(l, ";"))
	end
	return table.concat(o, "|")
end
function B.geriKur(oy: Oy)
	oy.yapi, oy.yapiN = {}, 0
	local s = oy.c.builds
	if type(s) ~= "string" or s == "" then
		return
	end
	local n = 0
	for _, g in s:split("|") do
		local q = g:split(":")
		if q[2] and Bloklar[q[1]] then
			for _, a in q[2]:split(";") do
				local f = a:split(",")
				local x, y, z, d = tonumber(f[1]), tonumber(f[2]), tonumber(f[3]), tonumber(f[4])
				if x and y and z then
					if dunya[an(x, y, z)] then -- yeri dolu: çantaya iade
						K.ver(oy.c, q[1], 1)
					else
						kur(oy, q[1], x, y, z, d or 0)
					end
					n += 1
					if n % 30 == 0 then
						task.wait()
						if not oy.p.Parent then
							return
						end
					end
				end
			end
		end
	end
end
function B.kaldir(oy: Oy)
	for a, b in oy.yapi or {} do
		dunya[a] = nil
		b.m:Destroy()
	end
	oy.yapi = nil
end
function B.sandikMi(oy: Oy, a: string): Vector3?
	local b = dunya[a]
	return if b and b.k == "chest" and b.oy == oy then b.p else nil
end
S.uzerine("girdi", function(oy)
	if not oy.yapi then
		B.geriKur(oy)
	end
end)

-- ── istemler: sandık, yatak, kapı, istasyon ──
function B.istemCalis(oy: Oy, pr: ProximityPrompt, tur: string): boolean
	local m = pr:FindFirstAncestorWhichIsA("Model") :: Model
	if tur == "sandik" then
		local a = m:GetAttribute("Blok") :: string
		if B.sandikMi(oy, a) then
			U.istek.sandikAc(oy, a)
		else
			S.soyle(oy, "Bu sandık başkasının", "#ff9a7a")
		end
	elseif tur == "yatak" then
		local a = m:GetAttribute("Blok") :: string
		local b = dunya[a]
		if b and b.oy == oy then
			oy.c.spawn = { math.floor(b.p.X), math.floor(b.p.Y), math.floor(b.p.Z), a }
			S.soyle(oy, "Doğum noktan buraya bağlandı", "#7dff9a")
			S.Afet.uyu(oy)
			oy.kirli = true
		else
			S.soyle(oy, "Bu yatak başkasının", "#ff9a7a")
		end
	elseif tur == "kapi" then
		local ac = not m:GetAttribute("Acik")
		m:SetAttribute("Acik", ac)
		for _, ad in { "Kanat", "Kol" } do
			local p = m:FindFirstChild(ad) :: BasePart?
			local kk = m:FindFirstChild("Kanat") :: BasePart
			if p and kk then
				p.CanCollide = not ac
			end
		end
		local kn = m:FindFirstChild("Kanat") :: BasePart
		local kl = m:FindFirstChild("Kol") :: BasePart
		if kn then
			local ment = kn.CFrame * C(if ac then -1.55 else -1.55, 0, 0)
			local r = ment * A(0, if ac then -1.45 else 1.45, 0) * ment:Inverse()
			kn.CFrame = r * kn.CFrame
			if kl then
				kl.CFrame = r * kl.CFrame
			end
			S.fxh(kn.Position, "ses", "door", 1, 1)
		end
	elseif tur == "istasyon" then
		S.yolla(oy, "panel", "uretim", m:GetAttribute("Istasyon"))
	elseif tur == "ors" then
		S.yolla(oy, "panel", "guclendir")
	else
		return false
	end
	return true
end
--- köylerdeki sabit istasyonlara istem ekle
function B.sabitIstemler()
	for _, m in game:GetService("CollectionService"):GetTagged("Istasyon") do
		local k = m:GetAttribute("Istasyon") :: string
		if not m:GetAttribute("Blok") and (m :: Model).PrimaryPart and not (m :: Model).PrimaryPart:FindFirstChildWhichIsA("ProximityPrompt") then
			istem(m :: Model, ISTEM[k][1], ISTEM[k][2], Esyalar[k].name)
		end
	end
end
return B
