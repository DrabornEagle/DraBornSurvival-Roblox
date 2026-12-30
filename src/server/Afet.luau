--!strict
-- Hava afetleri, gece/şafak olayları, uyku ve kendiliğinden inen ay
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local D, H, Arazi, O = S.D, S.H, S.Arazi, S.O
local V = Vector3.new
local rnd: Random = S.rnd
local A = {}
S.Afet = A
type Oy = any

local function zemin(p: Vector3): Vector3
	return V(p.X, Arazi.zemin(p.X, p.Y + 12, p.Z), p.Z)
end
--- başının üstünde çatı ya da mağara tavanı var mı
local function kapali(oy: Oy): boolean
	return workspace:Raycast(oy.hrp.Position + V(0, 3, 0), V(0, 90, 0), Arazi.isin) ~= nil
end
A.kapali = kapali
local function cevre(oy: Oy, yay: number): Vector3
	local a, r = rnd:NextNumber(0, 6.28), math.sqrt(rnd:NextNumber()) * yay
	local p = oy.hrp.Position + oy.hrp.AssemblyLinearVelocity * V(0.5, 0, 0.5)
	return zemin(V(p.X + math.cos(a) * r, p.Y, p.Z + math.sin(a) * r))
end
local function vur(c: Vector3, r: number, T: number, h: number, o: any, gor: string, renk: string)
	S.fx(c, "tele", r, T, "#ffcf6a")
	S.sonra(T, function()
		S.fx(c, gor, if gor == "simsek" then nil else r, renk)
		S.daire(c, r, h, o)
		for _, e in S.icinde(c, r) do
			if not e.boss then
				S.canliVur(e, h * 1.5, { up = 5 })
			end
		end
	end)
end

local AF: { [string]: (Oy, number, number, number, number) -> number } = {}
-- dönen değer: bir sonraki vuruşa kadar bekleme
function AF.firtina(oy, g)
	vur(cevre(oy, 40), 8, 1.3, 16 + 2.4 * g, { stun = 0.6, up = 5 }, "simsek", "#cfe0ff")
	return rnd:NextNumber(4, 7)
end
function AF.simsek(oy, g)
	vur(cevre(oy, 26), 8, 1.1, 18 + 2.6 * g, { stun = 0.6, up = 6 }, "simsek", "#cfe0ff")
	return rnd:NextNumber(1.4, 2.6)
end
function AF.dolu(oy, g)
	if not kapali(oy) then
		for _ = 1, 2 do
			local c = cevre(oy, 17)
			S.fxh(c, "dus", "buz", 0.7, 1.6, "#dff6ff")
			S.sonra(0.7, function()
				S.fxh(c, "buzpat", 3, "#dff6ff")
				S.daire(c, 3.4, 5 + 0.8 * g, { slow = 0.8 })
			end)
		end
	end
	return 0.55
end
function AF.deprem(oy, g)
	S.yolla(oy, "sallan", 0.55, 1.6)
	vur(cevre(oy, 20), 9, 1.2, 14 + 2.2 * g, { up = 9, kb = 4 }, "yarik", "#ffb35a")
	return rnd:NextNumber(1.6, 2.8)
end
function AF.goktasi(oy, g)
	local c = cevre(oy, 34)
	S.fx(c, "meteor", 11, 1.7, "#ff8a4a")
	S.sonra(1.7, function()
		S.fx(c, "patlama", 11, "#ff8a4a")
		S.daire(c, 11, 24 + 3 * g, { up = 9, kb = 10, burn = 2 })
		if rnd:NextNumber() < 0.35 then
			S.dusur(c, if rnd:NextNumber() < 0.6 then "ember" else "rawiron", 1)
		end
	end)
	return rnd:NextNumber(1.3, 2.6)
end
function AF.tipi(oy)
	if not kapali(oy) and not S.etkin(oy, "warm") then
		S.etki(oy, "yavas", 1.6, 1, "Tipi", "#dff4ff")
	end
	return 1.2
end
local function hortum(oy: Oy, g: number, t: number, b: number, s: number, ad: string): number
	for i = 0, if ad == "kumhortum" then 1 else 0 do
		local x, z = H.hortum(t, b, s, i)
		local p = oy.hrp.Position
		local dx, dz = x - p.X, z - p.Z
		local u = math.sqrt(dx * dx + dz * dz)
		if u < 24 and p.Y - D.yukseklik(x, z) < 70 then
			S.oyVur(oy, 9 + 1.4 * g, { up = 15, kb = 9, kacilmaz = true })
			return 0.9
		elseif u < 110 then
			S.yollaH(oy, "cek", V(dx / u, 0, dz / u) * (1 - u / 110) * 13)
			return 0.12
		end
	end
	return 0.35
end
AF.hortum = function(oy, g, t, b, s)
	return hortum(oy, g, t, b, s, "hortum")
