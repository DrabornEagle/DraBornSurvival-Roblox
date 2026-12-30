--!strict
-- Devler ve ay canavarları: her birinin kendi saldırıları, evreleri ve savunmasız anları
local RS = game:GetService("ReplicatedStorage")
local Ortak = RS:WaitForChild("Ortak")
local Veri = Ortak:WaitForChild("Veri")
local Devler = require(Veri:WaitForChild("Devler") :: ModuleScript) :: any
local Aylar = require(Veri:WaitForChild("Aylar") :: ModuleScript) :: { any }
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local Y = require(script.Parent:WaitForChild("Yaratik") :: ModuleScript) :: any
local Yapilar = require(script.Parent:WaitForChild("Yapilar") :: ModuleScript) :: any
local D, O, H, K, Arazi, Esyalar = S.D, S.O, S.H, S.K, S.Arazi, S.Esyalar
local V = Vector3.new
local M = 3
local rnd: Random = S.rnd
local X = {}
S.Dev = X
type B = any
local KOK = workspace:WaitForChild("Canlilar")
local KIZIL = "#ff3b30"

-- ── araçlar ──
local function yerde(p: Vector3): Vector3
	return V(p.X, Arazi.zemin(p.X, p.Y + 10, p.Z), p.Z)
end
local function ileri(b: B, m: number, a: number?): Vector3
	return yerde(b.p + O.yon(b.yaw + (a or 0)) * m * M)
end
local function hedefP(b: B): Vector3
	local h = b.hedef
	if h and S.canli(h) then
		return yerde(h.hrp.Position - V(0, 2, 0))
	end
	return yerde(b.p + O.yon(b.yaw) * 30)
end
--- saldırı başlat: sıra = { {saniye, işlev}, ... }
local function run(b: B, k: string, sure: number, sira: { any }, a: any?)
	table.sort(sira, function(x, y)
		return x[1] < y[1]
	end)
	b.act = { k = k, t = 0, sure = sure, s = sira, i = 1, a = a or {} }
	local h = hedefP(b)
	Y.eylem(b, k, sure, string.format("%.1f|%.1f|%.1f", h.X, h.Y, h.Z))
end
local function ipucu(b: B, yazi: string, renk: string?)
	for _, oy in S.hedefler(b.p, 330) do
		S.yolla(oy, "ipucu", yazi, renk or "#ffd0a0")
	end
end
local function R(b: B, o: any?): any
	local q = o or {}
	q.src = b
	return q
end
--- daire: önce halka, sonra darbe
local function halka(b: B, c: Vector3, r: number, T: number, mul: number, o: any?, gor: string?, sonra: (() -> ())?)
	S.fx(c, "tele", r * M, T, KIZIL)
	S.sonra(T, function()
		if b.bitti then
			return
		end
		S.fx(c, gor or "sarsinti", r * M, b.def.col)
		S.daire(c, r * M, b.D * mul, R(b, o))
		if sonra then
			sonra()
		end
	end)
end
local function yayT(b: B, c: Vector3, yaw: number, r: number, yarim: number, T: number, mul: number, o: any?, gor: string?)
	S.fx(c, "teleyay", yaw, r * M, yarim, T, KIZIL)
	S.sonra(T, function()
		if b.bitti then
			return
		end
		S.fx(c, gor or "biç", yaw, r * M, yarim, b.def.col)
		S.yay(c, yaw, r * M, yarim, b.D * mul, R(b, o))
	end)
end
local function hatT(b: B, c: Vector3, yaw: number, uz: number, en: number, T: number, mul: number, o: any?, gor: string?)
	S.fx(c, "telehat", yaw, uz * M, en * M, T, KIZIL)
	S.sonra(T, function()
		if b.bitti then
			return
		end
		S.fx(c, gor or "yarikhat", yaw, uz * M, en * M, b.def.col)
		S.hat(c, yaw, uz * M, en * M, b.D * mul, R(b, o))
	end)
end
local function hedefler(b: B): { any }
	local l = S.hedefler(b.p, 75 * M)
	return l