end
AF.kumhortum = function(oy, g, t, b, s)
	return hortum(oy, g, t, b, s, "kumhortum")
end

-- ── uyku ──
function A.uyu(oy: Oy)
	local gun, f = H.gun(S.zaman())
	if not H.geceMi(f) then
		return
	end
	for _, e in S.canlilar do
		if not e.oldu and e.hedef == oy and (e.p - oy.hrp.Position).Magnitude < 70 then
			S.soyle(oy, "Yakında düşman varken uyuyamazsın", "#ff9a7a")
			return
		end
	end
	oy.uyuT = os.clock() + 25
	local n, u = 0, 0
	for _, q in S.oyuncular do
		n += 1
		if q.uyuT and q.uyuT > os.clock() then
			u += 1
		end
	end
	if u * 2 >= n then
		S.herkese("uyku")
		S.sonra(1.6, function()
			S.zamanAyarla(gun, H.SAFAK - 0.004)
		end)
	else
		S.herkese("soyle", `{oy.p.DisplayName} uyumak istiyor ({u}/{math.ceil(n / 2)})`, "#bfd0ff")
	end
end

-- ── gün akışı ──
local sonGece: boolean? = nil
local ayT = 0
local function gunAkis()
	local gun, f = H.gun(S.zaman())
	local gece = H.geceMi(f)
	if sonGece == nil then
		sonGece = gece
	end
	if gece ~= sonGece then
		sonGece = gece
		if gece then
			local ay = H.ay(gun)
			S.herkese("bayrak", ay.ad .. " doğdu", ay.ilan, ay.col)
			for _, oy in S.oyuncular do
				oy.gece = S.canli(oy)
			end
			ayT = if rnd:NextNumber() < 0.4 then f + rnd:NextNumber(0.07, 0.17) else 9
		else
			S.herkese("bayrak", `{gun + 1}. gün`, "Şafak söktü. Gece yaratıkları gölgeye çekiliyor.", "#ffd58a")
			for _, oy in S.oyuncular do
				if oy.gece and S.canli(oy) then
					oy.c.nights += 1
					S.gorevIlerlet(oy, "night", nil, 1)
					S.xp(oy, 60 + oy.c.lv * 12)
					oy.kirli = true
				end
				oy.gece = false
			end
		end
	end
	-- ay kendi kendine iner: güçlü ve açık arazideki bir oyuncunun üstüne
	if gece and f > ayT then
		ayT = 9
		local l = {}
		for _, oy in S.oyuncular do
			local p = oy.hrp and oy.hrp.Position
			if S.canli(oy) and oy.c.lv >= 7 and not D.koyde(p.X, p.Z, 90) and D.yukseklik(p.X, p.Z) > 2 and math.abs(p.Y - D.yukseklik(p.X, p.Z)) < 14 and not S.Dev.yakinDev(p, 420) then
				table.insert(l, oy)
			end
		end
		if #l > 0 then
			local oy = l[rnd:NextInteger(1, #l)]
			local ay = H.ay(gun)
			S.bayrak(oy, "Ay alçalıyor…", `{ay.ad} seni gördü. Hazırlan ya da bir köye sığın!`, ay.col)
			S.fx(oy.hrp.Position, "ayiniyor", 9)
			S.sonra(9, function()
				if S.canli(oy) and not D.koyde(oy.hrp.Position.X, oy.hrp.Position.Z, 60) then
					local q = oy.hrp.Position + oy.hrp.CFrame.LookVector * V(1, 0, 1) * 60
					S.Dev.dogur("disliay", q, math.max(8, oy.c.lv + 1), ay)
				end
			end)
		end
	end
end

local bir = 0
function A.adim(dt: number)
	bir += dt
	if bir < 0.1 then
		return
	end
	bir = 0
	gunAkis()
	local g, t = os.clock(), S.zaman()
	for _, oy in S.oyuncular do
		if S.canli(oy) and (oy.afT or 0) < g then
			local p = oy.hrp.Position
			local b = D.iklim(p.X, p.Z)
			local ad, u, s = H.olay(t, b)
			if ad and u > 0 then
				local k = `{ad}{s}{b}`
				if oy.afK ~= k then
					oy.afK = k
					local q = H.OLAYAD[ad]
					S.bayrak(oy, q[1], q[2], q[3])
					S.yolla(oy, "sesli", "uyari")
					oy.afT = g + 4
				elseif D.koyde(p.X, p.Z, 4) or p.Y < D.yukseklik(p.X, p.Z) - 14 or (p.Y > 180 and b ~= 10) then
					oy.afT = g + 0.5
				else
					oy.afT = g + AF[ad](oy, oy.c.lv, t, b, s)
				end
			else
				oy.afT = g + 0.5
			end
		end
	end
end
A.O = O
return A