end
--- hedeflerin çevresine yağan şeyler
local function yagdir(b: B, sira: { any }, n: number, t0: number, ara: number, z: any)
	for i = 0, n - 1 do
		table.insert(sira, { t0 + i * ara, function()
			local l = hedefler(b)
			local oy = l[i % math.max(1, #l) + 1]
			local m = if oy then oy.hrp.Position + oy.hrp.AssemblyLinearVelocity * V(1, 0, 1) * 0.35 else b.p
			local yay = if i % 3 == 0 then 1 else z.yay or 10
			local a, u = rnd:NextNumber(0, 6.28), math.sqrt(rnd:NextNumber()) * yay * M
			local c = yerde(V(m.X + math.cos(a) * u, m.Y, m.Z + math.sin(a) * u))
			S.fx(c, "tele", z.r * M, z.T, KIZIL)
			S.fx(c, "dus", z.md, z.T, z.olc or 3, z.renk or b.def.col)
			S.sonra(z.T, function()
				if b.bitti then
					return
				end
				S.fx(c, z.gor or "patlama", z.r * M, z.renk or b.def.col)
				S.daire(c, z.r * M, b.D * z.mul, R(b, table.clone(z.o or {})))
				if z.sonra then
					z.sonra(c)
				end
			end)
		end })
	end
end
--- çizgi boyunca atılma; duvara çarparsa sersemler
local function atil(b: B, yaw: number, uz: number, hiz: number, en: number, mul: number, o: any?, bitti: ((boolean) -> ())?)
	local yn = O.yon(yaw)
	local git, vur = 0, {}
	b.atil = true
	S.kare(function(dt)
		if b.oldu or b.bitti then
			return true
		end
		local ad = hiz * M * dt
		git += ad
		local n = b.p + yn * ad
		local carp = false
		local c = workspace:Raycast(b.p + V(0, 6, 0), yn * (b.r + ad + 2), Arazi.isin)
		if c and c.Normal.Y < 0.5 then
			carp = true
		end
		if O.duzUzak(n, b.ev) > 74 * M then
			carp = true
		end
		if not carp then
			b.p = V(n.X, b.p.Y, n.Z)
		end
		b.yaw = yaw
		for _, oy in S.hedefler(b.p, b.r + en * M + 20) do
			if not vur[oy] and O.duzUzak(oy.hrp.Position, b.p) < b.r + en * M * 0.5 and math.abs(oy.hrp.Position.Y - b.p.Y) < b.h then
				vur[oy] = true
				local q = R(b, table.clone(o or {}))
				q.yon = yn
				S.oyVur(oy, b.D * mul, q)
			end
		end
		if carp or git > uz * M then
			b.atil = false
			if bitti then
				bitti(carp)
			end
			return true
		end
		return false
	end)
end
local function sersemlet(b: B, t: number, yazi: string?)
	b.act = nil
	b.sersem = os.clock() + t
	b.cdT = os.clock() + t + 0.4
	Y.eylem(b, "sersem", t)
	S.fx(b.p + V(0, b.h * 0.7, 0), "sersem", t)
	if yazi then
		ipucu(b, yazi, "#ffe14d")
	end
end
local function cagirM(b: B, tur: string, n: number, uz: number)
	for i = 1, n do
		local a = i / n * 6.28 + b.yaw
		local c = yerde(b.p + V(math.cos(a), 0, math.sin(a)) * uz * M)
		S.fx(c, "sutun", 5, 20, 0.9, b.def.col)
		S.sonra(0.6, function()
			if not b.bitti then
				local e = Y.dogur(tur, c, math.max(1, b.lv - 4))
				e.ev = b.ev
			end
		end)
	end
end
--- süpüren ışın: P(u) yerdeki noktayı verir
local function isin(b: B, t0: number, t1: number, r: number, mul: number, P: (number) -> Vector3, renk: string, o: any?, iz: boolean?)
	local vur = {}
	local bas = os.clock()
	local fxT, izT = 0, 0
	S.kare(function()
		local t = os.clock() - bas
		if b.bitti or t > t1 or b.oldu then
			return true
		end
		if t < t0 then
			return false
		end
		local p = yerde(P((t - t0) / (t1 - t0)))
		if t > fxT then
			fxT = t + 0.05
			S.fxh(p, "isin", b.id, renk, r * M)
		end
		if iz and t > izT then
			izT = t + 0.35
			S.havuz(p, r * M * 0.8, 3.4, b.D * 0.25, "ates", R(b, { burn = 1.5 }))
		end
		for _, oy in S.hedefler(p, r * M + 12) do
			if O.duzUzak(oy.hrp.Position, p) < r * M and math.abs(oy.hrp.Position.Y - p.Y) < 16 and (vur[oy] or 0) < t then
				vur[oy] = t + 0.4
				S.oyVur(oy, b.D * mul, R(b, table.clone(o or {})))
			end
		end
		return false
	end)
end
--- gezen hortum
local function hortum(b: B, bas: Vector3, yaw: number, sure: number, hiz: number, r: number, mul: number, tip: string, faz: number)
	local yn = O.yon(yaw)
	local ya = V(-yn.Z, 0, yn.X)
	S.fx(bas, "hortum", yaw, sure, hiz * M, r * M, tip, faz)
	local t, vur = 0, {}
	S.kare(function(dt)
		t += dt
		local p = bas + yn * hiz * M * t + ya * math.sin(t * 1.6 + faz) * 16
		p = yerde(V(p.X, bas.Y, p.Z))
		for _, oy in S.hedefler(p, r * M + 26) do
			if O.duzUzak(oy.hrp.Position, p) < r * M and (vur[oy] or 0) < t then
				vur[oy] = t + 1.1
				S.oyVur(oy, b.D * mul, R(b, { up = 13, kb = 7, burn = if tip == "ates" then 2 else nil }))
			end
		end
		return t > sure or b.bitti
	end)
end
local function cekim(b: B, sure: number, r: number, guc: number)
	S.fx(b.p, "girdap", r * M, b.def.col, sure)
	local t = 0
	S.kare(function(dt)
		t += dt
		for _, oy in S.hedefler(b.p, r * M) do
			local d = b.p - oy.hrp.Position
			local u = V(d.X, 0, d.Z)
			if u.Magnitude > 5 and (oy.cekT or 0) < os.clock() then
				oy.cekT = os.clock() + 0.12
				S.yollaH(oy, "cek", u.Unit * guc)
			end
		end
		return t > sure or b.bitti or b.oldu
	end)
end

-- ── saldırılar ──
local A: { [string]: { [string]: (B) -> () } } = {}
local function ofke(b: B, T: number, yazi: string)
	run(b, "ofke", T, { { 0.8, function()
		S.fx(b.p, "ofke", 22 * M, b.def.col)
		S.daire(b.p, 10 * M, b.D * 0.3, R(b, { kb = 22, up = 8 }))
	end } })
	ipucu(b, yazi, b.def.col)
	S.fx(b.p, "ses", "kukre", 1.4, 0.85)
end

A.buzboynuz = {
	ez = function(b)
		ipucu(b, "Toynaklarını kaldırdı! Halkadan çık, dalganın üstünden zıpla!")
		run(b, "ez", 1.9, { { 0.02, function()
			halka(b, b.p, 8, 0.95, 1, { kb = 11, up = 8 }, nil, function()
				S.dalga(b.p, 17 * M, 40, b.D * 0.55, R(b, { up = 5, slow = 2, renk = "#7fe3ff" }))
			end)
		end } })
	end,
	nefes = function(b)
		ipucu(b, "Ayaz soluyor! Yana kaç!")
		local s = { { 0.02, function()
			S.fx(b.p, "teleyay", b.yaw, 17 * M, 0.5, 0.95, KIZIL)
		end } }
		for i = 0, 5 do
			table.insert(s, { 1 + i * 0.28, function()
				S.fx(b.p + V(0, 8, 0), "solu", b.yaw, 17 * M, "#bdf3ff")
				S.yay(b.p, b.yaw, 17 * M, 0.5, b.D * 0.34, R(b, { slow = 2.4, kb = 2 }))
			end } :: any)
		end
		run(b, "nefes", 3, s)
	end,
	hucum = function(b)
		ipucu(b, "Hücum geliyor! Yana kaç, duvara toslasın!")
		run(b, "hucum", 3.4, { { 0.9, function() end } })
		local yaw = O.yaw(hedefP(b).X - b.p.X, hedefP(b).Z - b.p.Z)
		b.yaw = yaw
		S.fx(b.p, "telehat", yaw, 46 * M, 5 * M, 0.95, KIZIL)
		S.sonra(0.95, function()
			atil(b, yaw, 46, 22, 5, 1.35, { kb = 16, up = 9 }, function(carp)
				if carp then
					S.fx(b.p, "sarsinti", 24, "#cfeaff")
					sersemlet(b, 3.4, "Duvara tosladı! Şimdi vur!")
				end
			end)
		end)
	end,
	yagmur = function(b)
		ipucu(b, "Buz sarkıtları düşüyor!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 16 else 10, 0.6, 0.17, { md = "buz", T = 1.15, r = 3, mul = 0.7, yay = 11, renk = "#9fe8ff", gor = "buzpat", olc = 5, o = { slow = 2 } })
		run(b, "yagmur", 3, s)
	end,
}
A.akrepsah = {
	kiskac = function(b)
		run(b, "kiskac", 1.9, { { 0.02, function()
			yayT(b, b.p, b.yaw, 9.5, 1.2, 0.6, 0.8, { kb = 7 })
		end }, { 0.75, function()
			yayT(b, b.p, b.yaw, 9.5, 1.2, 0.5, 0.9, { kb = 9 })
		end } })
	end,
	igne = function(b)
		ipucu(b, "Kuyruğunu kaldırdı! Çizgiden çekil!")
		local s = {}
		for i = 0, if b.evre > 1 then 2 else 0 do
			table.insert(s, { 0.02 + i * 0.75, function()
				local h = hedefP(b)
				b.yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
				hatT(b, b.p, b.yaw, 17, 3.6, 0.8, 1.25, { poison = 1, kb = 5 })
			end })
		end
		run(b, "igne", 1.8 + (#s - 1) * 0.75, s)
	end,
	gomul = function(b)
		ipucu(b, "Kuma gömüldü! Durma, gölgesinden kaç!")
		run(b, "gomul", 4.6, { { 0.7, function()
			b.gizli = true
			b.part:SetAttribute("Gomulu", true)
			S.fx(b.p, "sarsinti", 18, "#e8c88a")
		end }, { 2.7, function()
			local h = hedefP(b)
			b.p = V(h.X, h.Y, h.Z)
			halka(b, h, 7.5, 0.9, 1.5, { up = 14, kb = 6 }, "patlama")
		end }, { 3.6, function()
			b.gizli = false
			b.part:SetAttribute("Gomulu", false)
		end } })
	end,
	asit = function(b)
		ipucu(b, "Zehir tükürüyor! Göllere basma!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 9 else 6, 0.4, 0.2, { md = "asit", T = 1.1, r = 3.2, mul = 0.6, yay = 8, renk = "#7dff5a", gor = "asit", o = { poison = 0.7 }, sonra = function(c)
			S.havuz(c, 9, 6, b.D * 0.2, "zehir", R(b, { poison = 0.5 }))
		end })
		run(b, "asit", 2.4, s)
	end,
}
A.kozkabuk = {
	ez = function(b)
		run(b, "ez", 2.1, { { 0.02, function()
			halka(b, ileri(b, 4), 9, 1.1, 1.1, { kb = 12, up = 9 }, nil, function()
				S.dalga(b.p, 20 * M, 34, b.D * 0.6, R(b, { up = 6, burn = 1.5, renk = "#ff7a1a" }))
			end)
		end } })
	end,
	alev = function(b)
		ipucu(b, "Alev püskürtüyor! Arkasına geç!")
		local s = { { 0.02, function()
			S.fx(b.p, "teleyay", b.yaw, 18 * M, 0.75, 1, KIZIL)
		end } }
		for i = 0, 8 do
			table.insert(s, { 1.05 + i * 0.27, function()
				local a = b.yaw + math.sin(i * 0.8) * 0.45
				S.fx(b.p + V(0, 8, 0), "solu", a, 18 * M, "#ff8a2a")
				S.yay(b.p, a, 18 * M, 0.42, b.D * 0.4, R(b, { burn = 2 }))
			end } :: any)
		end
		run(b, "alev", 3.8, s)
	end,
	kabuk = function(b)
		ipucu(b, "Kabuğuna çekildi! Uzak dur, boynu çıkınca vur!")
		local s = {}
		for i = 0, 7 do
			table.insert(s, { 0.6 + i * 0.5, function()
				for j = 0, 5 do
					S.mermi({ tip = "ates", e = b, p = b.p + V(0, 7, 0), v = O.yon(b.yaw + i * 0.35 + j * 1.047) * 52, r = 1.6, omur = 2, olcek = 1.6, renk = "#ff8a2a", vur = function(q)
						S.oyVur(q, b.D * 0.45, R(b, { burn = 2, kb = 4 }))
					end })
				end
			end })
		end
		table.insert(s, { 4.7, function()
			ipucu(b, "Boynu dışarıda! Başına vur!", "#ffe14d")
		end })
		run(b, "kabuk", 8, s)
	end,
	baca = function(b)
		ipucu(b, "Yer kaynıyor! Kızaran yerlerden kaç!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 12 else 8, 0.3, 0.24, { md = "", T = 1, r = 3.4, mul = 0.75, yay = 9, renk = "#ff6a1a", gor = "yarik", o = { up = 10, burn = 2 }, sonra = function(c)
			S.havuz(c, 8, 5, b.D * 0.22, "lav", R(b, { burn = 1.5 }))
		end })
		run(b, "baca", 3, s)
	end,
	dalga = function(b)
		ipucu(b, "Üç dalga geliyor! Üstlerinden zıpla!")
		local s = {}
		for i = 0, 2 do
			table.insert(s, { 0.9 + i * 0.85, function()
				S.fx(b.p, "sarsinti", 20, "#ff7a1a")
				S.dalga(b.p, 30 * M, 38, b.D * 0.65, R(b, { up = 7, burn = 1, renk = "#ff7a1a" }))
			end })
		end
		run(b, "dalga", 3.6, s)
	end,
}
A.vorlun = {
	seri = function(b)
		ipucu(b, "Pençe serisi! Geri çekil, bitince vur!")
		local s = {}
		for i = 0, 2 + (if b.evre > 1 then 1 else 0) do
			table.insert(s, { 0.02 + i * 0.52, function()
				local h = hedefP(b)
				b.yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
				b.v = O.yon(b.yaw) * 34
				yayT(b, b.p + O.yon(b.yaw) * 6, b.yaw, 8.5, 1, 0.42, 0.62, { kb = 5 })
			end })
		end
		run(b, "seri", 0.52 * #s + 1.5, s)
	end,
	atil = function(b)
		ipucu(b, "Üstüne sıçrıyor! Halkadan çık!")
		run(b, "atil", 1.9, { { 0.02, function()
			local h = hedefP(b)
			b.ucus = { a = b.p, b = h, t0 = 0.45, t1 = 1, y = 26 }
			halka(b, h, 6.5, 1, 1.15, { kb = 12, up = 8 })
		end } })
	end,
	ulu = function(b)
		ipucu(b, "Uluyor! Uzaklaş!")
		run(b, "ulu", 2.6, { { 0.3, function()
			S.fx(b.p, "ses", "ulu", 1.4, 0.9)
			halka(b, b.p, 13, 0.9, 0.7, { kb = 18, stun = 0.9 }, "ofke")
		end }, { 1.3, function()
			cagirM(b, "curuk", 3, 9)
			b.hizT = os.clock() + 8
		end } })
	end,
	isinlar = function(b)
		ipucu(b, "Ay ışınları! Aydınlık halkalardan çık!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 18 else 12, 0.5, 0.15, { md = "isik", T = 0.95, r = 3, mul = 0.65, yay = 12, renk = "#ff8a9a", gor = "isikpat" })
		run(b, "isinlar", 3.2, s)
	end,
}
A.oburgok = {
	cek = function(b)
		ipucu(b, "Seni ağzına çekiyor! Koş, uzaklaş!")
		run(b, "cek", 5, { { 0.6, function()
			cekim(b, 3.1, 30, 15)
			halka(b, yerde(b.p), 11, 3.2, 1.7, { up = 14, kb = 10 }, "patlama")
		end } })
	end,
	isin = function(b)
		ipucu(b, "Boşluk ışını! Süpürdüğü yaydan çık!")
		local h = hedefP(b)
		local d = math.clamp(O.duzUzak(h, b.p), 20, 130)
		local s = if rnd:NextNumber() < 0.5 then 1 else -1
		local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
		run(b, "isin", 4.6, { { 0.1, function()
			isin(b, 1.1, 3.9, 3.2, 0.6, function(u)
				return b.p + O.yon(yaw + O.lerp(-0.9, 0.9, u) * s) * (d + math.sin(u * 11) * 9)
			end, "#3dffe0", { kb = 6 })
		end } })
	end,
	tukur = function(b)
		ipucu(b, "Yuttuklarını tükürüyor!")
		local s = {}
		yagdir(b, s, 7 + b.faz * 2, 0.4, 0.2, { md = "kaya", T = 1.25, r = 4, mul = 0.85, yay = 12, renk = "#8fa8b0", gor = "sarsinti", olc = 7, o = { kb = 9, up = 7 } })
		run(b, "tukur", 3.4, s)
	end,
	yagmur = function(b)
		ipucu(b, "Gök çatlıyor, kıymıklar iniyor!")
		local s = {}
		yagdir(b, s, 12 + b.faz * 2, 0.3, 0.13, { md = "kiymik", T = 0.95, r = 2.8, mul = 0.6, yay = 14, renk = "#3dffe0", o = { slow = 1 } })
		run(b, "yagmur", 3.4, s)
	end,
	kol = function(b)
		ipucu(b, "Çapa kolları saplanıyor! Kollara vur, düşür!")
		local s = {}
		for i = 0, 3 do
			table.insert(s, { 0.05 + i * 0.35, function()
				local h = hedefP(b)
				local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z) + (i - 1.5) * 0.3
				hatT(b, yerde(b.p), yaw, 34, 4, 1, 0.9, { up = 10, kb = 6 })
			end })
		end
		run(b, "kol", 3.6, s)
	end,
}

-- ay canavarları: ortak saldırılar
local function ayIsir(b: B)
	ipucu(b, if b.ay.key == "gonca" then "Goncasıyla dalıyor, yana kaç!" else "Isırmaya dalıyor, yana kaç! Dişi saplanınca vur!")
	local h = hedefP(b)
	run(b, "isir", 5.9, { { 0.02, function()
		b.ucus = { a = b.p, b = V(h.X, h.Y, h.Z), t0 = 1.2, t1 = 1.75, y = 30 }
		halka(b, h, 8.5, 1.75, 1.4, { kb = 14, up = 9 }, nil, function()
			S.dalga(h, 18 * M, 36, b.D * 0.4, R(b, { up = 5, renk = b.ay.col }))
			ipucu(b, "Saplandı! Bütün gücünle vur!", "#ffe14d")
		end)
	end } })
end
local function ayYuvar(b: B)
	ipucu(b, "Yuvarlanacak, yolundan çekil!")
	local h = hedefP(b)
	local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
	b.yaw = yaw
	run(b, "yuvar", 4.8, { { 0.02, function()
		S.fx(yerde(b.p), "telehat", yaw, 52 * M, 14 * M, 1.2, KIZIL)
	end }, { 1.2, function()
		atil(b, yaw, 48, 18, 5, 1.2, { kb = 18, up = 11 })
	end } })
end
local function ayCek(b: B)
	ipucu(b, "Seni ağzına çekiyor! Uzaklaş!")
	run(b, "cek", 5.4, { { 0.8, function()
		cekim(b, 3.6, 30, 14)
		halka(b, yerde(b.p), 9.5, 3.8, 1.5, { kb = 10, up = 12 }, "patlama")
	end } })
end
local function ayDis(b: B)
	ipucu(b, if b.ay.key == "ejder" then "Yıldız yağmuru, halkalardan çık!" else "Diş yağmuru, halkalardan çık!")
	local s = {}
	yagdir(b, s, if b.evre > 1 then 17 else 12, 0.5, 0.15, { md = if b.ay.key == "ejder" then "yildiz" else "dis", T = 1.15, r = 2.9, mul = 0.62, yay = 11, renk = b.ay.col2, o = b.ay.etki })
	run(b, "dis", 3.4, s)
end
local SAL: { [string]: (B) -> () } = {}
function SAL.moonbeams(b)
	A.vorlun.isinlar(b)
end
function SAL.aybuz(b)
	ipucu(b, "Buz dikenleri yürüyor, hattın yanına kaç!")
	local s = {}
	for i = -1, 1 do
		table.insert(s, { 0.1, function()
			local h = hedefP(b)
			local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z) + i * (if b.evre > 1 then 0.42 else 0.6)
			local o = yerde(b.p)
			for j = 1, 11 do
				S.sonra(j * 0.16, function()
					local c = yerde(o + O.yon(yaw) * j * 3.6 * M)
					halka(b, c, 2.6, 0.6, 0.85, { slow = 2.4, up = 8 }, "buzpat")
				end)
			end
		end })
	end
	run(b, "aybuz", 3.2, s)
end
function SAL.ayalev(b)
	ipucu(b, "Ateş yağıyor, yanan çemberlerin dışına çık!")
	local s = {}
	yagdir(b, s, if b.evre > 1 then 18 else 13, 0.4, 0.17, { md = "ates", T = 1.1, r = 3, mul = 0.6, yay = 12, renk = "#ff7a1c", o = { burn = 2 }, sonra = function(c)
		S.havuz(c, 8, 4.5, b.D * 0.2, "ates", R(b, { burn = 1.5 }))
	end })
	run(b, "ayalev", 3.4, s)
end
function SAL.aykum(b)
	ipucu(b, "Kum hortumları! Aralarından geç!")
	run(b, "aykum", 3.2, { { 0.8, function()
		local h = hedefP(b)
		local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
		for i = -1, 1 do
			hortum(b, yerde(b.p + O.yon(yaw + i * 0.6) * 24), yaw + i * 0.34, 7, 9, 3.4, 0.7, "kum", i * 2)
		end
	end } })
end
function SAL.aylav(b)
	ipucu(b, "Yanardağları patladı! Lav göllerinde durma!")
	local s = {}
	yagdir(b, s, if b.evre > 1 then 13 else 9, 0.5, 0.24, { md = "lav", T = 1.3, r = 3.6, mul = 0.7, yay = 10, olc = 5, renk = "#ff5a1a", o = { burn = 3 }, sonra = function(c)
		S.havuz(c, 11, 8, b.D * 0.28, "lav", R(b, { burn = 2 }))
	end })
	run(b, "aylav", 3.6, s)
end
function SAL.aysimsek(b)
	ipucu(b, "Yıldırım çağırıyor, hiç durma!")
	local s = {}
	for i = 0, if b.evre > 1 then 12 else 9 do
		table.insert(s, { 0.35 + i * 0.36, function()
			for _, oy in hedefler(b) do
				local c = yerde(oy.hrp.Position)
				S.fx(c, "tele", 2.7 * M, 0.62, "#9fc0ff")
				S.sonra(0.62, function()
					S.fx(c, "simsek", nil, "#cfe0ff")
					S.daire(c, 2.7 * M, b.D * 0.7, R(b, { stun = 0.5, slow = 1.2 }))
				end)
			end
		end })
	end
	run(b, "aysimsek", 5, s)
end
function SAL.aykuf(b)
	ipucu(b, "Sporlar patlıyor! Temiz yol ara!")
	local s = {}
	yagdir(b, s, 9, 0.4, 0.2, { md = "spor", T = 1.1, r = 3.4, mul = 0.5, yay = 12, renk = "#b6ff3a", gor = "asit", o = { poison = 1 }, sonra = function(c)
		S.havuz(c, 13, 7, b.D * 0.18, "zehir", R(b, { poison = 0.6 }))
	end })
	run(b, "aykuf", 3, s)
end
function SAL.aygoz(b)
	if b.evre > 1 and rnd:NextNumber() < 0.45 then
		ipucu(b, "Kollar yerden çıkıyor, yana kay!")
		local s = {}
		yagdir(b, s, 10, 0.3, 0.26, { md = "", T = 0.9, r = 3.2, mul = 0.8, yay = 5, renk = "#c65cff", gor = "kol", o = { up = 13, slow = 1.4 } })
		run(b, "aykol", 3.8, s)
		return
	end
	ipucu(b, "Işını yerde sekiz çiziyor, çizginin dışında dur!")
	local h = hedefP(b)
	run(b, "aygoz", 5.6, { { 0.1, function()
		isin(b, 1.2, 5.2, 3, 0.55, function(u)
			local a = u * 6.28 * 1.5
			return V(h.X + math.sin(a) * 42, h.Y, h.Z + math.sin(a * 2) * 24)
		end, "#c65cff", { slow = 1.4 })
	end } })
end
function SAL.aynefes(b)
	if rnd:NextNumber() < 0.5 then
		ipucu(b, "Kanat dalgası! Üstünden zıpla!")
		local s = {}
		for i = 0, 2 do
			table.insert(s, { 0.8 + i * 0.75, function()
				S.dalga(yerde(b.p), 28 * M, 44, b.D * 0.6, R(b, { up = 8, kb = 12, renk = "#2bf0a0" }))
			end })
		end
		run(b, "aykanat", 3.2, s)
		return
	end
	ipucu(b, "Yıldız ateşi! Geldiği yana yuvarlan!")
	local h = hedefP(b)
	local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
	local d = math.clamp(O.duzUzak(h, b.p), 24, 110)
	local s = if rnd:NextNumber() < 0.5 then 1 else -1
	run(b, "aynefes", 4.2, { { 0.1, function()
		isin(b, 1.1, 3.6, 3.4, 0.6, function(u)
			return b.p + O.yon(yaw + O.lerp(-1, 1, u) * s) * d
		end, "#5dffc0", { burn = 2 }, true)
	end } })
end
function SAL.aydisli(b)
	if rnd:NextNumber() < 0.5 then
		ipucu(b, "Zaman kafesi! Akreple yelkovanın üstünden atla!")
		local c = hedefP(b)
		run(b, "aykafes", 7, { { 0.6, function()
			S.fx(c, "saat", 17 * M, 5.6)
			local t, vur = 0, {}
			S.kare(function(dt)
				t += dt
				if t > 0.9 then
					for _, oy in S.hedefler(c, 19 * M) do
						local p = oy.hrp.Position
						local u = O.duzUzak(p, c)
						if u < 17 * M and p.Y - Arazi.zemin(p.X, p.Y, p.Z) < 4.6 and (vur[oy] or 0) < t then
							local a = O.yaw(p.X - c.X, p.Z - c.Z)
							for _, q in { { t * 1.1, 1 }, { t * -0.62, 0.65 } } do
								if u < 17 * M * q[2] and math.abs(O.acifark(a, q[1])) * u < 3.4 then
									vur[oy] = t + 0.8
									S.oyVur(oy, b.D * 0.7, R(b, { up = 7, slow = 1 }))
								end
							end
						end
					end
				end
				return t > 5.6 or b.bitti
			end)
		end } })
		return
	end
	ipucu(b, "Dişliler yuvarlanıyor, çizgilerinden çekil!")
	local s = {}
	for i = 0, if b.evre > 1 then 5 else 3 do
		table.insert(s, { 0.1 + i * 0.55, function()
			local h = hedefP(b)
			local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
			local o = yerde(b.p)
			S.fx(o, "telehat", yaw, 50 * M, 4.4 * M, 0.9, KIZIL)
			S.sonra(0.9, function()
				S.fx(o, "disli", yaw, 50 * M, 26 * M)
				S.mermi({ tip = "bos", e = b, p = o + V(0, 5, 0), v = O.yon(yaw) * 26 * M, r = 5.4, omur = 1.9, del = 20, vur = function(q)
					S.oyVur(q, b.D * 0.9, R(b, { kb = 12, up = 8 }))
				end })
			end)
		end })
	end
	run(b, "aydisli", 4, s)
end
function SAL.aytac(b)
	if rnd:NextNumber() < 0.45 then
		ipucu(b, "Diken kafesi! Yeşil ışıklı boşluktan kaç!")
		local c = hedefP(b)
		local bos = rnd:NextNumber(0, 6.28)
		run(b, "aydiken", 4.6, { { 0.1, function()
			S.fx(c, "kafes", 11 * M, 3.2, bos)
			S.sonra(3.1, function()
				if b.bitti then
					return
				end
				S.fx(c, "patlama", 11 * M, "#ff5fae")
				S.daire(c, 11 * M, b.D * 1.3, R(b, { poison = 1, up = 8 }))
			end)
		end } })
		return
	end
	X.kollar(b, "aytac", "Yaprak fırtınası! Kollarla birlikte dön!", 4, "#ff5fae", { poison = 0.6 })
end
--- dönen kollar (Ulukoru yaprak, Goncay taç)
function X.kollar(b: B, k: string, yazi: string, n: number, renk: string, o: any)
	ipucu(b, yazi)
	local yo = if rnd:NextNumber() < 0.5 then 1 else -1
	local w = 0.62 + (if b.evre > 1 then 0.14 else 0)
	local c, y0 = yerde(b.p), b.yaw
	run(b, k, 6.6, { { 0.1, function()
		S.fx(c, "kollar", n, 25 * M, 1.2, 4.6, y0, w * yo, renk)
		local t, vur = 0, {}
		S.kare(function(dt)
			t += dt
			if t > 1.2 then
				for _, oy in S.hedefler(c, 26 * M) do
					local p = oy.hrp.Position
					local u = O.duzUzak(p, c)
					if u > 8 and u < 25 * M and (vur[oy] or 0) < t then
						local a = O.yaw(p.X - c.X, p.Z - c.Z)
						for i = 0, n - 1 do
							if math.abs(O.acifark(a, y0 + (t - 1.2) * w * yo + i / n * 6.283)) * u < 4.4 then
								vur[oy] = t + 0.55
								S.oyVur(oy, b.D * 0.5, R(b, table.clone(o)))
								break
							end
						end
					end
				end
			end
			return t > 5.8 or b.bitti or b.oldu
		end)
	end } })
end

A.volkarth = {
	ez = function(b)
		ipucu(b, "Ayağını kaldırdı! Halkadan çık, dalganın üstünden zıpla!")
		local c = ileri(b, 5)
		run(b, "ez", 2.8, { { 0.02, function()
			halka(b, c, 12, 1.35, 1.2, { kb = 15, up = 11 }, nil, function()
				S.dalga(c, 30 * M, 42, b.D * 0.55, R(b, { up = 8, renk = b.def.col }))
			end)
		end } })
	end,
	kuyruk = function(b)
		ipucu(b, "Kuyruğunu savuruyor! Üstünden zıpla ya da ayaklarının dibine gir!")
		local s = if rnd:NextNumber() < 0.5 then 1 else -1
		run(b, "kuyruk", 2.9, { { 0.02, function()
			S.fx(b.p, "telehalka", 7 * M, 25 * M, 1.1, KIZIL)
		end }, { 1.1, function()
			local t, vur = 0, {}
			S.fx(b.p, "biç", b.yaw, 25 * M, 3.1, b.def.col)
			S.kare(function(dt)
				t += dt
				for _, oy in S.hedefler(b.p, 27 * M) do
					local p = oy.hrp.Position
					local u = O.duzUzak(p, b.p)
					if not vur[oy] and u > 7 * M and u < 25 * M and p.Y - Arazi.zemin(p.X, p.Y, p.Z) < 5.4 and math.abs(O.acifark(O.yaw(p.X - b.p.X, p.Z - b.p.Z), b.yaw + math.pi + t / 0.7 * 6.28 * s)) < 0.5 then
						vur[oy] = true
						S.oyVur(oy, b.D * 1.1, R(b, { kb = 24, up = 10 }))
					end
				end
				return t > 0.75 or b.bitti
			end)
		end } })
	end,
	isir = function(b)
		ipucu(b, "Isırıyor! Başı yere inince bütün gücünle vur!")
		run(b, "isir", 4.8, { { 0.45, function()
			local h = hedefP(b)
			local d = math.clamp(O.duzUzak(h, b.p), 24, 44)
			b.yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
			halka(b, yerde(b.p + O.yon(b.yaw) * d), 6.4, 1.05, 1.4, { kb = 10, up = 6 }, nil, function()
				ipucu(b, "Başı yerde! Şimdi!", "#ffe14d")
			end)
		end } })
	end,
	nefes = function(b)
		ipucu(b, "Sırtı parlıyor! Işının süpüreceği yaydan çık!")
		local h = hedefP(b)
		local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
		local d = math.clamp(O.duzUzak(h, b.p), 40, 156)
		local s, w = if rnd:NextNumber() < 0.5 then 1 else -1, if b.evre > 1 then 1.05 else 0.8
		run(b, "nefes", 6, { { 0.02, function()
			S.fx(b.p, "ses", "dolum", 1.3, 0.8)
		end }, { 0.1, function()
			isin(b, 2, 4.8, 3.8, 0.75, function(u)
				return b.p + O.yon(yaw + O.lerp(-w, w, u) * s) * (d + math.sin(u * 11) * 8)
			end, "#b070ff", { burn = 2, kb = 8 }, b.evre > 1)
		end } })
	end,
	diken = function(b)
		ipucu(b, "Sırtından obsidyen yağdırıyor! Halkalardan çık!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 18 else 12, 0.7, 0.13, { md = "obsidyen", T = 1.4, r = 3.2, mul = 0.7, yay = 12, olc = 6, renk = b.def.col, o = { up = 6 } })
		run(b, "diken", 4, s)
	end,
	nova = function(b)
		ipucu(b, "KOR PATLAMASI! Hemen uzaklaş!", "#ff8a7a")
		run(b, "nova", 5, { { 0.02, function()
			S.fx(b.p, "ses", "dolum", 1.4, 0.7)
			S.fx(b.p, "topla", 26 * M, 3.3, b.def.col)
			halka(b, b.p, 26, 3.4, 2, { kb = 26, up = 14 }, "nova")
		end } })
	end,
}
A.mordahan = {
	bic = function(b)
		ipucu(b, "Kılıcını savuruyor! Yayın dışına kaç, son inişte yana atıl!")
		run(b, "bic", 4.3, { { 0.3, function()
			yayT(b, b.p, b.yaw, 15.5, 1.2, 0.68, 0.9, { kb = 10 })
		end }, { 1.35, function()
			yayT(b, b.p, b.yaw, 15.5, 1.2, 0.56, 1, { kb = 12 })
		end }, { 2.3, function()
			hatT(b, b.p, b.yaw, 24, 5, 0.75, 1.4, { up = 11, kb = 8 })
		end } })
	end,
	hilal = function(b)
		ipucu(b, "Ruh hilalleri! Üstünden zıpla ya da yana kaç!")
		local s = {}
		for i = 0, if b.evre > 1 then 3 else 2 do
			table.insert(s, { 0.85 + i * 0.62, function()
				local h = hedefP(b)
				b.yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
				S.mermi({ tip = "hilal", e = b, p = yerde(b.p) + V(0, 2, 0) + O.yon(b.yaw) * 9, v = O.yon(b.yaw) * 74, r = 4.6, omur = 2.2, del = 12, olcek = 2, renk = "#3fc4ff", vur = function(q)
					S.oyVur(q, b.D * 0.75, R(b, { kb = 8, slow = 1 }))
				end })
			end })
		end
		run(b, "hilal", 3.4, s)
	end,
	tac = function(b)
		ipucu(b, "Tacının kırıkları göğe kalktı! Halkalardan çık!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 16 else 11, 0.8, 0.13, { md = "tac", T = 1.3, r = 3, mul = 0.7, yay = 11, renk = "#3fc4ff", gor = "buzpat", olc = 4.6 })
		run(b, "tac", 3.6, s)
	end,
	hamle = function(b)
		ipucu(b, "Üstüne atlıyor! Halkadan çık!")
		local h = hedefP(b)
		run(b, "hamle", 3, { { 0.02, function()
			b.ucus = { a = b.p, b = h, t0 = 0.7, t1 = 1.5, y = 34 }
			halka(b, h, 7.6, 1.5, 1.25, { kb = 14, up = 9 }, nil, function()
				S.dalga(h, 18 * M, 38, b.D * 0.5, R(b, { up = 6, renk = "#3fc4ff" }))
			end)
		end } })
	end,
	cagir = function(b)
		ipucu(b, "Ölülerini çağırıyor!")
		run(b, "cagir", 2.6, { { 1, function()
			cagirM(b, "curuk", 2, 9)
			cagirM(b, "kemikokcu", 2, 11)
		end } })
	end,
	taht = function(b)
		ipucu(b, "RUH TÖRENİ! Kılıç yerdeyken savunmasız: çabuk vur ya da uzaklaş!", "#ffe14d")
		run(b, "taht", 7.4, { { 0.02, function()
			S.fx(b.p, "topla", 23 * M, 5.8, "#3fc4ff")
			S.fx(b.p, "tele", 23 * M, 6, KIZIL)
			b.toren = b.hp
			local n = b.act
			S.sonra(6, function()
				if b.act == n and not b.bitti then
					b.toren = nil
					S.fx(b.p, "nova", 23 * M, "#3fc4ff")
					S.daire(b.p, 23 * M, b.D * 1.9, R(b, { kb = 22, up = 13 }))
				end
			end)
		end } })
	end,
}
A.ulukoru = {
	ez = function(b)
		ipucu(b, "Yumruklarını kaldırdı! Ayak dibi güvenli, dalganın üstünden zıpla!")
		local c = ileri(b, 7.5)
		run(b, "ez", 2.8, { { 0.02, function()
			S.fx(c, "tele", 9.5 * M, 1.3, KIZIL)
		end }, { 1.3, function()
			S.fx(c, "sarsinti", 9.5 * M, b.def.col)
			for _, oy in S.hedefler(c, 9.5 * M + 10) do
				if O.duzUzak(oy.hrp.Position, c) < 9.5 * M and O.duzUzak(oy.hrp.Position, b.p) > 4.6 * M then
					S.oyVur(oy, b.D * 1.2, R(b, { kb = 13, up = 10, burn = if b.evre > 1 then 2 else nil }))
				end
			end
			S.dalga(c, 22 * M, 38, b.D * 0.5, R(b, { up = 6, renk = b.def.col }))
		end } })
	end,
	savur = function(b)
		ipucu(b, "Kolunu savuruyor! Geri çekil ya da ayağının dibine gir!")
		run(b, "savur", 2.2, { { 0.02, function()
			yayT(b, b.p, b.yaw, 15, 1.3, 1.1, 1.05, { kb = 24, up = 9, ic = 4.4 * M })
		end } })
	end,
	kok = function(b)
		ipucu(b, "Kökleri yerin altından geliyor! Durma, halkalardan kaç!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 16 else 11, 0.7, 0.24, { md = "", T = 0.92, r = 2.8, mul = 0.65, yay = 6, renk = "#b98a4a", gor = "kok", o = { up = 11, slow = 1 } })
		run(b, "kok", 4.2, s)
	end,
	firlat = function(b)
		ipucu(b, "Kaya söküyor! Düşeceği yerden kaç!")
		local s = {}
		for i = 0, if b.evre > 1 then 2 else 0 do
			table.insert(s, { 1.2 + i * 0.3, function()
				local c = hedefP(b) + V((i - 1) * (if b.evre > 1 then 18 else 0), 0, 0)
				S.fx(c, "dus", "kaya", 1.2, 12, "#8a8478", b.p + V(0, b.h * 0.8, 0))
				halka(b, c, 5.4, 1.2, 1.15, { kb = 13, up = 10 })
			end })
		end
		run(b, "firlat", 3.2, s)
	end,
	yaprak = function(b)
		X.kollar(b, "yaprak", "Yaprak fırtınası! Dönen kolların arasında yürü!", if b.evre > 1 then 5 else 4, if b.evre > 1 then "#ff8a2a" else "#9ad04a", { kb = 4 })
	end,
	yurek = function(b)
		ipucu(b, "Göğsünü açtı! Yüreğine vur: hasar iki kat! Patlamadan önce kaç!", "#ffe14d")
		run(b, "yurek", 5.6, { { 0.02, function()
			S.fx(b.p, "topla", 20 * M, 4.1, b.def.col)
			halka(b, b.p, 20, 4.3, 1.8, { kb = 22, up = 12 }, "nova")
		end } })
	end,
}
A.zeval = {
	avuc = function(b)
		ipucu(b, "Eli iniyor! Halkadan çık, saplanınca ele vur!")
		run(b, "avuc", 5.4, { { 0.05, function()
			local c = hedefP(b)
			halka(b, c, 8, 1.4, 1.3, { kb = 14, up = 10 }, nil, function()
				b.el = { c = c, t = os.clock() + 3.4, hp = b.max * 0.04 }
				ipucu(b, "El saplandı! Ele vur, diz çökert!", "#ffe14d")
			end)
		end } })
	end,
	tirnak = function(b)
		ipucu(b, "Tırnakları yeri yarıyor! Çizgilerin arasında dur!")
		local s = {}
		for i = 0, 1 + math.floor(b.faz / 3) do
			table.insert(s, { 0.05 + i * 0.9, function()
				local h = hedefP(b)
				local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
				b.yaw = yaw
				for j = -2, 2 do
					hatT(b, b.p, yaw + j * 0.24, 38, 3, 0.95, 0.8, { up = 8 })
				end
			end })
		end
		run(b, "tirnak", 2 + #s * 0.9, s)
	end,
	goz = function(b)
		ipucu(b, "Gözlerini açtı! Işınlardan kaç!")
		local h = hedefP(b)
		local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
		local d = math.clamp(O.duzUzak(h, b.p), 34, 130)
		run(b, "goz", 5, { { 0.1, function()
			for _, s in if b.faz > 3 then { 1, -1 } else { 1 } do
				isin(b, 1.2, 4, 3, 0.6, function(u)
					return b.p + O.yon(yaw + O.lerp(-1, 1, u) * s) * (d + math.sin(u * 9) * 8)
				end, "#ffc04a", { burn = 1.5, kb = 5 })
			end
		end } })
	end,
	halka = function(b)
		ipucu(b, "Altın halkalar! Üstlerinden zıpla!")
		local s = {}
		for i = 0, 2 + math.floor(b.faz / 3) do
			table.insert(s, { 0.9 + i * 0.7, function()
				S.dalga(b.p, 34 * M, 44, b.D * 0.6, R(b, { up = 7, renk = "#ffc04a" }))
			end })
		end
		run(b, "halka", 1.8 + #s * 0.7, s)
	end,
	mizrak = function(b)
		ipucu(b, "Güneş mızrakları iniyor!")
		local s = {}
		yagdir(b, s, 10 + b.faz * 2, 0.5, 0.13, { md = "mizrak", T = 1.05, r = 2.8, mul = 0.6, yay = 12, renk = "#ffc04a", gor = "isikpat", olc = 6 })
		run(b, "mizrak", 3.8, s)
	end,
	golge = function(b)
		ipucu(b, "Karardı… Arkanda!")
		run(b, "golge", 3, { { 0.5, function()
			b.gizli = true
			b.part:SetAttribute("Gomulu", true)
		end }, { 1, function()
			local h = b.hedef
			local c = hedefP(b)
			if h and S.canli(h) then
				local l = h.hrp.CFrame.LookVector
				c = yerde(h.hrp.Position - V(l.X, 0, l.Z) * 22)
			end
			b.p = c
			b.gizli = false
			b.part:SetAttribute("Gomulu", false)
			local q = hedefP(b)
			b.yaw = O.yaw(q.X - c.X, q.Z - c.Z)
			yayT(b, c, b.yaw, 14, 1.2, 0.85, 1.2, { kb = 14 })
		end } })
	end,
	karagunes = function(b)
		ipucu(b, "KARA GÜNEŞ! Halkanın dışına kaç!", "#ff8a7a")
		run(b, "karagunes", 6, { { 0.02, function()
			cekim(b, 3.6, 34, 10)
			S.fx(b.p, "topla", 27 * M, 3.9, "#ffc04a")
			halka(b, b.p, 27, 4.1, 2, { kb = 26, up = 14, burn = 3 }, "nova")
		end } })
	end,
}
A.alazka = {
	dalis = function(b)
		ipucu(b, "Dalışa geçiyor! Çizgiden yana kaç, ardında kalan ateşe basma!")
		local h = hedefP(b)
		local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
		local uz = O.duzUzak(h, b.p) / M + 22
		b.yaw = yaw
		local o = yerde(b.p)
		run(b, "dalis", 3.2, { { 0.02, function()
			S.fx(o, "telehat", yaw, uz * M, 7 * M, 1.15, KIZIL)
			b.alcak = os.clock() + 2.6
		end }, { 1.15, function()
			atil(b, yaw, uz, 34, 7, 1.15, { kb = 14, up = 9, burn = 2 })
			for i = 1, 7 do
				S.sonra(i * 0.13, function()
					if not b.bitti then
						S.havuz(yerde(o + O.yon(yaw) * uz * M * i / 7.5), 9, 4.5, b.D * 0.22, "ates", R(b, { burn = 2 }))
					end
				end)
			end
		end } })
	end,
	tuy = function(b)
		ipucu(b, "Alev tüyleri yağıyor! Halkalardan çık!")
		local s = {}
		yagdir(b, s, if b.evre > 1 then 20 else 13, 0.7, 0.11, { md = "tuy", T = 1.15, r = 2.9, mul = 0.62, yay = 11, renk = "#ff8a1c", o = { burn = 2 } })
		run(b, "tuy", 3.4, s)
	end,
	nefes = function(b)
		ipucu(b, "Alev püskürtüyor! Süpürdüğü yaydan çık!")
		local h = hedefP(b)
		local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
		local d = math.clamp(O.duzUzak(h, b.p), 27, 120)
		local s = if rnd:NextNumber() < 0.5 then 1 else -1
		run(b, "nefes", 4.6, { { 0.1, function()
			isin(b, 1.1, 4, 3.4, 0.6, function(u)
				return b.p + O.yon(yaw + O.lerp(-0.85, 0.85, u) * s) * (d + math.sin(u * 12) * 8)
			end, "#ff8a1c", { burn = 2 }, true)
		end } })
	end,
	hortum = function(b)
		ipucu(b, "Alev hortumları! Dokunma, aralarından geç!")
		run(b, "hortum", 2.6, { { 1, function()
			local h = hedefP(b)
			local yaw = O.yaw(h.X - b.p.X, h.Z - b.p.Z)
			for i = -1, 1 do
				hortum(b, yerde(b.p + O.yon(yaw + i * 0.8) * 20), yaw + i * 0.4, 7, 10, 3.6, 0.75, "ates", i * 2)
			end
		end } })
	end,
	gunes = function(b)
		ipucu(b, "KÜÇÜK GÜNEŞ! Halkanın dışına kaç!", "#ff8a7a")
		local h = hedefP(b)
		local c = yerde((h + b.p) / 2)
		run(b, "gunes", 5.2, { { 0.02, function()
			S.fx(c, "gunes", 21 * M, 4)
			halka(b, c, 21, 4, 1.8, { kb = 20, up = 13, burn = 3 }, "nova")
		end } })
	end,
	kon = function(b)
		ipucu(b, "Kanatları ağırlaştı! Yere konunca vur!", "#ffe14d")
		b.alcak = os.clock() + 6
		run(b, "kon", 6.4, { { 5.3, function()
			S.fx(b.p, "ofke", 10 * M, "#ff8a1c")
			S.daire(b.p, 10 * M, b.D * 0.5, R(b, { kb = 20, up = 9 }))
		end } })
	end,
}

-- davranış: yakın/uzak listeleri, ikinci evre listeleri, yüksekte durma, yavaşlık
local AKIL: { [string]: any } = {
	buzboynuz = { yak = { "ez", "nefes", "hucum" }, uz = { "hucum", "yagmur", "nefes", "hucum" }, ara = 1.5, yakin = 11, don = 2.6 },
	akrepsah = { yak = { "kiskac", "igne", "kiskac", "gomul" }, uz = { "asit", "gomul", "igne" }, ara = 1.4, yakin = 11, don = 2.6 },
	kozkabuk = { yak = { "ez", "alev", "kabuk", "ez" }, uz = { "baca", "alev", "dalga", "kabuk" }, ara = 1.8, yakin = 13, don = 1.5 },
	vorlun = { yak = { "seri", "seri", "atil", "ulu" }, uz = { "atil", "ulu", "isinlar", "atil" }, ara = 1.1, yakin = 9, don = 4 },
	oburgok = { yak = { "cek", "kol", "tukur", "isin" }, uz = { "isin", "tukur", "yagmur", "cek", "kol" }, ara = 1.6, yakin = 18, don = 1.6, uc = 14 },
	disliay = { yak = { "isir", "cek", "sal", "isir", "dis" }, uz = { "isir", "sal", "yuvar", "dis", "sal", "cagir" }, ara = 1.4, yakin = 16, don = 2.2, uc = 7 },
	volkarth = { yak = { "ez", "kuyruk", "isir", "kuyruk", "nova" }, uz = { "nefes", "diken", "isir", "nefes" }, ara = 2.2, yakin = 17, don = 1.1 },
	mordahan = { yak = { "bic", "hilal", "bic", "tac" }, uz = { "hamle", "hilal", "tac" }, yak2 = { "bic", "hilal", "taht", "bic", "tac", "cagir" }, uz2 = { "hamle", "hilal", "tac", "hamle", "taht" }, ara = 1.7, yakin = 12, don = 2 },
	ulukoru = { yak = { "savur", "ez", "yaprak", "ez" }, uz = { "kok", "firlat", "yaprak" }, yak2 = { "ez", "yaprak", "savur", "kok", "yurek", "ez" }, uz2 = { "kok", "firlat", "yaprak", "kok", "yurek" }, ara = 2, yakin = 13, don = 1.3 },
	zeval = { yak = { "avuc", "tirnak", "halka" }, uz = { "tirnak", "mizrak", "avuc" }, ara = 1.9, yakin = 16, don = 1.6 },
	alazka = { yak = { "dalis", "tuy", "nefes", "kon" }, uz = { "dalis", "tuy", "hortum", "kon", "gunes" }, ara = 1.6, yakin = 14, don = 2.6, uc = 9 },
}
A.disliay = { isir = ayIsir, yuvar = ayYuvar, cek = ayCek, dis = ayDis, sal = function(b)
	SAL[b.ay.sal](b)
end, cagir = function(b)
	run(b, "cagir", 2.4, { { 0.8, function()
		cagirM(b, b.ay.mini, 3, 9)
	end } })
end }

--- hasar çarpanı: savunmasız anlar
local function al(b: B, _: any): number
	local a = b.act
	local k, t = a and a.k, a and a.t or 0
	if b.gizli then
		return 0
	end
	if (b.sersem or 0) > os.clock() then
		return 1.6
	end
	local d = b.def.key
	if d == "kozkabuk" and k == "kabuk" then
		return if t < 4.7 then 0.12 else 1.7
	elseif d == "mordahan" and k == "taht" then
		return 1.6
	elseif d == "ulukoru" and k == "yurek" and t < 4.3 then
		return 2
	elseif d == "volkarth" and k == "isir" and t > 1.5 and t < 4.4 then
		return 1.6
	elseif d == "disliay" and k == "isir" and t > 1.75 and t < 5.2 then
		return 1.6
	elseif d == "alazka" then
		if b.yum then
			return 1
		end
		return if k == "kon" and t > 1 and t < 5.4 then 1.6 else 0.9
	elseif d == "oburgok" then
		return if b.kol > 0 then 0.65 else 1.8
	elseif d == "zeval" and b.el and b.el.t > os.clock() then
		return 1.35
	end
	return 1
end

local function olmez(b: B): boolean
	if b.def.key == "alazka" and not b.dogdu then
		b.dogdu = true
		b.hp = math.floor(b.max * 0.14)
		b.part:SetAttribute("Can", b.hp)
		b.part:SetAttribute("Yumurta", true)
		b.yum = true
		b.p = yerde(b.p)
		ipucu(b, "Kor yumurtası! Zaman bitmeden kır, yoksa küllerinden doğar!", "#ffe14d")
		run(b, "yumurta", 13, { { 12.8, function()
			b.yum = false
			b.evre = 2
			b.hp = math.floor(b.max * 0.45)
			b.part:SetAttribute("Can", b.hp)
			b.part:SetAttribute("Yumurta", false)
			S.fx(b.p, "nova", 18 * M, "#ffb02e")
			S.daire(b.p, 14 * M, b.D * 0.9, R(b, { kb = 20, up = 11, burn = 3 }))
			ipucu(b, "Alazka küllerinden doğdu!", b.def.col)
		end } })
		return true
	end
	return false
end

local function oldu(b: B)
	b.bitti = true
	Y.eylem(b, "ol", 4.5)
	S.fx(b.p, "devoldu", b.def.key, b.def.col, b.h)
	S.fx(b.p, "ses", "kukre", 1.4, 0.6)
	local l = {}
	for oy, dm in b.katki do
		if S.oyuncular[oy.p] and dm > b.max * 0.01 and oy.hrp and (oy.hrp.Position - b.p).Magnitude < 420 then
			table.insert(l, oy)
		end
	end
	local gan = table.clone(b.def.loot)
	if b.ay and b.ay.ganimet then
		table.insert(gan, b.ay.ganimet)
	end
	S.sonra(2.2, function()
		S.ganimet(b.p + V(0, 3, 0), gan, l)
	end)
	for _, oy in l do
		local ilk = not oy.c.bosses[b.def.key]
		S.xp(oy, b.def.xp * b.kat * (if ilk then 1.25 else 1))
		oy.c.bosses[b.def.key] = (oy.c.bosses[b.def.key] or 0) + 1
		S.gorevIlerlet(oy, "boss", b.def.key, 1)
		if b.ay then
			local a = if b.ay.key == "" then "dis" else b.ay.key
			if not oy.c.moons[a] then
				oy.c.moons[a] = true
				S.gorevIlerlet(oy, "ay", a, 1)
			end
		end
		S.yolla(oy, "zafer", b.ad, if b.ay then b.ay.title else b.def.title, b.def.col)
		oy.kirli = true
	end
	S.oldu("devoldu", b, l)
	S.sonra(5.2, function()
		Y.sil(b)
	end)
end

--- dev doğurur
function X.dogur(k: string, p: Vector3, lv: number?, ay: any?): B
	local d = Devler[k]
	local def = table.clone(d)
	local l = lv or d.lv
	local oylar = #S.hedefler(p, 420)
	local f = math.max(0.12, (l / d.lv) ^ 1.55)
	if ay then
		def.name, def.title, def.col, def.intro, def.tip = ay.ad, ay.title, ay.col, ay.intro, ay.tip
	end
	local can = math.floor(d.hp * f * (1 + 0.65 * math.max(0, oylar - 1)))
	local c = V(p.X, Arazi.zemin(p.X, p.Y + 10, p.Z), p.Z)
	local b = Y.canli(def.name, k, c, d.r * M, d.h * M, can, l)
	b.boss, b.def, b.ay, b.evre, b.faz = true, def, ay, 1, 1
	b.D = d.dmg * math.max(0.35, l / d.lv)
	b.kat = f
	b.ev, b.akil = c, AKIL[k]
	b.cdT = os.clock() + 4.4
	b.kol, b.kolHp = 4, can * 0.05
	b.al, b.olmez, b.olum = al, olmez, oldu
	b.uc = b.akil.uc and b.akil.uc * M or 0
	b.part:SetAttribute("Dev", true)
	b.part:SetAttribute("Baslik", def.title)
	b.part:SetAttribute("Renk", def.col)
	b.part:SetAttribute("Muzik", d.music)
	b.part:SetAttribute("Evre", 1)
	if ay then
		b.part:SetAttribute("Ay", ay.md)
	end
	b.part.Parent = KOK
	Y.eylem(b, "giris", 4)
	for _, oy in S.hedefler(c, 520) do
		S.yolla(oy, "devgeldi", def.name, def.title, def.intro, def.tip, def.col, b.id)
	end
	S.fx(c, "devdogdu", k, def.col, d.h * M)
	b.vuruldu = function(e, h, _)
		if k == "oburgok" and e.kol > 0 then
			e.kolHp -= h
			if e.kolHp <= 0 then
				e.kol -= 1
				e.kolHp = e.max * 0.05
				e.part:SetAttribute("Kol", e.kol)
				ipucu(e, if e.kol > 0 then `Çapa kolu kırıldı! Kalan: {e.kol}` else "Bütün kollar kırıldı! Oburgök düşüyor, yüklen!", "#ffe14d")
				if e.kol == 0 then
					e.alcak = os.clock() + 9
					sersemlet(e, 9)
					S.sonra(9, function()
						if not e.oldu then
							e.kol = 4
							e.part:SetAttribute("Kol", 4)
						end
					end)
				end
			end
		elseif k == "zeval" and e.el and e.el.t > os.clock() then
			e.el.hp -= h
			if e.el.hp <= 0 then
				e.el = nil
				sersemlet(e, 5, "Diz çöktü! Kara güneşi açığa çıktı, vur!")
			end
		elseif e.toren and e.toren - e.hp > e.max * 0.05 then
			e.toren = nil
			sersemlet(e, 4, "Töreni bozdun! Şimdi vur!")
		end
	end
	return b
end

-- ── düşünme ──
function X.dusun(b: B, dt: number)
	local g = os.clock()
	if (b.dusT or 0) > g then
		return
	end
	b.dusDt = (b.dusDt or 0) + dt
	if b.dusDt < 0.03 then
		return
	end
	dt = b.dusDt
	b.dusDt = 0
	local ok, h = pcall(X.dusun2, b, dt, g)
	if not ok then
		warn("[dev] " .. b.tur .. ": " .. tostring(h))
		b.act = nil
		b.cdT = g + 1
	end
end
function X.dusun2(b: B, dt: number, g: number)
	local ak = b.akil
	-- hedef
	if (b.araT or 0) < g then
		b.araT = g + 0.7
		local en, puan = nil, -1e9
		for _, oy in S.hedefler(b.p, 95 * M) do
			if not S.etkin(oy, "hide") and O.duzUzak(oy.hrp.Position, b.ev) < 100 * M then
				local q = -O.duzUzak(oy.hrp.Position, b.p) + (b.katki[oy] or 0) / b.max * 120
				if q > puan then
					en, puan = oy, q
				end
			end
		end
		b.hedef = en
		if en then
			b.bosT = g
		elseif g - (b.bosT or g) > 45 then -- kimse kalmadı: çekilir
			b.bitti = true
			b.oldu = true
			Y.eylem(b, "ol", 3)
			S.sonra(3, function()
				Y.sil(b)
			end)
			return
		end
	end
	-- süreli yara
	for _, k in { "yan", "zehir" } do
		local y = b[k]
		if y then
			if y.t < g then
				b[k] = nil
			elseif (y.s or 0) < g then
				y.s = g + 0.5
				S.canliVur(b, y.d, { oy = y.oy, sessiz = true, renk = if k == "yan" then "#ff9a4a" else "#a8ff4a" })
				if b.oldu then
					return
				end
			end
		end
	end
	-- evreler
	local oran = b.hp / b.max
	if b.def.key == "zeval" or b.def.key == "oburgok" then
		local n = if b.def.key == "zeval" then 7 else 5
		local f = math.clamp(math.floor((1 - oran) * n) + 1, 1, n)
		if f > b.faz and not b.act then
			b.faz = f
			b.evre = if f > n / 2 then 2 else 1
			b.part:SetAttribute("Evre", f)
			ofke(b, 2.6, if b.def.key == "zeval" then `{f}. göz açıldı!` else `Oburgök büyüyor! {f}. evre`)
			return
		end
	elseif b.evre == 1 and oran < 0.5 and not b.act and not b.dogdu then
		b.evre = 2
		b.part:SetAttribute("Evre", 2)
		ofke(b, 2.8, `{b.ad} öfkelendi!`)
		return
	end
	-- uçuş (sıçrama) yolu
	local a = b.act
	if a then
		a.t += dt
		while a.s[a.i] and a.t >= a.s[a.i][1] do
			a.i += 1
			a.s[a.i - 1][2]()
			if b.act ~= a then
				return
			end
		end
		local u = b.ucus
		if u then
			if a.t > u.t1 then
				b.p = V(u.b.X, u.b.Y, u.b.Z)
				b.ucus = nil
			elseif a.t > u.t0 then
				local k = (a.t - u.t0) / (u.t1 - u.t0)
				b.p = u.a:Lerp(u.b, k) + V(0, 4 * u.y * k * (1 - k), 0)
				return
			end
		end
		if a.t >= a.sure then
			b.act = nil
			b.cdT = g + ak.ara * (if b.evre > 1 then 0.72 else 1) * rnd:NextNumber(0.8, 1.25)
			b.toren = nil
			Y.eylem(b, "dur", 0)
		end
	end
	local yer = Arazi.zemin(b.p.X, if b.uc > 0 then b.p.Y - 2 else b.p.Y + 6, b.p.Z)
	local yk = if b.uc > 0 and (b.alcak or 0) < g and (b.sersem or 0) < g and not b.yum and not (a and (a.k == "isir" or a.k == "yuvar")) then b.uc + math.sin(g * 1.3) * 2 else 0
	if a and a.k == "isir" and b.tur == "disliay" then
		yk = if a.t < 1.3 then b.uc + 14 else -3
	end
	if not b.ucus then
		b.p = V(b.p.X, b.p.Y + math.clamp(yer + yk - b.p.Y, -60 * dt, 34 * dt), b.p.Z)
	end
	if b.v.Magnitude > 1 then
		local n = b.p + b.v * dt
		b.p = V(n.X, b.p.Y, n.Z)
		b.v *= math.max(0, 1 - 5 * dt)
	end
	if (b.sersem or 0) > g or b.gizli or b.yum then
		return
	end
	local oy = b.hedef
	if not oy or not S.canli(oy) then
		local dx, dz = b.ev.X - b.p.X, b.ev.Z - b.p.Z
		local u = math.sqrt(dx * dx + dz * dz)
		if u > 12 and not a then
			b.yaw += math.clamp(O.acifark(O.yaw(dx, dz), b.yaw), -2 * dt, 2 * dt)
			b.p += V(dx / u, 0, dz / u) * b.def.spd * M * dt
		elseif not a and b.hp < b.max and g - (b.vurT or 0) > 12 then
			b.hp = math.min(b.max, b.hp + b.max * 0.02 * dt)
			b.part:SetAttribute("Can", math.floor(b.hp))
		end
		return
	end
	local hp = oy.hrp.Position
	local dx, dz = hp.X - b.p.X, hp.Z - b.p.Z
	local u = math.max(0.1, math.sqrt(dx * dx + dz * dz))
	if a then
		if a.k == "alev" or a.k == "kon" or a.k == "yurek" or a.k == "taht" or b.atil then
			return
		end
		if a.t < 0.5 then
			b.yaw += math.clamp(O.acifark(O.yaw(dx, dz), b.yaw), -ak.don * dt, ak.don * dt)
		end
		return
	end
	b.yaw += math.clamp(O.acifark(O.yaw(dx, dz), b.yaw), -ak.don * dt, ak.don * dt)
	local yakinM = ak.yakin * M
	if u > b.r + 5 and u > yakinM * 0.62 and O.duzUzak(b.p, b.ev) < 78 * M then
		local hz = b.def.spd * M * (if (b.hizT or 0) > g then 1.6 else 1) * (if b.evre > 1 then 1.15 else 1) * (if (b.yavas or 0) > g then 0.8 else 1)
		local n = b.p + V(dx / u, 0, dz / u) * hz * dt
		local yo = Arazi.zemin(n.X, b.p.Y + 8, n.Z)
		if b.uc > 0 or yo - b.p.Y < 9 then
			b.p = V(n.X, b.p.Y, n.Z)
			b.part:SetAttribute("Yuru", true)
		end
	else
		b.part:SetAttribute("Yuru", false)
	end
	if g > b.cdT and math.abs(O.acifark(O.yaw(dx, dz), b.yaw)) < 0.7 then
		local yk2 = u < yakinM + b.r * 0.4
		local l = if b.evre > 1 and ak.yak2 then (if yk2 then ak.yak2 else ak.uz2) else (if yk2 then ak.yak else ak.uz)
		if b.def.key == "zeval" then
			l = table.clone(l)
			for i, k in { "goz", "halka", "golge", "mizrak", "karagunes" } do
				if b.faz > i then
					table.insert(l, k)
				end
			end
		end
		local k = l[rnd:NextInteger(1, #l)]
		if k == b.sonK and #l > 1 then
			k = l[rnd:NextInteger(1, #l)]
		end
		b.sonK = k
		b.yaw = O.yaw(dx, dz)
		A[b.def.key][k](b)
	end
end
X.A = A
X.sersemlet = sersemlet

-- ── çağırma ──
function X.yakinDev(p: Vector3, r: number): boolean
	for _, e in S.canlilar do
		if e.boss and not e.oldu and (e.p - p).Magnitude < r then
			return true
		end
	end
	return false
end
function X.cagir(oy: any, item: string, _: string?): boolean
	local e = Esyalar[item]
	local k = e and e.boss
	local d = k and Devler[k]
	if not d or not S.canli(oy) then
		return false
	end
	local p = oy.hrp.Position
	local yer
	if d.acik or k == "disliay" then
		if D.koyde(p.X, p.Z, 60) then
			S.soyle(oy, "Köyün içinde olmaz! Açık araziye çık", "#ff9a7a")
			return false
		end
		local l = oy.hrp.CFrame.LookVector
		yer = p + V(l.X, 0, l.Z).Unit * 70
		if D.koyde(yer.X, yer.Z, 60) or D.yukseklik(yer.X, yer.Z) < 1 then
			yer = p
		end
	else
		local s = D.yer[d.site]
		if O.duzUzak(p, V(s.x, 0, s.z)) > s.r + 20 then
			S.soyle(oy, `Bu çağrı {s.ad} sunağında kullanılır`, "#ffb36a")
			return false
		end
		yer = V(s.x, s.y + 2, s.z)
	end
	if X.yakinDev(yer, 420) then
		S.soyle(oy, "Yakında zaten bir dev var!", "#ff9a7a")
		return false
	end
	local ay
	if k == "disliay" then
		local gun, f = H.gun(S.zaman())
		if not H.geceMi(f) and not S.eglence then
			S.soyle(oy, "Ay henüz doğmadı. Gece olunca çağır", "#ffb36a")
			return false
		end
		ay = H.ay(gun)
	end
	if not S.eglence and not K.al(oy.c, item, 1) then
		return false
	end
	oy.kirli = true
	X.dogur(k, yer, nil, ay)
	return true
end
--- sunağa dokunma: çantadaki uygun çağrıyı kullanır
function X.sunak(oy: any, yer: string)
	local ad = {}
	for item, e in Esyalar do
		if e.type == "call" then
			local d = Devler[e.boss]
			if d.site == yer and not d.acik and e.boss ~= "disliay" then
				if K.say(oy.c, item) > 0 or S.eglence then
					X.cagir(oy, item, yer)
					return
				end
				table.insert(ad, e.name)
			end
		end
	end
	S.soyle(oy, `Çağrı gerekli: {table.concat(ad, ", ")} (Üretim → Simya/Efsane)`, "#ffb36a")
end
X.Aylar = Aylar
X.Yapilar = Yapilar
X.ARENA = {} :: { [string]: string }
for k, d in Devler do
	if d.site and not d.acik and k ~= "disliay" then
		X.ARENA[k] = d.site
	end
end
return X
