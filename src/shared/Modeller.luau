--!strict
-- Yaratık, dev, ay, tren, roket ve yavru ejder modelleri: kemik + parça tarifleri
-- Birim: Roblox birimi. Önü -Z, ayak tabanı y=0.
local M = Enum.Material
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local X = {}
type Kur = any
local T = {}
T.__index = T

local function R(h: string): Color3
	return Color3.fromHex(h)
end
local KEMIK, KEMIKK = R("#e9e0cc"), R("#b8a888")
local SIYAH = R("#1c1a24")

local function yeni(anim: string): Kur
	return setmetatable({ anim = anim, kem = {}, no = {}, par = {}, isik = {} }, T) :: any
end
--- kemik: ad, bağlı olduğu kemik, ona göre yeri
function T.k(b: Kur, ad: string, ust: string?, x: number, y: number, z: number)
	table.insert(b.kem, { ad = ad, ust = if ust then b.no[ust] else 0, c = C(x, y, z) })
	b.no[ad] = #b.kem
end
local function ekle(b: Kur, kem: string, tur: string, boy: Vector3, cf: CFrame, renk: Color3, mal: Enum.Material?): any
	local n = b.no[kem]
	assert(n, "kemik yok: " .. kem)
	local p = { k = n, t = tur, b = boy, c = cf, r = renk, m = mal or M.SmoothPlastic }
	table.insert(b.par, p)
	return p
end
--- kutu
function T.b(b: Kur, k: string, sx: number, sy: number, sz: number, x: number, y: number, z: number, renk: Color3, mal: Enum.Material?, rx: number?, ry: number?, rz: number?): any
	return ekle(b, k, "k", V(sx, sy, sz), C(x, y, z) * A(rx or 0, ry or 0, rz or 0), renk, mal)
end
--- elipsoit
function T.y(b: Kur, k: string, sx: number, sy: number, sz: number, x: number, y: number, z: number, renk: Color3, mal: Enum.Material?, rx: number?, ry: number?, rz: number?): any
	return ekle(b, k, "y", V(sx, sy, sz), C(x, y, z) * A(rx or 0, ry or 0, rz or 0), renk, mal)
end
--- iki nokta arası silindir
function T.s(b: Kur, k: string, p: Vector3, q: Vector3, cap: number, renk: Color3, mal: Enum.Material?): any
	local d = q - p
	return ekle(b, k, "s", V(d.Magnitude, cap, cap), CFrame.lookAt((p + q) / 2, q, if math.abs(d.Unit.Y) > 0.98 then V(1, 0, 0) else V(0, 1, 0)) * A(0, math.pi / 2, 0), renk, mal)
end
--- sivri diken: p'den yöne uzanan iki köşe kaması
function T.d(b: Kur, k: string, p: Vector3, yon: Vector3, uz: number, kal: number, renk: Color3, mal: Enum.Material?, en: number?)
	local c = CFrame.lookAt(p, p + yon, if math.abs(yon.Unit.Y) > 0.98 then V(0, 0, 1) else V(0, 1, 0)) * A(-math.pi / 2, 0, 0) -- +Y uca bakar
	local e = en or kal
	ekle(b, k, "w", V(e / 2, uz, kal), c * C(-e / 4, uz / 2, 0), renk, mal)
	ekle(b, k, "w", V(kal, uz, e / 2), c * C(e / 4, uz / 2, 0) * A(0, math.pi / 2, 0), renk, mal)
end
--- kıvrık boynuz / dal / dokunaç
function T.e(b: Kur, k: string, p0: Vector3, p1: Vector3, p2: Vector3, n: number, r0: number, r1: number, renk: Color3, mal: Enum.Material?, uc: Color3?)
	local function f(t: number): Vector3
		return p0:Lerp(p1, t):Lerp(p1:Lerp(p2, t), t)
	end
	for i = 1, n do
		local a, c = f((i - 1) / n), f(i / n)
		local kal = r0 + (r1 - r0) * (i - 0.5) / n
		T.s(b, k, a - (c - a) * 0.08, c + (c - a) * 0.08, kal, if uc and i == n then uc else renk, if uc and i == n then M.Neon else mal)
	end
end
function T.isikla(b: Kur, k: string, x: number, y: number, z: number, renk: Color3, menzil: number, guc: number)
	table.insert(b.isik, { k = b.no[k], c = C(x, y, z), r = renk, m = menzil, g = guc })
end
local function cift(f: (number) -> ())
	f(-1)
	f(1)
end
X.T, X.yeni = T, yeni

local Y: { [string]: () -> Kur } = {}
X.tarif = Y

-- ══════════ yaratıklar ══════════
--- iki ayaklı gövde iskeleti
local function insan(anim: string, boy: number): Kur
	local b = yeni(anim)
	local s = boy / 5.4
	b:k("kalca", nil, 0, 2.5 * s, 0)
	b:k("govde", "kalca", 0, 0.2 * s, 0)
	b:k("bas", "govde", 0, 1.75 * s, 0)
	cift(function(q)
		local a = if q < 0 then "sol" else "sag"
		b:k(a .. "kol", "govde", q * 1.12 * s, 1.45 * s, 0)
		b:k(a .. "dirsek", a .. "kol", 0, -0.95 * s, 0)
		b:k(a .. "but", "kalca", q * 0.45 * s, 0, 0)
		b:k(a .. "diz", a .. "but", 0, -1.2 * s, 0)
	end)
	b.boy = s
	return b
end
local function curuk(ten: Color3, ten2: Color3, bez: Color3, pant: Color3, goz: Color3, tur: number): Kur
	local b = insan("curuk", 5.4)
	b:b("govde", 1.7, 1.7, 0.95, 0, 0.8, 0, bez, M.Fabric)
	b:b("govde", 0.7, 0.8, 0.2, 0.3, 0.7, -0.42, ten2, M.SmoothPlastic)
	for i = 0, 2 do
		b:b("govde", 0.62, 0.12, 0.1, 0.3, 0.45 + i * 0.25, -0.53, KEMIK)
	end
	b:b("kalca", 1.6, 0.55, 0.9, 0, 0, 0, pant, M.Fabric)
	b:b("bas", 1.25, 1.2, 1.2, 0, 0.6, 0, ten)
	b:b("bas", 1.05, 0.34, 0.5, 0, 0.1, -0.52, ten2)
	b:b("bas", 0.95, 0.12, 0.1, 0, 0.3, -0.74, KEMIK)
	b:b("bas", 0.34, 0.24, 0.1, -0.3, 0.72, -0.6, goz, M.Neon)
	b:b("bas", 0.24, 0.2, 0.1, 0.32, 0.7, -0.6, goz, M.Neon)
	b:b("bas", 1.3, 0.3, 1.25, 0, 1.12, 0.05, ten2, M.Grass)
	b:b("bas", 0.4, 0.42, 0.3, 0.5, 0.95, 0.35, R("#c86a78"))
	cift(function(q)
		local a = if q < 0 then "sol" else "sag"
		b:b(a .. "kol", 0.62, 1.05, 0.62, 0, -0.42, 0, if q < 0 then bez else ten, if q < 0 then M.Fabric else nil)
		b:b(a .. "dirsek", 0.54, 1, 0.54, 0, -0.42, 0, ten)
		b:b(a .. "dirsek", 0.6, 0.3, 0.6, 0, -1, -0.06, ten2)
		for i = -1, 1 do
			b:b(a .. "dirsek", 0.12, 0.34, 0.12, i * 0.2, -1.25, -0.1, KEMIKK)
		end
		b:b(a .. "but", 0.72, 1.3, 0.76, 0, -0.55, 0, pant, M.Fabric)
		b:b(a .. "diz", 0.62, 1.1, 0.64, 0, -0.5, 0, if q > 0 then ten else pant)
		b:b(a .. "diz", 0.7, 0.28, 1, 0, -1.15, -0.15, ten2)
	end)
	if tur == 1 then -- sargı
		for i = 0, 4 do
			b:b("govde", 1.78, 0.2, 1.03, 0, 0.1 + i * 0.36, 0, if i % 2 == 0 then R("#f2e6c4") else R("#cdb98c"), M.Fabric, 0, 0, (i % 2 - 0.5) * 0.14)
		end
		b:b("bas", 1.33, 0.26, 1.28, 0, 0.94, 0, R("#f2e6c4"), M.Fabric, 0, 0, 0.1)
		b:b("bas", 1.33, 0.22, 1.28, 0, 0.36, 0, R("#cdb98c"), M.Fabric, 0, 0, -0.08)
		b:b("bas", 0.3, 0.5, 0.2, 0, 1.3, -0.5, R("#e8b04a"), M.Metal)
	elseif tur == 2 then -- buz
		for i = 0, 5 do
			b:d("bas", V(-0.5 + i * 0.2, 1.1, 0.1), V((i - 2.5) * 0.2, 1, 0.2), 0.6 + (i % 2) * 0.4, 0.24, R("#d6f6ff"), M.Ice)
		end
		cift(function(q)
			b:d("govde", V(q * 0.95, 1.5, 0), V(q * 0.7, 1, 0), 0.9, 0.36, R("#bdefff"), M.Ice)
		end)
	end
	return b
end
Y.curuk = function()
	return curuk(R("#8fb84a"), R("#5f8436"), R("#6a5a48"), R("#3f4a63"), R("#ffe14a"), 0)
end
Y.kumsarik = function()
	return curuk(R("#d8c394"), R("#a08a5c"), R("#e6d8ae"), R("#c4ae7c"), R("#3dffe0"), 1)
end
Y.ayazcuruk = function()
	return curuk(R("#9fd4e8"), R("#5b9cc0"), R("#40607c"), R("#2c4058"), R("#e8fdff"), 2)
end
local function agci(govde: Color3, leke: Color3, goz: Color3, tur: number): Kur
	local b = yeni("agci")
	b:k("govde", nil, 0, 1.7, 0)
	b:k("bas", "govde", 0, 0, -1)
	b:k("karin", "govde", 0, 0.1, 0.9)
	b:y("govde", 1.7, 1.1, 1.9, 0, 0, 0, govde)
	b:y("bas", 1.3, 1, 1.2, 0, 0, -0.45, govde)
	b:y("karin", 2.5, 1.9, 2.9, 0, 0.35, 1.2, govde)
	b:y("karin", 1.5, 0.7, 1.9, 0, 1.05, 1.25, leke, M.Neon)
	b:y("karin", 0.7, 0.5, 0.7, 0, 0.55, 2.5, leke, M.Neon)
	for i = 0, 1 do
		cift(function(q)
			b:y("bas", 0.34 - i * 0.1, 0.34 - i * 0.1, 0.24, q * (0.2 + i * 0.24), 0.2 + i * 0.16, -1 + i * 0.12, goz, M.Neon)
		end)
	end
	cift(function(q)
		b:d("bas", V(q * 0.26, -0.3, -0.9), V(-q * 0.15, -1, -0.35), 0.62, 0.2, KEMIK)
		for i = 0, 3 do
			local ad = (if q < 0 then "l" else "r") .. i
			local a = -0.75 + i * 0.5
			local yn = V(q * math.cos(a), 0, math.sin(a))
			b:k(ad, "govde", q * 0.7, 0, -0.55 + i * 0.36)
			b:s(ad, V(0, 0, 0), yn * 1.7 + V(0, 1, 0), 0.32, govde)
			b:s(ad, yn * 1.65 + V(0, 1, 0), yn * 3 + V(0, -1.65, 0), 0.24, if tur > 0 then leke else SIYAH)
			b:y(ad, 0.44, 0.44, 0.44, yn.X * 1.68, 1, yn.Z * 1.68, leke)
		end
	end)
	if tur == 2 then
		for i = 0, 4 do
			b:d("karin", V((i - 2) * 0.35, 1, 0.9 + (i % 2) * 0.6), V((i - 2) * 0.2, 1, 0.3), 1 + (i % 2) * 0.4, 0.34, R("#d6f6ff"), M.Ice)
		end
	elseif tur == 1 then
		for i = 0, 2 do
			b:b("karin", 1.9 - i * 0.3, 0.16, 0.24, 0, 1.12 + i * 0.06, 0.6 + i * 0.6, R("#e8b04a"), M.Metal)
		end
	end
	return b
end
Y.agci = function()
	return agci(R("#2a2030"), R("#ff3b5c"), R("#ff5a7a"), 0)
end
Y.kumagci = function()
	return agci(R("#c09050"), R("#2fe8d4"), R("#3dffe0"), 1)
end
Y.buzagci = function()
	return agci(R("#48708e"), R("#8fe4ff"), R("#e0faff"), 2)
end
Y.kemikokcu = function()
	local b = insan("okcu", 5.5)
	local mor = R("#7a46b8")
	b:s("govde", V(0, -0.1, 0), V(0, 1.8, 0), 0.32, KEMIK)
	for i = 0, 3 do
		b:b("govde", 1.45 - i * 0.12, 0.17, 0.85, 0, 1.5 - i * 0.36, -0.02, if i % 2 == 0 then KEMIK else KEMIKK)
	end
	b:b("kalca", 1.1, 0.34, 0.6, 0, 0, 0, KEMIKK)
	b:b("kalca", 0.8, 1.1, 0.12, 0, -0.6, -0.34, mor, M.Fabric)
	b:b("bas", 1.12, 0.95, 1.1, 0, 0.72, 0, KEMIK)
	b:b("bas", 0.72, 0.36, 0.8, 0, 0.16, -0.08, KEMIKK)
	cift(function(q)
		b:b("bas", 0.3, 0.32, 0.1, q * 0.27, 0.68, -0.54, SIYAH)
		b:b("bas", 0.15, 0.17, 0.06, q * 0.27, 0.68, -0.6, R("#c98aff"), M.Neon)
	end)
	b:b("bas", 1.3, 0.62, 1.34, 0, 1.12, 0.1, mor, M.Fabric)
	b:b("bas", 1.24, 1.1, 0.24, 0, 0.6, 0.62, mor, M.Fabric)
	b:b("govde", 1.7, 0.4, 1.1, 0, 1.72, 0.05, mor, M.Fabric)
	b:s("govde", V(0.5, 0.2, 0.6), V(-0.3, 1.9, 0.7), 0.5, R("#5a3a28"), M.Wood)
	cift(function(q)
		local a = if q < 0 then "sol" else "sag"
		b:s(a .. "kol", V(0, 0.1, 0), V(0, -0.95, 0), 0.26, KEMIK)
		b:s(a .. "dirsek", V(0, 0, 0), V(0, -1, 0), 0.22, KEMIKK)
		b:b(a .. "dirsek", 0.32, 0.32, 0.32, 0, -1.05, 0, KEMIK)
		b:s(a .. "but", V(0, 0, 0), V(0, -1.2, 0), 0.3, KEMIK)
		b:s(a .. "diz", V(0, 0, 0), V(0, -1.2, 0), 0.26, KEMIKK)
		b:b(a .. "diz", 0.42, 0.2, 0.86, 0, -1.22, -0.18, KEMIK)
	end)
	b:e("soldirsek", V(0, 0.65, -0.1), V(0, 0.2, -1.1), V(0, -1, -0.7), 3, 0.2, 0.2, R("#6a3f22"), M.Wood)
	b:e("soldirsek", V(0, -1, -0.7), V(0, -2.3, -1.1), V(0, -2.8, -0.1), 3, 0.2, 0.2, R("#6a3f22"), M.Wood)
	b:s("soldirsek", V(0, 0.65, -0.1), V(0, -2.8, -0.1), 0.05, R("#d8c8ff"), M.Neon)
	return b
end
Y.fitil = function()
	local b = yeni("fitil")
	b:k("govde", nil, 0, 1.9, 0)
	b:y("govde", 2.9, 3, 2.9, 0, 0.3, 0, R("#3a3240"))
	b:b("govde", 1.1, 0.4, 1.1, 0, 1.85, 0, R("#8a7a60"), M.Metal)
	b:e("govde", V(0, 2, 0), V(0.1, 2.9, 0), V(0.7, 3.1, 0.1), 3, 0.2, 0.14, R("#d8c49a"), M.Fabric, R("#ffb02e"))
	cift(function(q)
		b:b("govde", 0.52, 0.62, 0.2, q * 0.5, 0.62, -1.34, R("#ffb02e"), M.Neon, 0, 0, q * 0.25)
		b:k(if q < 0 then "sol" else "sag", "govde", q * 0.7, -1, 0)
		b:b(if q < 0 then "sol" else "sag", 0.62, 0.9, 0.7, 0, -0.42, 0, R("#6a4a34"), M.Fabric)
		b:b(if q < 0 then "sol" else "sag", 0.74, 0.3, 1, 0, -0.78, -0.16, R("#4a3224"))
	end)
	for i = 0, 4 do
		b:b("govde", 0.26, 0.34, 0.16, -0.52 + i * 0.26, -0.1 - (if i % 4 == 0 then -0.1 else 0), -1.4, R("#ffe9c0"))
	end
	for i = 0, 5 do
		local a = i / 6 * 6.28
		b:b("govde", 0.16, 1.1, 0.16, math.cos(a) * 1.32, 0.3, math.sin(a) * 1.32, R("#ff6a1c"), M.Neon, 0, -a, 0.2)
	end
	b:isikla("govde", 0, 3, 0, R("#ff8a2a"), 14, 1.4)
	return b
end
Y.kandil = function()
	local b = yeni("kandil")
	local ruh, ruh2 = R("#8affe0"), R("#2fb89a")
	b:k("govde", nil, 0, 3.4, 0)
	b:k("bas", "govde", 0, 1.2, 0)
	b:k("kol", "govde", 1.1, 0.7, -0.3)
	b:k("kol2", "govde", -1.1, 0.7, -0.3)
	b:k("fener", "kol", 0.2, -0.4, -1.3)
	local g = b:y("govde", 2, 2.5, 1.7, 0, 0.3, 0, ruh2, M.Neon)
	g.say = 0.35
	for i = 0, 5 do
		local a = i / 6 * 6.28
		b:k("etek" .. i, "govde", math.cos(a) * 0.62, -0.7, math.sin(a) * 0.55)
		b:d("etek" .. i, V(0, 0.2, 0), V(math.cos(a) * 0.2, -1, math.sin(a) * 0.2), 1.8 + (i % 2) * 0.6, 0.6, ruh2, M.Neon)
	end
	b:y("bas", 1.5, 1.6, 1.5, 0, 0.35, 0, R("#1c3a40"), M.Fabric)
	b:y("bas", 1.12, 1.15, 0.7, 0, 0.3, -0.55, ruh, M.Neon)
	cift(function(q)
		b:y("bas", 0.28, 0.42, 0.2, q * 0.24, 0.4, -0.88, R("#06281f"))
	end)
	b:y("bas", 0.3, 0.44, 0.2, 0, -0.02, -0.86, R("#06281f"))
	b:s("kol", V(0, 0, 0), V(0.2, -0.3, -1.3), 0.4, R("#1c3a40"), M.Fabric)
	b:s("kol2", V(0, 0, 0), V(-0.3, -0.9, -0.5), 0.4, R("#1c3a40"), M.Fabric)
	b:s("fener", V(0, 0, 0), V(0, -0.5, 0), 0.08, R("#8a7a4a"), M.Metal)
	b:b("fener", 0.8, 0.16, 0.8, 0, -0.55, 0, R("#8a6a2a"), M.Metal)
	b:b("fener", 0.56, 0.9, 0.56, 0, -1.05, 0, R("#ffe58a"), M.Neon)
	b:b("fener", 0.8, 0.16, 0.8, 0, -1.55, 0, R("#8a6a2a"), M.Metal)
	b:isikla("fener", 0, -1, 0, R("#8affe0"), 22, 1.6)
	return b
end
Y.ifrit = function()
	local b = yeni("ifrit")
	local tas, kor = R("#4a2420"), R("#ff8a2a")
	b:k("govde", nil, 0, 2.4, 0)
	b:k("bas", "govde", 0, 1, 0)
	b:y("govde", 1.7, 1.7, 1.3, 0, 0.1, 0, tas, M.Basalt)
	b:b("govde", 0.5, 0.9, 0.3, 0, 0.1, -0.6, kor, M.Neon)
	for i = 0, 3 do
		b:y("govde", 1.3 - i * 0.28, 0.5, 1.1 - i * 0.24, math.sin(i) * 0.12, -0.8 - i * 0.4, 0, if i % 2 == 0 then kor else R("#ffc24a"), M.Neon)
	end
	b:b("bas", 1.05, 0.95, 1, 0, 0.35, 0, tas, M.Basalt)
	b:b("bas", 0.8, 0.2, 0.1, 0, 0.1, -0.54, R("#ffe07a"), M.Neon)
	cift(function(q)
		b:b("bas", 0.28, 0.18, 0.1, q * 0.26, 0.5, -0.54, R("#fff2b0"), M.Neon, 0, 0, q * 0.35)
		b:e("bas", V(q * 0.45, 0.6, 0), V(q * 1.1, 0.8, 0), V(q * 0.95, 1.6, -0.1), 3, 0.34, 0.12, R("#2c1a1c"), M.Basalt, kor)
		local a = if q < 0 then "sol" else "sag"
		b:k(a, "govde", q * 1.05, 0.5, 0)
		b:y(a, 0.62, 0.62, 0.62, 0, 0, 0, tas, M.Basalt)
		b:b(a, 0.4, 1, 0.4, q * 0.2, -0.6, -0.1, kor, M.Neon)
		b:b(a, 0.62, 0.62, 0.62, q * 0.3, -1.2, -0.15, tas, M.Basalt)
	end)
	b:d("bas", V(0, 0.8, 0.1), V(0, 1, 0.3), 1.1, 0.5, R("#ffc24a"), M.Neon)
	b:isikla("govde", 0, 0, 0, kor, 18, 1.8)
	return b
end
Y.bekci = function()
	local b = insan("bekci", 8.7)
	local s1, s2, isik = R("#8a8478"), R("#6a665e"), R("#ffb347")
	b:b("govde", 3.9, 3, 2.6, 0, 1.6, 0, s1, M.Slate)
	b:b("govde", 3, 1.2, 2.2, 0, -0.1, 0, s2, M.Slate)
	b:b("govde", 1, 1.4, 0.3, 0, 1.6, -1.3, isik, M.Neon)
	b:b("govde", 2.2, 0.3, 0.2, 0, 2.6, -1.32, isik, M.Neon)
	b:b("govde", 4.2, 0.5, 2.8, 0, 3, 0, R("#5c8a44"), M.Grass)
	b:b("kalca", 2.6, 1, 2, 0, 0, 0, s1, M.Slate)
	b:b("bas", 1.8, 1.5, 1.7, 0, 1, -0.3, s1, M.Slate)
	b:b("bas", 2, 0.4, 1.9, 0, 1.75, -0.3, s2, M.Slate)
	cift(function(q)
		b:b("bas", 0.5, 0.26, 0.14, q * 0.42, 1.12, -1.18, isik, M.Neon)
		local a = if q < 0 then "sol" else "sag"
		b:y(a .. "kol", 2.1, 2, 2.1, q * 0.7, 0, 0, s2, M.Slate)
		b:b(a .. "kol", 1.3, 1.8, 1.3, q * 0.8, -1, 0, s1, M.Slate)
		b:b(a .. "dirsek", 1.7, 2.1, 1.7, q * 0.85, -1, -0.1, s2, M.Slate)
		b:b(a .. "dirsek", 1.8, 0.2, 1.8, q * 0.85, -0.6, -0.1, isik, M.Neon)
		b:b(a .. "dirsek", 2, 1, 2, q * 0.85, -2.2, -0.1, s1, M.Slate)
		b:b(a .. "but", 1.4, 2, 1.5, q * 0.25, -0.9, 0, s2, M.Slate)
		b:b(a .. "diz", 1.7, 1.9, 1.8, q * 0.25, -1.05, 0, s1, M.Slate)
		b:b(a .. "diz", 1.9, 0.6, 2.3, q * 0.25, -1.8, -0.2, s2, M.Slate)
	end)
	b:isikla("govde", 0, 1.6, -2, isik, 16, 1)
	return b
end
--- dört ayaklı
local function dort(anim: string, yuk: number, en: number, uz: number, bacak: number): Kur
	local b = yeni(anim)
	b:k("govde", nil, 0, yuk, 0)
	b:k("bas", "govde", 0, 0.3, -uz / 2)
	for _, q in { { "os", -1, -1 }, { "od", 1, -1 }, { "as", -1, 1 }, { "ad", 1, 1 } } do
		b:k(q[1] :: string, "govde", (q[2] :: number) * en * 0.34, -bacak * 0.12, (q[3] :: number) * uz * 0.36)
	end
	return b
end
local AY = { "os", "od", "as", "ad" }
Y.yunak = function()
	local b = dort("dort", 2.1, 2.4, 3, 1.5)
	local yun, ten = R("#f8f0e2"), R("#4a3c38")
	b:y("govde", 2.7, 2.4, 3.3, 0, 0.25, 0, yun, M.Fabric)
	for i = 0, 6 do
		local a = i * 0.9
		b:y("govde", 1.1, 1.1, 1.1, math.cos(a) * 0.95, 0.75 + (i % 3) * 0.2, -1.1 + i * 0.36, if i % 2 == 0 then yun else R("#ede2cc"), M.Fabric)
	end
	b:y("bas", 1.1, 1.2, 1.4, 0, 0.5, -0.5, ten)
	b:y("bas", 1.2, 0.8, 0.9, 0, 1.05, -0.15, yun, M.Fabric)
	cift(function(q)
		b:y("bas", 0.22, 0.26, 0.14, q * 0.36, 0.66, -1.06, R("#fff6d8"), M.Neon)
		b:e("bas", V(q * 0.4, 0.95, 0), V(q * 1.2, 1.2, 0.3), V(q * 1.05, 0.4, -0.3), 4, 0.36, 0.16, R("#d8b070"))
	end)
	for _, a in AY do
		b:b(a, 0.44, 1.7, 0.44, 0, -0.95, 0, ten)
	end
	return b
end
Y.geyik = function()
	local b = dort("dort", 3, 1.8, 3.4, 2.6)
	local t, t2 = R("#c07a48"), R("#f0dcb8")
	b:y("govde", 1.8, 1.8, 3.8, 0, 0.1, 0, t, M.Fabric)
	b:y("govde", 1.3, 1.1, 2.8, 0, -0.35, 0, t2, M.Fabric)
	b:y("govde", 0.6, 0.8, 0.5, 0, 0.5, 1.9, t2, M.Fabric)
	b:s("bas", V(0, -0.2, 0.2), V(0, 1.5, -0.7), 0.9, t, M.Fabric)
	b:y("bas", 0.9, 0.9, 1.5, 0, 1.75, -1.05, t, M.Fabric)
	b:y("bas", 0.5, 0.44, 0.5, 0, 1.62, -1.7, R("#3a2620"))
	cift(function(q)
		b:y("bas", 0.2, 0.26, 0.2, q * 0.38, 1.95, -1.2, R("#241410"))
		b:y("bas", 0.7, 0.3, 0.22, q * 0.62, 2.15, -0.6, t2, M.Fabric, 0, 0, q * 0.4)
		b:e("bas", V(q * 0.25, 2.1, -0.75), V(q * 1.2, 2.7, -0.4), V(q * 1.1, 4, -0.7), 4, 0.24, 0.12, R("#e8cfa0"))
		b:s("bas", V(q * 0.85, 2.75, -0.55), V(q * 0.6, 3.5, -1.2), 0.13, R("#e8cfa0"))
		b:s("bas", V(q * 1.05, 3.2, -0.6), V(q * 1.7, 3.8, -0.5), 0.13, R("#e8cfa0"))
	end)
	for i, a in AY do
		b:s(a, V(0, 0.2, 0), V(0, -1.3, if i > 2 then 0.2 else 0), 0.46, t, M.Fabric)
		b:s(a, V(0, -1.2, if i > 2 then 0.2 else 0), V(0, -2.6, 0), 0.3, R("#7a4a30"), M.Fabric)
	end
	return b
end
Y.domuz = function()
	local b = dort("dort", 1.8, 2, 3, 1.3)
	local t, t2 = R("#7a4f42"), R("#4c302a")
	b:y("govde", 2.2, 2, 3.5, 0, 0.1, 0, t, M.Fabric)
	for i = 0, 5 do
		b:d("govde", V(0, 0.9 - math.abs(i - 2) * 0.1, -1.1 + i * 0.45), V(0, 1, 0.35), 0.7, 0.34, t2, M.Fabric)
	end
	b:y("bas", 1.5, 1.4, 1.6, 0, 0, -0.5, t, M.Fabric)
	b:s("bas", V(0, -0.15, -1), V(0, -0.2, -1.6), 0.78, R("#c08a78"))
	cift(function(q)
		b:y("bas", 0.18, 0.2, 0.14, q * 0.45, 0.32, -1.16, R("#ffd04a"), M.Neon)
		b:e("bas", V(q * 0.4, -0.4, -1.2), V(q * 0.8, -0.5, -1.7), V(q * 0.65, 0.3, -1.8), 3, 0.26, 0.12, KEMIK)
		b:e("bas", V(q * 0.45, 0.55, -0.4), V(q * 1.1, 0.9, -0.7), V(q * 0.85, 1.4, -1.3), 3, 0.32, 0.12, R("#d8c49a"))
	end)
	for _, a in AY do
		b:b(a, 0.56, 1.4, 0.6, 0, -0.7, 0, t2, M.Fabric)
	end
	return b
end
Y.tombul = function()
	local b = yeni("kus")
	b:k("govde", nil, 0, 1.2, 0)
	b:k("bas", "govde", 0, 0.5, -0.3)
	local t = R("#ffcf5a")
	b:y("govde", 1.9, 1.8, 2, 0, 0.1, 0, t, M.Fabric)
	b:y("govde", 1.4, 1.2, 1.2, 0, -0.1, -0.4, R("#fff0c0"), M.Fabric)
	b:d("govde", V(0, 0.3, 0.8), V(0, 0.8, 1), 0.9, 0.7, R("#ff9a3a"), M.Fabric)
	b:y("bas", 1.1, 1.1, 1.1, 0, 0.55, -0.2, t, M.Fabric)
	b:d("bas", V(0, 0.5, -0.65), V(0, -0.15, -1), 0.5, 0.34, R("#ff7a2a"))
	for i = 0, 2 do
		b:d("bas", V(0, 1, -0.3 + i * 0.24), V(0, 1, 0.2 + i * 0.3), 0.5, 0.2, R("#ff5a4a"), M.Fabric)
	end
	cift(function(q)
		b:y("bas", 0.2, 0.24, 0.14, q * 0.34, 0.66, -0.64, SIYAH)
		b:k(if q < 0 then "sol" else "sag", "govde", q * 0.85, 0.3, 0)
		b:y(if q < 0 then "sol" else "sag", 0.3, 0.9, 1.3, q * 0.1, -0.2, 0.15, R("#ffb03a"), M.Fabric)
		b:k(if q < 0 then "os" else "od", "govde", q * 0.36, -0.7, 0)
		b:b(if q < 0 then "os" else "od", 0.16, 0.55, 0.16, 0, -0.2, 0, R("#ff8a2a"))
		b:b(if q < 0 then "os" else "od", 0.44, 0.1, 0.6, 0, -0.46, -0.12, R("#ff8a2a"))
	end)
	return b
end

-- ══════════ devler ══════════
Y.buzboynuz = function()
	local b = yeni("devdort")
	local kurk, kurk2, buz, buz2 = R("#28344c"), R("#3d5270"), R("#9fe8ff"), R("#d8f8ff")
	b:k("govde", nil, 0, 9, 0)
	b:k("gogus", "govde", 0, 0.6, -3.4)
	b:k("bas", "gogus", 0, 3, -2.4)
	b:k("cene", "bas", 0, -0.7, -1.4)
	for _, q in { { "os", -1, -3.6 }, { "od", 1, -3.6 }, { "as", -1, 4 }, { "ad", 1, 4 } } do
		b:k(q[1] :: string, "govde", (q[2] :: number) * 2.2, -0.6, q[3] :: number)
		b:k((q[1] :: string) .. "2", q[1] :: string, 0, -4, 0)
	end
	b:y("govde", 6.6, 6.6, 11, 0, 0, 0.6, kurk, M.Fabric)
	b:y("gogus", 7, 7.6, 6, 0, 0.4, 0.4, kurk2, M.Fabric)
	for i = 0, 8 do
		local a = i * 0.7
		b:d("govde", V(math.cos(a) * 1.8, 2.2 + (i % 3) * 0.3, -2 + i * 0.95), V(math.cos(a) * 0.7, 1, 0.35), 2.6 + (i % 3) * 0.9, 1.1, if i % 2 == 0 then buz else buz2, M.Ice)
	end
	cift(function(q)
		for i = 0, 3 do
			b:d("gogus", V(q * 2.6, 1.8 - i * 1.3, -0.5 + i * 0.4), V(q, 0.5 - i * 0.2, -0.3), 2.2, 0.9, buz, M.Ice)
			b:d("gogus", V(q * (0.4 + i * 0.7), -2, -1.8), V(q * 0.1, -1, -0.2), 2.4 - i * 0.3, 0.7, buz2, M.Ice)
		end
	end)
	b:s("bas", V(0, -2.4, 2), V(0, 0, 0), 3.2, kurk2, M.Fabric)
	b:y("bas", 2.6, 2.5, 3.2, 0, 0.3, -0.7, KEMIK)
	b:y("bas", 1.7, 1.5, 2.6, 0, -0.1, -2.6, KEMIK)
	b:b("cene", 1.4, 0.5, 2.6, 0, -0.35, -0.8, KEMIKK)
	for i = 0, 4 do
		cift(function(q)
			b:d("bas", V(q * 0.66, -0.6, -1.5 - i * 0.44), V(0, -1, 0), 0.62, 0.3, buz2, M.Ice)
			b:d("cene", V(q * 0.56, -0.1, -0.3 - i * 0.38), V(0, 1, 0), 0.42, 0.26, KEMIK)
		end)
	end
	for i = 0, 4 do
		b:d("cene", V((i - 2) * 0.36, -0.5, -0.6), V(0, -1, 0.1), 1.6 + (i % 2) * 0.7, 0.4, buz2, M.Ice)
	end
	cift(function(q)
		b:y("bas", 0.7, 0.5, 0.5, q * 0.85, 0.65, -1.7, R("#4ae0ff"), M.Neon)
		b:e("bas", V(q * 0.8, 1.2, 0), V(q * 3.8, 1.8, 1.4), V(q * 5, 6, 0.4), 5, 0.9, 0.4, R("#20283a"), M.Slate)
		local d = { { 2.2, 2.4, 0.9, 1.7, 5.6, -0.4 }, { 3.5, 3.3, 1, 3.2, 7.4, 0 }, { 4.5, 4.6, 0.8, 6.8, 6.6, 0.6 }, { 1.4, 1.7, 0.4, 0.9, 4, -1.6 } }
		for _, z in d do
			b:s("bas", V(q * z[1], z[2], z[3]), V(q * z[4], z[5], z[6]), 0.44, R("#20283a"), M.Slate)
			b:d("bas", V(q * z[4], z[5] - 0.3, z[6]), V(q * (z[4] - z[1]), z[5] - z[2], z[6] - z[3]), 1.9, 0.7, buz2, M.Ice)
		end
		b:d("bas", V(q * 5, 5.7, 0.4), V(q * 0.2, 1, 0), 2.4, 0.8, buz2, M.Ice)
		b:y("bas", 1.5, 0.6, 0.5, q * 1.7, 0.7, 0.2, kurk2, M.Fabric, 0, 0, q * 0.3)
	end)
	for _, a in AY do
		b:y(a, 2.8, 5, 3.2, 0, -1.6, 0, kurk, M.Fabric)
		b:y(a .. "2", 2, 4.4, 2.1, 0, -1.6, 0, kurk2, M.Fabric)
		b:b(a .. "2", 2.3, 1.1, 2.7, 0, -3.9, -0.2, SIYAH, M.Slate)
		for i = 0, 3 do
			b:d(a .. "2", V((i - 1.5) * 0.7, -1.6, -0.6), V((i - 1.5) * 0.4, 0.6, -1), 1.5, 0.6, buz, M.Ice)
		end
	end
	b:e("govde", V(0, 1, 5.8), V(0, 2.4, 8), V(0, -0.6, 9.4), 4, 1.5, 0.6, kurk2, M.Fabric, buz)
	b:isikla("bas", 0, 0.6, -3, R("#6fe0ff"), 30, 1.6)
	return b
end
Y.akrepsah = function()
	local b = yeni("akrep")
	local kab, alt, isik = R("#1f2436"), R("#e8b04a"), R("#2ff0d8")
	b:k("govde", nil, 0, 3.4, 0)
	b:y("govde", 7.6, 3.6, 10.5, 0, 0, 0, kab, M.Metal)
	for i = 0, 4 do
		b:b("govde", 6.6 - math.abs(i - 1.5) * 0.8, 0.5, 1.5, 0, 1.6 - math.abs(i - 2) * 0.12, -3.4 + i * 1.8, if i % 2 == 0 then alt else kab, M.Metal, 0.1)
	end
	b:b("govde", 1.5, 0.4, 6, 0, 2, 0, isik, M.Neon)
	b:k("bas", "govde", 0, 0.2, -4.8)
	b:y("bas", 4.4, 2.6, 3.4, 0, 0, -0.4, kab, M.Metal)
	b:b("bas", 3.4, 1.2, 0.6, 0, 1.2, -1, alt, M.Metal, -0.3)
	for i = -2, 2 do
		b:d("bas", V(i * 0.7, 1.4, -0.9), V(i * 0.18, 1, -0.2), 1.7 - math.abs(i) * 0.3, 0.6, alt, M.Metal)
		b:y("bas", 0.4, 0.4, 0.3, i * 0.6, 0.35, -2, isik, M.Neon)
	end
	cift(function(q)
		b:d("bas", V(q * 0.7, -0.7, -1.7), V(-q * 0.3, -0.5, -1), 1.7, 0.6, KEMIK)
		local a = if q < 0 then "sol" else "sag"
		b:k(a, "govde", q * 3, 0, -3.6)
		b:s(a, V(0, 0, 0), V(q * 3.2, 0.8, -1.6), 1.5, kab, M.Metal)
		b:y(a, 1.9, 1.9, 1.9, q * 3.2, 0.8, -1.6, alt, M.Metal)
		b:k(a .. "2", a, q * 3.2, 0.8, -1.6)
		b:s(a .. "2", V(0, 0, 0), V(-q * 0.6, 0, -3.2), 1.4, kab, M.Metal)
		b:k(a .. "3", a .. "2", -q * 0.6, 0, -3.4)
		b:y(a .. "3", 3, 2, 4, 0, 0, -1.4, kab, M.Metal)
		b:b(a .. "3", 1.4, 0.4, 2.6, 0, 1, -1.4, isik, M.Neon)
		b:e(a .. "3", V(-q * 0.7, 0, -2.8), V(-q * 1.9, 0, -4.6), V(-q * 0.2, 0, -6.2), 3, 1.1, 0.4, alt, M.Metal)
		b:k(a .. "4", a .. "3", q * 0.8, 0, -2.4)
		b:e(a .. "4", V(0, 0, 0), V(q * 1.3, 0, -1.9), V(-q * 0.7, 0, -3.7), 3, 1.1, 0.4, kab, M.Metal, isik)
		for i = 0, 3 do
			local ad = (if q < 0 then "l" else "r") .. i
			local ac = -0.55 + i * 0.42
			local yn = V(q * math.cos(ac), 0, math.sin(ac))
			b:k(ad, "govde", q * 3.2, 0, -2 + i * 1.6)
			b:s(ad, V(0, 0, 0), yn * 3.4 + V(0, 2.2, 0), 0.9, kab, M.Metal)
			b:s(ad, yn * 3.3 + V(0, 2.2, 0), yn * 6 + V(0, -3.4, 0), 0.6, alt, M.Metal)
			b:y(ad, 1, 1, 1, yn.X * 3.4, 2.2, yn.Z * 3.4, isik, M.Neon)
		end
	end)
	local ust = "govde"
	local py, pz = 1, 4.6
	for i = 1, 7 do
		local ad = "ku" .. i
		b:k(ad, ust, 0, if i == 1 then py else 1.9, if i == 1 then pz else 0.25)
		b:y(ad, 2.2 - i * 0.14, 2.4, 2.2 - i * 0.14, 0, 1, 0, kab, M.Metal)
		b:b(ad, 2.3 - i * 0.14, 0.4, 2.3 - i * 0.14, 0, 0.1, 0, if i % 2 == 0 then isik else alt, if i % 2 == 0 then M.Neon else M.Metal)
		ust = ad
	end
	b:y("ku7", 2, 2.4, 2, 0, 2.6, -0.3, alt, M.Metal)
	b:e("ku7", V(0, 3.4, -0.5), V(0, 5, -1.6), V(0, 3.4, -3.6), 4, 1, 0.24, kab, M.Metal, isik)
	b:isikla("ku7", 0, 3, -2, isik, 26, 1.8)
	return b
end
Y.kozkabuk = function()
	local b = yeni("devdort")
	local tas, tas2, kor = R("#3a2c2a"), R("#54403a"), R("#ff8a1c")
	b:k("govde", nil, 0, 6.6, 0)
	b:k("gogus", "govde", 0, 0, -5)
	b:k("bas", "gogus", 0, 0.6, -3)
	b:k("cene", "bas", 0, -0.9, -1)
	b:y("govde", 15.5, 9, 17, 0, 1.6, 0, tas, M.Basalt)
	b:y("govde", 14, 5, 15.6, 0, -1.4, 0, tas2, M.Slate)
	for i = 0, 11 do
		local a, u = i * 2.4, 1.4 + math.sqrt(i) * 1.55
		local x, z = math.cos(a) * u, math.sin(a) * u
		local y = 6 - u * u * 0.075
		b:b("govde", 3, 1.6, 3, x, y - 0.5, z, if i % 3 == 0 then R("#241c1e") else tas, M.Basalt, z * 0.09, a, -x * 0.09)
		b:d("govde", V(x, y, z), V(x * 0.14, 1, z * 0.14), 2.6 + (i % 3) * 0.8, 1.7, R("#241c1e"), M.Basalt)
		b:b("govde", 3.3, 0.5, 0.5, x, y - 0.9, z, kor, M.Neon, 0, a, 0)
	end
	b:s("govde", V(0, 4, 0.6), V(0, 7.6, 0.6), 4.4, R("#241c1e"), M.Basalt)
	b:s("govde", V(0, 7.2, 0.6), V(0, 7.8, 0.6), 3.2, R("#ffc04a"), M.Neon)
	b:s("gogus", V(0, 0, 2), V(0, 0.6, -3), 4.2, tas2, M.Slate)
	b:y("bas", 4.6, 3.8, 5, 0, 0.6, -1.4, tas, M.Basalt)
	b:y("bas", 3.4, 2.4, 3, 0, 0, -3.4, tas2, M.Slate)
	b:b("cene", 3, 0.9, 4, 0, -0.3, -1.6, tas, M.Basalt)
	b:b("cene", 2.4, 0.3, 3.2, 0, 0.2, -1.6, kor, M.Neon)
	cift(function(q)
		b:y("bas", 0.9, 0.6, 0.5, q * 1.4, 1.3, -3.2, R("#ffd04a"), M.Neon)
		b:e("bas", V(q * 1.6, -0.4, -3.6), V(q * 3.2, -0.6, -4.6), V(q * 2.2, 0.9, -6.4), 4, 0.9, 0.3, KEMIK)
		b:e("bas", V(q * 1.8, 1.6, -0.6), V(q * 3.8, 2.4, -0.4), V(q * 4, 4.2, -1.8), 4, 1, 0.3, R("#241c1e"), M.Basalt, kor)
		for i = 0, 3 do
			b:d("cene", V(q * 1.1, 0.1, -0.8 - i * 0.8), V(0, 1, 0), 0.8, 0.46, KEMIK)
		end
	end)
	for _, q in { { "os", -1, -4.6 }, { "od", 1, -4.6 }, { "as", -1, 5 }, { "ad", 1, 5 } } do
		local a, s, z = q[1] :: string, q[2] :: number, q[3] :: number
		b:k(a, "govde", s * 5.8, -0.8, z)
		b:k(a .. "2", a, s * 0.6, -2.6, 0)
		b:y(a, 4.4, 5, 4.6, s * 0.4, -1, 0, tas2, M.Slate)
		b:s(a .. "2", V(0, 0.8, 0), V(0, -3, 0), 3.4, tas, M.Basalt)
		b:b(a .. "2", 3.5, 0.4, 3.5, 0, -0.9, 0, kor, M.Neon)
		for i = -1, 1 do
			b:d(a .. "2", V(i * 1, -2.7, -1.4), V(i * 0.2, -0.15, -1), 1.5, 0.8, KEMIK)
		end
	end
	b:e("govde", V(0, -0.6, 7.6), V(0, 0.6, 11), V(0, -2, 13), 4, 2.4, 0.7, tas2, M.Slate, kor)
	b:isikla("govde", 0, 9, 0, kor, 46, 2.2)
	return b
end
Y.vorlun = function()
	local b = insan("dev2", 16)
	local kurk, kurk2, kan = R("#2c2440"), R("#443a5e"), R("#ff2a3c")
	b:y("govde", 7.6, 6.6, 5, 0, 3, 0, kurk, M.Fabric)
	b:y("govde", 4.6, 4.6, 3.6, 0, 0.6, 0.1, kurk2, M.Fabric)
	b:s("govde", V(0, 0, -1.5), V(0, 4.6, -2.3), 0.5, KEMIK)
	for i = 0, 3 do
		b:b("govde", 3.6 - i * 0.4, 0.42, 0.5, 0, 4 - i * 0.95, -2.25 + i * 0.16, KEMIK, nil, 0.2)
	end
	b:b("govde", 0.9, 0.9, 0.4, 0, 2.6, -2.4, kan, M.Neon, 0, 0, 0.785)
	for i = 0, 13 do -- sırtında hilal yele
		local a = -0.35 + i / 13 * 3.85
		b:d("govde", V(math.cos(a) * 2.8, 5.4 + math.sin(a) * 2.8, 2), V(math.cos(a), math.sin(a), 0.25), 3.6 + math.sin(i / 13 * 3.14) * 1.6, 1.5, if i % 2 == 0 then R("#e4e6f4") else R("#b8bcd8"), M.Fabric)
	end
	b:y("kalca", 4.4, 3, 3.4, 0, 0, 0, kurk, M.Fabric)
	b:y("bas", 3.2, 3, 3.4, 0, 0.8, -1.2, kurk, M.Fabric)
	b:y("bas", 2.6, 2, 3, 0, 1, -2.2, KEMIK)
	b:y("bas", 1.5, 1.2, 2.6, 0, 0.5, -3.7, KEMIK)
	b:k("cene", "bas", 0, 0, -2.4)
	b:b("cene", 1.3, 0.4, 2.4, 0, -0.4, -1, KEMIKK)
	cift(function(q)
		b:y("bas", 0.7, 0.44, 0.5, q * 0.8, 1.3, -3.2, kan, M.Neon, 0, 0, q * 0.4)
		b:d("bas", V(q * 1.1, 1.8, -0.6), V(q * 0.5, 1, 0.3), 2.4, 1, kurk2, M.Fabric)
		for i = 0, 3 do
			b:d("bas", V(q * 0.56, -0.1, -2.9 - i * 0.5), V(0, -1, 0), if i == 2 then 1 else 0.6, 0.3, KEMIK)
			b:d("cene", V(q * 0.5, -0.2, -0.4 - i * 0.45), V(0, 1, 0), 0.5, 0.26, KEMIK)
		end
		local a = if q < 0 then "sol" else "sag"
		b:y(a .. "kol", 3, 3.4, 3, q * 0.7, -0.2, 0, kurk2, M.Fabric)
		b:y(a .. "kol", 2, 4, 2, q * 0.8, -1.8, 0, kurk, M.Fabric)
		b:y(a .. "dirsek", 2.2, 4.8, 2.3, q * 0.8, -1.6, -0.2, kurk, M.Fabric)
		for i = 0, 2 do
			b:d(a .. "dirsek", V(q * 1.6, -0.6 - i, 0.4), V(q * 0.7, 0.3, 0.8), 1.6, 0.7, kurk2, M.Fabric)
		end
		b:y(a .. "dirsek", 2.1, 1.8, 2.1, q * 0.8, -4, -0.3, SIYAH)
		for i = -1, 2 do
			b:e(a .. "dirsek", V(q * 0.8 + (i - 0.5) * 0.6, -4.5, -0.7), V(q * 0.8 + (i - 0.5) * 0.8, -5.8, -1.4), V(q * 0.8 + (i - 0.5) * 0.8, -6.4, -0.4), 2, 0.46, 0.2, KEMIK, nil)
		end
		b:y(a .. "but", 2.6, 5, 3, 0, -1.4, 0, kurk, M.Fabric)
		b:y(a .. "diz", 1.9, 4.4, 2, 0, -1.4, 0.4, kurk2, M.Fabric)
		b:y(a .. "diz", 2.2, 1.2, 3.4, 0, -3.4, -0.6, SIYAH)
		for i = -1, 1 do
			b:d(a .. "diz", V(i * 0.6, -3.5, -2), V(0, -0.2, -1), 1, 0.44, KEMIK)
		end
	end)
	b:isikla("bas", 0, 1, -4, kan, 26, 1.6)
	return b
end
Y.oburgok = function()
	local b = yeni("oburgok")
	local kab, isik, et = R("#14202c"), R("#3dffe0"), R("#8a2a5a")
	b:k("govde", nil, 0, 18, 0)
	b:k("agiz", "govde", 0, 0, -7)
	b:y("govde", 26, 24, 24, 0, 0, 2, kab, M.Slate)
	for i = 0, 11 do
		local a = i / 12 * 6.283
		local ad = "yap" .. i
		b:k(ad, "agiz", math.cos(a) * 8, math.sin(a) * 8, -1)
		b:d(ad, V(0, 0, 1), V(math.cos(a) * 0.55, math.sin(a) * 0.55, -1), 8.5, 4.4, if i % 2 == 0 then kab else R("#20384a"), M.Slate, 2.2)
		b:d(ad, V(math.cos(a) * -1, math.sin(a) * -1, -0.6), V(-math.cos(a) * 0.6, -math.sin(a) * 0.6, -1), 3.6, 1.2, KEMIK)
		b:b(ad, 0.7, 0.7, 4.4, math.cos(a) * 2.2, math.sin(a) * 2.2, -2.4, isik, M.Neon)
	end
	b:y("agiz", 14, 14, 5, 0, 0, 0.2, et)
	for h = 0, 1 do
		for i = 0, 9 + h * -3 do
			local n = 10 - h * 3
			local a = i / n * 6.283 + h * 0.3
			local u = 5.4 - h * 2.3
			b:d("agiz", V(math.cos(a) * u, math.sin(a) * u, -2 - h * 0.3), V(-math.cos(a) * 0.5, -math.sin(a) * 0.5, -1), 2.4 - h * 0.6, 0.8, KEMIK)
		end
	end
	b:y("agiz", 4.4, 4.4, 2, 0, 0, -1.8, R("#200a1c"))
	b:y("agiz", 2, 2, 1.4, 0, 0, -2.4, isik, M.Neon)
	for i = 0, 6 do
		local a = 0.3 + i / 6 * 2.55
		b:e("govde", V(math.cos(a) * 9, math.sin(a) * 9, 3), V(math.cos(a) * 17, math.sin(a) * 17, 6), V(math.cos(a - 0.4) * 21, math.sin(a - 0.4) * 21 + 4, 0), 4, 1.8, 0.5, kab, M.Slate, isik)
		b:y("govde", 1.6, 1.6, 1.2, math.cos(a) * 9.5, math.sin(a) * 8.8, -5.4, isik, M.Neon)
	end
	for i = 0, 3 do -- çapa kolları
		local q = if i % 2 == 0 then -1 else 1
		local z = if i < 2 then -4 else 8
		local ad = "kol" .. i
		b:k(ad, "govde", q * 10, -6, z)
		b:e(ad, V(0, 0, 0), V(q * 10, 3, 0), V(q * 12, -12, 0), 6, 2.8, 1.4, kab, M.Slate)
		b:e(ad, V(q * 0.6, 0.8, -0.6), V(q * 10.4, 3.6, -0.6), V(q * 12.4, -11.4, -0.6), 6, 0.7, 0.4, isik, M.Neon)
		b:d(ad, V(q * 12, -10.5, 0), V(0, -1, 0), 5, 3, KEMIK)
	end
	b:isikla("agiz", 0, 0, -6, isik, 60, 2.6)
	return b
end
Y.volkarth = function()
	local b = insan("dev2", 62)
	local pul, pul2, mor, boy = R("#2b2e38"), R("#40434f"), R("#b070ff"), R("#6a4a30")
	b:y("govde", 27, 26, 24, 0, 11, 0, pul, M.Cobblestone)
	b:y("govde", 20, 22, 9, 0, 9, -8.5, pul2, M.Slate)
	for i = 0, 5 do
		b:b("govde", 15 - i * 0.6, 1.1, 1.4, 0, 17 - i * 3.4, -12.4 + math.abs(i - 2) * 0.5, R("#54463e"), M.Slate)
	end
	b:b("govde", 4, 6, 1.4, 0, 11, -12.7, mor, M.Neon, 0, 0, 0.2)
	b:y("kalca", 23, 17, 21, 0, 0, 1, pul, M.Cobblestone)
	for i = 0, 6 do -- sırt yelkenleri
		local y, z, h = 21 - i * 4.4, 9 + math.sin(i / 6 * 3.1) * 4.5, 7 + math.sin(i / 6 * 3.14) * 7
		b:d("govde", V(0, y, z), V(0, 0.75, 1), h, 6, R("#4a3a7a"), M.Slate, 1.2)
		b:d("govde", V(0, y + 0.4, z), V(0, 0.75, 1), h * 0.86, 3, mor, M.Neon, 1.5)
		cift(function(q)
			b:d("govde", V(q * 5, y - 1, z - 2), V(q * 0.45, 0.7, 1), h * 0.6, 4, R("#4a3a7a"), M.Slate, 1)
		end)
	end
	b:s("bas", V(0, -5, 3), V(0, 4, -3), 13, pul, M.Cobblestone)
	b:y("bas", 13, 11, 14, 0, 6, -6, pul, M.Cobblestone)
	b:y("bas", 9.5, 6.4, 13, 0, 5, -13, pul2, M.Cobblestone)
	b:k("cene", "bas", 0, 3, -7)
	b:y("cene", 8.6, 3.4, 13.5, 0, -1.8, -5.4, pul, M.Cobblestone)
	b:b("cene", 5.4, 0.6, 10, 0, -0.4, -5, mor, M.Neon)
	cift(function(q)
		b:y("bas", 2.4, 1.4, 1.8, q * 4.6, 8.4, -10, R("#e07aff"), M.Neon, 0, 0, q * 0.4)
		b:b("bas", 4.4, 1.2, 4, q * 4.4, 9.6, -9.6, pul2, M.Slate, 0.2, 0, q * 0.35)
		b:e("bas", V(q * 4.4, 9.6, -3), V(q * 9, 15, 2), V(q * 7, 20, 11), 5, 3, 0.7, boy, M.Slate)
		b:e("bas", V(q * 5.6, 5, -3), V(q * 11, 6, 0), V(q * 12, 9, 6), 4, 2.2, 0.6, boy, M.Slate)
		b:d("bas", V(q * 1.6, 9.6, -13), V(q * 0.1, 1, 0.5), 3.4, 1.6, boy, M.Slate)
		for i = 0, 6 do
			b:d("bas", V(q * (4 - i * 0.26), 3.2, -8.4 - i * 1.6), V(0, -1, 0), if i == 3 or i == 6 then 3.6 else 1.9, 1.1, KEMIK)
			b:d("cene", V(q * (3.6 - i * 0.24), -0.6, -1.4 - i * 1.5), V(0, 1, 0), if i == 5 then 3 else 1.6, 1, KEMIK)
		end
		local a = if q < 0 then "sol" else "sag"
		b:y(a .. "kol", 11, 12, 11, q * 4.4, -1, 0, pul2, M.Cobblestone)
		b:y(a .. "kol", 7.4, 13, 7.6, q * 4.6, -6, -1, pul, M.Cobblestone)
		b:s(a .. "dirsek", V(q * 4.6, 0, -1), V(q * 3.4, -8, -7), 6.4, pul2, M.Cobblestone)
		b:y(a .. "dirsek", 7.4, 5, 7.4, q * 3.2, -9, -8, pul, M.Cobblestone)
		for i = -1, 2 do
			b:e(a .. "dirsek", V(q * 3.2 + (i - 0.5) * 2, -10, -10), V(q * 3.2 + (i - 0.5) * 2.6, -12, -14), V(q * 3.2 + (i - 0.5) * 2.4, -15, -13), 2, 1.5, 0.7, KEMIK)
		end
		b:y(a .. "but", 13, 19, 15, q * 3.4, -6, 0, pul2, M.Cobblestone)
		b:y(a .. "diz", 9.6, 16, 11, q * 3.6, -6, 1, pul, M.Cobblestone)
		b:y(a .. "diz", 11, 5, 16, q * 3.6, -12.8, -3, pul2, M.Cobblestone)
		for i = -1, 1 do
			b:d(a .. "diz", V(q * 3.6 + i * 3.4, -13.2, -9.6), V(i * 0.1, -0.12, -1), 4.4, 2.2, KEMIK)
		end
	end)
	local ust = "kalca"
	for i = 1, 6 do
		local ad = "ku" .. i
		b:k(ad, ust, 0, if i == 1 then -2 else -0.8, if i == 1 then 8 else 7.6)
		b:y(ad, 15 - i * 2, 13 - i * 1.8, 12, 0, 0, 4, if i % 2 == 0 then pul else pul2, M.Cobblestone)
		b:d(ad, V(0, 4.6 - i * 0.5, 4), V(0, 1, 0.8), 6.5 - i * 0.7, 3, mor, M.Neon, 1)
		ust = ad
	end
	b:isikla("bas", 0, 4, -20, mor, 60, 2.4)
	return b
end
Y.mordahan = function()
	local b = insan("dev2", 34)
	local zirh, altin, ruh, pel = R("#1c1f2c"), R("#c8902e"), R("#3fc4ff"), R("#7a1c2c")
	b:b("govde", 12, 10, 7.4, 0, 6.6, 0, zirh, M.Metal)
	b:b("govde", 9, 4, 6, 0, 0.6, 0, R("#2c3040"), M.Metal)
	cift(function(q)
		b:b("govde", 0.8, 9.6, 0.6, q * 3.2, 6.6, -3.9, altin, M.Metal, 0, 0, -q * 0.24)
		b:b("govde", 3.6, 0.7, 0.6, q * 2.4, 3.6, -3.9, altin, M.Metal, 0, 0, q * 0.4)
	end)
	b:b("govde", 2.8, 3.4, 0.6, 0, 7, -3.8, ruh, M.Neon, 0, 0, 0.785)
	b:b("govde", 12.4, 0.9, 7.8, 0, 11.4, 0, altin, M.Metal)
	b:b("kalca", 9.6, 3, 6.6, 0, 0, 0, zirh, M.Metal)
	b:b("kalca", 9.8, 0.8, 6.8, 0, 1.2, 0, altin, M.Metal)
	b:b("kalca", 4.4, 7, 0.5, 0, -4, -3.3, pel, M.Fabric)
	for i = 0, 3 do
		b:k("pel" .. i, if i == 0 then "govde" else "pel" .. (i - 1), 0, if i == 0 then 11 else -5.4, if i == 0 then 4 else 0)
		b:b("pel" .. i, 11.6 + i * 0.8, 5.8, 0.4, 0, -2.7, 0.2, if i % 2 == 0 then pel else R("#6a1626"), M.Fabric)
	end
	b:y("bas", 5, 5.4, 5.2, 0, 2.6, -0.4, KEMIK)
	b:b("bas", 3.4, 1.8, 3.4, 0, 0.3, -1, KEMIKK)
	for i = 0, 5 do
		b:b("bas", 0.4, 0.8, 0.2, -1.25 + i * 0.5, 0.95, -2.8, KEMIK)
	end
	b:d("bas", V(0, 1.9, -2.8), V(0, 1, 0), 0.9, 0.7, SIYAH)
	cift(function(q)
		b:y("bas", 1.4, 1.2, 0.6, q * 1.15, 2.8, -2.6, SIYAH)
		b:y("bas", 0.7, 0.6, 0.5, q * 1.15, 2.8, -2.9, ruh, M.Neon)
	end)
	b:b("bas", 5.8, 1.6, 6, 0, 4.9, -0.3, altin, M.Metal)
	for i = 0, 7 do -- kırık taç
		local a = i / 8 * 6.283
		if i ~= 2 then
			b:d("bas", V(math.sin(a) * 2.6, 5.4, -0.3 - math.cos(a) * 2.7), V(math.sin(a) * 0.14, 1, -math.cos(a) * 0.14), 4.4 + (i % 2) * 2, 1.7, altin, M.Metal, 0.8)
		end
	end
	b:y("bas", 1, 1, 0.6, 0, 5, -3.4, ruh, M.Neon)
	cift(function(q)
		local a = if q < 0 then "sol" else "sag"
		b:y(a .. "kol", 7, 5.4, 7, q * 1.8, 0.6, 0, zirh, M.Metal)
		b:b(a .. "kol", 6.6, 0.7, 6.6, q * 1.8, -0.8, 0, altin, M.Metal)
		b:d(a .. "kol", V(q * 3, 2, 0), V(q * 0.8, 1, 0), 4.6, 2, zirh, M.Metal)
		b:y(a .. "kol", 1.4, 1.4, 1, q * 2.6, 0.8, -3.3, ruh, M.Neon)
		b:b(a .. "kol", 3.4, 5, 3.4, q * 1.8, -3.4, 0, R("#2c3040"), M.Metal)
		b:b(a .. "dirsek", 4, 5.6, 4, q * 1.8, -2.6, 0, zirh, M.Metal)
		b:b(a .. "dirsek", 4.3, 0.7, 4.3, q * 1.8, -0.4, 0, altin, M.Metal)
		b:b(a .. "dirsek", 3, 2, 3, q * 1.8, -6.2, 0, zirh, M.Metal)
		b:b(a .. "but", 4.6, 7.6, 5, q * 0.4, -3.4, 0, zirh, M.Metal)
		b:b(a .. "but", 4.8, 0.7, 5.2, q * 0.4, -6.6, 0, altin, M.Metal)
		b:b(a .. "diz", 4.2, 7, 4.6, q * 0.4, -3.6, 0, R("#2c3040"), M.Metal)
		b:b(a .. "diz", 4.8, 1.6, 7.4, q * 0.4, -7, -1.2, zirh, M.Metal)
	end)
	b:k("kilic", "sagdirsek", 1.8, -6.4, -0.6)
	b:s("kilic", V(0, 0, 3), V(0, 0, -2), 0.9, R("#4a3020"), M.Leather)
	b:b("kilic", 6.6, 1, 1.4, 0, 0, -2.4, altin, M.Metal)
	b:b("kilic", 2.4, 0.7, 20, 0, 0, -13, R("#3a4458"), M.Metal)
	b:b("kilic", 0.8, 0.9, 19, 0, 0, -12.6, ruh, M.Neon)
	b:d("kilic", V(0, 0, -23), V(0, 0, -1), 4, 0.7, R("#3a4458"), M.Metal, 2.4)
	b:isikla("bas", 0, 3, -5, ruh, 44, 2)
	return b
end
Y.ulukoru = function()
	local b = insan("dev2", 40)
	local kab, kab2, yos, yap = R("#5c3c26"), R("#7a5434"), R("#5a8f34"), R("#7ab23c")
	b:y("govde", 19, 17, 14, 0, 7, 0, kab, M.Wood)
	b:y("govde", 13, 11, 11, 0, -0.6, 0, kab2, M.Wood)
	b:k("kapakl", "govde", -4, 7, -6.4)
	b:k("kapakr", "govde", 4, 7, -6.4)
	b:y("govde", 6, 7, 4, 0, 7, -5, R("#ffb42e"), M.Neon)
	cift(function(q)
		local a = if q < 0 then "kapakl" else "kapakr"
		b:b(a, 4.4, 9, 1.6, -q * 1.6, 0, -0.6, kab2, M.Wood, 0, q * 0.2, 0)
		for i = 0, 3 do
			b:d(a, V(-q * 3.2, 3 - i * 2, -0.8), V(-q, 0, -0.1), 2.4, 0.8, KEMIK)
		end
	end)
	b:y("govde", 21, 6, 15, 0, 13, 0, yos, M.Grass)
	b:y("kalca", 11, 7, 10, 0, 0, 0, kab, M.Wood)
	b:y("bas", 6.6, 6, 7.4, 0, 2.6, -2.4, KEMIK)
	b:y("bas", 4.4, 3.6, 6.4, 0, 1.6, -6, KEMIK)
	b:k("cene", "bas", 0, 0.4, -3.4)
	b:b("cene", 3.8, 1.2, 6, 0, -0.6, -2.4, KEMIKK)
	b:s("bas", V(0, -3, 1), V(0, 1.6, -0.6), 5, kab, M.Wood)
	for i = 0, 4 do
		b:s("bas", V((i - 2) * 0.9, 0.2, -2), V((i - 2) * 1.2, -4 - (i % 2) * 2, -2.4), 0.6, yos, M.Grass)
	end
	cift(function(q)
		b:y("bas", 1.5, 1.2, 1, q * 1.9, 3.3, -5, R("#ffd04a"), M.Neon)
		for i = 0, 3 do
			b:d("bas", V(q * 1.5, 0.3, -5.4 - i), V(0, -1, 0), 1.3, 0.6, KEMIK)
			b:d("cene", V(q * 1.4, -0.1, -1.6 - i), V(0, 1, 0), 1, 0.5, KEMIK)
		end
		b:e("bas", V(q * 2.4, 4.6, -1), V(q * 8, 7, 1), V(q * 9, 15, 0), 5, 1.8, 0.8, kab2, M.Wood)
		b:s("bas", V(q * 5.6, 7, 0.4), V(q * 4, 13, -1), 0.9, kab2, M.Wood)
		b:s("bas", V(q * 7.8, 10, 0.4), V(q * 13, 14, 1), 0.9, kab2, M.Wood)
		for _, z in { { 9, 16, 0, 7 }, { 4, 14, -1, 5.4 }, { 13, 15, 1, 5.8 }, { 6.4, 17.6, 1.4, 5 } } do
			b:y("bas", z[4], z[4] * 0.66, z[4], q * z[1], z[2], z[3], if z[1] > 8 then yap else R("#94c84a"), M.LeafyGrass)
		end
		local a = if q < 0 then "sol" else "sag"
		b:y(a .. "kol", 9, 8, 9, q * 3, 1, 0, yos, M.Grass)
		b:s(a .. "kol", V(q * 2.4, 0, 0), V(q * 4, -8, -0.6), 5.6, kab, M.Wood)
		b:s(a .. "dirsek", V(q * 4, 0.4, -0.6), V(q * 4, -9, -2), 6.6, kab2, M.Wood)
		b:y(a .. "dirsek", 9.6, 8, 9.6, q * 4, -11, -2.4, kab, M.Wood)
		for i = -1, 1 do
			b:s(a .. "dirsek", V(q * 4 + i * 2.8, -13, -4), V(q * 4 + i * 3.2, -16, -5), 2, kab2, M.Wood)
		end
		b:y(a .. "dirsek", 5, 2.4, 5, q * 4, -6, -1.4, yos, M.Grass)
		b:s(a .. "but", V(q, 1, 0), V(q * 1.4, -9, 0), 6.8, kab, M.Wood)
		b:s(a .. "diz", V(q * 1.4, 0.6, 0), V(q * 1.4, -9, 0), 7.4, kab2, M.Wood)
		for i = 0, 4 do
			local t = i / 5 * 6.28
			b:s(a .. "diz", V(q * 1.4 + math.cos(t) * 2, -6.6, math.sin(t) * 2), V(q * 1.4 + math.cos(t) * 5.4, -9.4, math.sin(t) * 5.4), 1.8, kab, M.Wood)
		end
	end)
	b:isikla("govde", 0, 7, -10, R("#ffb42e"), 44, 2)
	return b
end
Y.zeval = function()
	local b = insan("dev2", 58)
	local kem, kem2, alt, ic = R("#efe6d2"), R("#c8b996"), R("#e8b03a"), R("#241a28")
	b:y("govde", 16, 20, 12, 0, 10, 0, ic, M.Slate)
	for i = 0, 5 do
		b:b("govde", 15 - i * 1.4, 1.8, 11.6 - i * 0.8, 0, 17 - i * 3, -0.8, if i % 2 == 0 then kem else kem2, M.Marble, 0.12)
	end
	b:y("govde", 6, 6, 4, 0, 8, -5, SIYAH, M.Neon)
	b:y("govde", 7.4, 7.4, 2.6, 0, 8, -4.4, alt, M.Neon)
	for i = 0, 15 do -- arkasında altın hale
		local a = i / 16 * 6.283
		b:b("govde", 0.9, 9.6, 1, math.cos(a) * 23, 20 + math.sin(a) * 23, 9, alt, M.Neon, 0, 0, a)
		if i % 2 == 0 then
			b:d("govde", V(math.cos(a) * 23, 20 + math.sin(a) * 23, 9), V(math.cos(a), math.sin(a), 0), 8, 2.4, alt, M.Metal, 1)
		end
	end
	b:y("kalca", 12, 9, 10, 0, 0, 0, kem2, M.Marble)
	for i = -1, 1 do
		b:b("kalca", 4, 16, 0.7, i * 4, -8, -4.8 + math.abs(i), if i == 0 then alt else kem, M.Fabric)
	end
	b:y("bas", 8, 11, 8.6, 0, 6, -0.6, kem, M.Marble)
	b:b("bas", 4.4, 5, 2, 0, 1.6, -3.4, kem2, M.Marble)
	b:s("bas", V(0, -4, 0), V(0, 3, 0), 4, ic, M.Slate)
	b:k("goz1", "bas", 0, 9, -4.5)
	b:y("goz1", 4, 2.2, 1.6, 0, 0, 0, R("#ffd23a"), M.Neon)
	b:y("goz1", 0.9, 1.9, 0.8, 0, 0, -0.7, SIYAH)
	for i = 0, 2 do
		cift(function(q)
			local ad = "goz" .. (2 + i * 2 + (if q > 0 then 1 else 0))
			b:k(ad, "bas", q * (1.7 + (i % 2) * 0.5), 6.6 - i * 1.9, -4.5)
			b:y(ad, 2, 1.1, 1, 0, 0, 0, R("#ffd23a"), M.Neon, 0, 0, q * 0.25)
			b:y(ad, 0.5, 0.9, 0.6, 0, 0, -0.4, SIYAH)
		end)
	end
	for i = -3, 3 do
		b:d("bas", V(i * 1.5, 10.6 - math.abs(i) * 0.6, -0.6), V(i * 0.22, 1, 0.1), 7.4 - math.abs(i) * 1.1, 1.9, if i % 2 == 0 then alt else kem, if i % 2 == 0 then M.Metal else M.Marble, 1.1)
	end
	cift(function(q)
		local a = if q < 0 then "sol" else "sag"
		for i = 0, 3 do
			b:d(a .. "kol", V(q * (1.4 + i), 2.4 - i * 0.6, 1), V(q * (0.5 + i * 0.3), 1.2 - i * 0.25, 0.2), 8 - i, 3.4, if i % 2 == 0 then kem else kem2, M.Marble, 1.6)
		end
		b:s(a .. "kol", V(q * 1, 0, 0), V(q * 4, -11, 0), 4.4, ic, M.Slate)
		b:b(a .. "kol", 5.4, 5.4, 5.4, q * 2.4, -5, 0, kem, M.Marble, 0, 0, q * 0.25)
		b:s(a .. "dirsek", V(q * 4, 0, 0), V(q * 4, -11, -3), 3.8, ic, M.Slate)
		b:b(a .. "dirsek", 5, 7, 5, q * 4, -5, -1.4, kem, M.Marble, -0.25)
		b:b(a .. "dirsek", 5.3, 1, 5.3, q * 4, -8.6, -2.2, alt, M.Metal, -0.25)
		b:y(a .. "dirsek", 5.4, 4.4, 5.4, q * 4, -12.4, -3.4, kem2, M.Marble)
		for i = -2, 2 do
			b:e(a .. "dirsek", V(q * 4 + i * 1.1, -14, -4.4), V(q * 4 + i * 1.6, -18, -6), V(q * 4 + i * 1.4, -21, -4.6), 3, 1.2, 0.5, kem, M.Marble, alt)
		end
		b:s(a .. "but", V(0, 0, 0), V(0, -13, 0), 5, ic, M.Slate)
		b:b(a .. "but", 6, 8, 6, 0, -6, 0, kem, M.Marble)
		b:s(a .. "diz", V(0, 0, 0), V(0, -13, 0), 4.4, ic, M.Slate)
		b:b(a .. "diz", 5.4, 8, 5.4, 0, -6, 0, kem2, M.Marble)
		b:b(a .. "diz", 6.4, 2.4, 9.4, 0, -13, -1.6, kem, M.Marble)
	end)
	b:isikla("bas", 0, 8, -9, R("#ffc04a"), 60, 2.4)
	return b
end
Y.alazka = function()
	local b = yeni("anka")
	local kor, al, sari, koyu = R("#ff5a1c"), R("#d82a1a"), R("#ffc83a"), R("#8a1c14")
	b:k("govde", nil, 0, 7, 0)
	b:y("govde", 6, 6.4, 11, 0, 0, 0, al, M.Fabric)
	b:y("govde", 4.8, 4.6, 7, 0, -1, -2, kor, M.Fabric)
	b:y("govde", 2.8, 2, 3.4, 0, -0.6, -4.4, sari, M.Neon)
	b:k("boyun", "govde", 0, 1.4, -4.6)
	b:s("boyun", V(0, -0.6, 0.8), V(0, 3.6, -2.2), 3, al, M.Fabric)
	b:k("bas", "boyun", 0, 3.8, -2.4)
	b:y("bas", 2.9, 2.8, 3.6, 0, 0.4, -0.4, al, M.Fabric)
	b:e("bas", V(0, 0.6, -1.8), V(0, 1, -4), V(0, -1, -4.6), 3, 1.4, 0.4, R("#e8b04a"), M.Metal)
	b:b("bas", 0.9, 0.4, 2, 0, -0.3, -2.2, R("#b07a2a"), M.Metal)
	for i = 0, 6 do
		b:d("bas", V(0, 1.2, 0.2 + i * 0.16), V((i - 3) * 0.16, 1 - i * 0.05, 0.3 + i * 0.22), 4.6 - math.abs(i - 2) * 0.5, 0.8, if i % 2 == 0 then sari else kor, M.Neon, 0.3)
	end
	cift(function(q)
		b:y("bas", 0.5, 0.5, 0.5, q * 1.2, 0.8, -1.4, R("#fff2a0"), M.Neon)
		local a = if q < 0 then "sol" else "sag"
		b:k(a, "govde", q * 2.2, 1.6, -1.6)
		b:s(a, V(0, 0, 0), V(q * 8, 0.8, -0.8), 1.7, al, M.Fabric)
		for i = 0, 5 do
			b:d(a, V(q * (0.8 + i * 1.4), 0, 0), V(q * 0.12 * i, -0.1, 1), 7 + i * 0.6, 2, if i % 2 == 0 then kor else al, M.Fabric, 0.4)
			b:d(a, V(q * (0.8 + i * 1.4), 0.3, -0.4), V(q * 0.12 * i, 0, 1), 3.6, 1.8, sari, M.Fabric, 0.4)
		end
		b:k(a .. "2", a, q * 8, 0.8, -0.8)
		b:s(a .. "2", V(0, 0, 0), V(q * 8, 0, 1.6), 1.2, al, M.Fabric)
		for i = 0, 7 do
			local t = i / 7
			b:d(a .. "2", V(q * (0.4 + i * 1.05), 0, i * 0.2), V(q * (0.2 + t * 1.5), 0, 1), 8 + t * 4, 1.7, if i % 3 == 0 then sari elseif i % 3 == 1 then kor else koyu, if i % 3 == 0 then M.Neon else M.Fabric, 0.35)
		end
		b:k(a .. "ayak", "govde", q * 1.4, -2.4, 1.6)
		b:s(a .. "ayak", V(0, 0.4, 0), V(0, -2.8, -0.4), 0.9, R("#c08a2a"), M.Metal)
		for i = -1, 1 do
			b:e(a .. "ayak", V(0, -2.8, -0.4), V(i * 0.8, -3, -1.8), V(i * 1, -4.2, -2), 2, 0.5, 0.24, R("#c08a2a"), M.Metal)
		end
	end)
	b:k("kuyruk", "govde", 0, 0.4, 5)
	for i = -2, 2 do
		b:e("kuyruk", V(i * 0.5, 0, 0), V(i * 1.6, 2, 6), V(i * 3, -1.4, 14), 4, 1.2, 0.8, if i % 2 == 0 then kor else al, M.Fabric)
		b:d("kuyruk", V(i * 3, -1.3, 13.4), V(i * 0.2, -0.2, 1), 4, 2.4, sari, M.Neon, 0.5)
		b:y("kuyruk", 1.4, 0.5, 1.8, i * 3, -1.1, 13.4, R("#3dd6ff"), M.Neon)
	end
	b:isikla("govde", 0, 0, -4, kor, 54, 2.4)
	return b
end
Y.yumurta = function()
	local b = yeni("dur")
	b:k("govde", nil, 0, 6, 0)
	b:y("govde", 9, 12, 9, 0, 0, 0, R("#5a1c14"), M.CrackedLava)
	for i = 0, 7 do
		local a = i * 0.785
		b:b("govde", 0.6, 4.6, 0.6, math.cos(a) * 4.2, math.sin(i * 2) * 2, math.sin(a) * 4.2, R("#ffc83a"), M.Neon, 0, -a, 0.5)
		b:d("govde", V(math.cos(a) * 4, -5, math.sin(a) * 4), V(math.cos(a), 0.7, math.sin(a)), 4, 1.8, R("#ff5a1c"), M.Neon)
	end
	b:isikla("govde", 0, 2, 0, R("#ff8a1c"), 50, 3)
	return b
end

-- ══════════ ay canavarları ══════════
local AYR: { [string]: any } = {
	[""] = { kaya = R("#d8d2c8"), kaya2 = R("#a8a098"), mal = M.Slate, yuz = R("#efe6d2"), goz = R("#ff2a3c"), ic = R("#ff3a2c"), boynuz = R("#2a2030"), dis = R("#fff4e0") },
	buz = { kaya = R("#a8dcf4"), kaya2 = R("#6fb4dc"), mal = M.Ice, yuz = R("#e4f6ff"), goz = R("#38d8ff"), ic = R("#2fa8e8"), boynuz = R("#e8fbff"), dis = R("#f4fdff") },
	alev = { kaya = R("#3a2a28"), kaya2 = R("#5a3a30"), mal = M.Basalt, yuz = R("#2c2024"), goz = R("#ffb02e"), ic = R("#ff7a1c"), boynuz = R("#1c1418"), dis = R("#ffe9c0") },
	kum = { kaya = R("#d8a85a"), kaya2 = R("#b0803c"), mal = M.Sandstone, yuz = R("#c08a34"), goz = R("#3de8ff"), ic = R("#7a4a1c"), boynuz = R("#d8983a"), dis = R("#fff0d0") },
	lav = { kaya = R("#2c2428"), kaya2 = R("#4a3434"), mal = M.Basalt, yuz = R("#3a2c2e"), goz = R("#ff8a1c"), ic = R("#ff5a1a"), boynuz = R("#241c20"), dis = R("#ffb02e") },
	firtina = { kaya = R("#4a62a0"), kaya2 = R("#32487c"), mal = M.Slate, yuz = R("#3c5088"), goz = R("#bfe4ff"), ic = R("#5ab0ff"), boynuz = R("#2c3a68"), dis = R("#f0f6ff") },
	kuf = { kaya = R("#8ab03a"), kaya2 = R("#5c7c2c"), mal = M.Grass, yuz = R("#e8e0c0"), goz = R("#c8ff3a"), ic = R("#8ac020"), boynuz = R("#6a4a2c"), dis = R("#f6ffd8") },
	goz = { kaya = R("#5a2c78"), kaya2 = R("#3c1c54"), mal = M.Slate, yuz = R("#f4ecf4"), goz = R("#b03aff"), ic = R("#c65cff"), boynuz = R("#8a2a6a"), dis = R("#fff0fa") },
	ejder = { kaya = R("#e4e0d8"), kaya2 = R("#b8b4ac"), mal = M.Marble, yuz = R("#1c8a6a"), goz = R("#ffe14a"), ic = R("#2bf0a0"), boynuz = R("#c8922e"), dis = R("#fff4e0") },
	cark = { kaya = R("#2c2e38"), kaya2 = R("#44464f"), mal = M.Metal, yuz = R("#b87a2a"), goz = R("#fff0a0"), ic = R("#ffb02e"), boynuz = R("#8a5a24"), dis = R("#e8dcc0") },
	gonca = { kaya = R("#ff7ac0"), kaya2 = R("#e04a98"), mal = M.Fabric, yuz = R("#3a9a4a"), goz = R("#ffe14a"), ic = R("#8a1c50"), boynuz = R("#2c7a3a"), dis = R("#fff4d0") },
}
X.AYR = AYR
local function gozAy(z: any): Kur
	local b = yeni("ay")
	b:k("govde", nil, 0, 13.5, 0)
	b:k("cene", "govde", 0, 0, 0)
	b:y("govde", 43, 43, 43, 0, 0, 3, z.kaya, z.mal)
	b:y("govde", 34, 34, 30, 0, 0, -6, z.boynuz)
	b:y("govde", 28, 28, 30, 0, 0, -9, z.yuz)
	b:k("bebek", "govde", 0, 0, -9)
	b:y("bebek", 15, 15, 4, 0, 0, -14, z.goz, M.Neon)
	b:y("bebek", 12, 12, 4, 0, 0, -14.6, R("#6a1cb0"), M.Neon)
	b:y("bebek", 3.6, 11.4, 4, 0, 0, -15.3, SIYAH)
	for i = 0, 25 do
		local a = i / 26 * 6.283
		b:d(if math.sin(a) < 0 then "cene" else "govde", V(math.cos(a) * 16, math.sin(a) * 16, -15), V(-math.cos(a) * 0.7, -math.sin(a) * 0.7, -1), 4.6 + (i % 2) * 1.4, 1.8, z.dis)
	end
	for i = 0, 6 do
		local a = 3.5 + i / 6 * 2.4
		b:e("cene", V(math.cos(a) * 17, math.sin(a) * 17, -4), V(math.cos(a) * 26, math.sin(a) * 24, -10), V(math.cos(a) * 31, math.sin(a) * 18 - 5, -20 + (i % 2) * 7), 5, 4, 1.2, z.boynuz)
	end
	for i = 0, 8 do
		local a = 0.3 + i / 8 * 2.55
		b:d("govde", V(math.cos(a) * 20, math.sin(a) * 20, 0), V(math.cos(a), math.sin(a), 0), 6 + (i % 2) * 3, 3, z.kaya2, z.mal)
	end
	b:isikla("govde", 0, 0, -26, z.goz, 60, 2.6)
	return b
end
local function goncaAy(z: any): Kur
	local b = yeni("ay")
	b:k("govde", nil, 0, 13.5, 0)
	b:k("cene", "govde", 0, 0, 0)
	b:y("govde", 25, 25, 23, 0, 0, 0, z.ic)
	for h = 0, 2 do
		for i = 0, 6 + h do
			local n = 7 + h
			local a = i / n * 6.283 + h * 0.4
			local ad = "yap" .. h .. "_" .. i
			b:k(ad, "govde", math.cos(a) * (6 + h * 2.4), math.sin(a) * (6 + h * 2.4), -4 + h * 4)
			local u = 13 + h * 5
			local yn = V(math.cos(a), math.sin(a), -0.55 + h * 0.42).Unit
			local c = CFrame.lookAt(yn * u * 0.5, yn * u, V(0, 0, 1))
			ekle(b, ad, "y", V(9 + h, 1.6, u + 2), c, if h == 1 then R("#ffb0dc") elseif h == 0 then R("#ffd0ea") else z.kaya2, M.Fabric)
			ekle(b, ad, "y", V(2, 1.9, u), c, R("#ffe6f4"), M.Fabric)
		end
	end
	for i = 0, 17 do
		local a = i / 18 * 6.283
		b:d(if math.sin(a) < 0 then "cene" else "govde", V(math.cos(a) * 7.6, math.sin(a) * 7.6, -9.4), V(-math.cos(a) * 0.6, -math.sin(a) * 0.6, -1), 4.4, 1.5, z.dis)
	end
	b:y("govde", 9, 9, 4, 0, 0, -10, R("#40081f"))
	b:y("govde", 4, 4, 3, 0, 0, -11, z.goz, M.Neon)
	for i = 0, 5 do
		local a = i / 6 * 6.283 + 0.3
		b:e("cene", V(math.cos(a) * 8, math.sin(a) * 8, 4), V(math.cos(a) * 24, math.sin(a) * 20, 8), V(math.cos(a + 0.5) * 30, math.sin(a + 0.5) * 26, -8), 6, 2.6, 0.9, z.boynuz, M.Grass)
	end
	b:isikla("govde", 0, 0, -20, R("#ff8ac8"), 56, 2.2)
	return b
end
local function ayKur(tur: string): Kur
	local z = AYR[tur]
	if tur == "goz" then
		return gozAy(z)
	elseif tur == "gonca" then
		return goncaAy(z)
	end
	local b = yeni("ay")
	b:k("govde", nil, 0, 13.5, 0)
	b:k("cene", "govde", 0, -4, 2)
	b:y("govde", 44, 42, 42, 0, 1, 2, z.kaya, z.mal)
	b:y("govde", 32, 22, 26, 0, -7, -6, z.ic, M.Neon)
	-- kaya plakaları
	for i = 0, 13 do
		local a, e = i * 2.4, 0.15 + (i % 5) * 0.22
		local yn = V(math.cos(a) * math.cos(e), math.sin(e), math.abs(math.sin(a)) * math.cos(e) * 0.8 + 0.1).Unit
		b:b("govde", 9, 9, 6, yn.X * 19, 1 + yn.Y * 18, 2 + yn.Z * 18, if i % 2 == 0 then z.kaya2 else z.kaya, z.mal, a, a * 2, 0.3)
	end
	-- yüz
	b:y("govde", 30, 15, 12, 0, 6, -15, z.yuz, if tur == "cark" or tur == "kum" then M.Metal else nil)
	b:b("govde", 5, 10, 6, 0, 2.4, -19.6, z.yuz, nil, -0.3)
	cift(function(q)
		b:b("govde", 13, 4, 5, q * 7.6, 9.4, -20, z.yuz, nil, 0, q * 0.3, q * 0.42)
		b:y("govde", 8, 4.4, 3, q * 7.6, 5.6, -20, SIYAH, nil, 0, q * 0.3, q * 0.36)
		b:y("govde", 5, 2.8, 2.6, q * 7.4, 5.6, -20.8, z.goz, M.Neon, 0, q * 0.3, q * 0.36)
		b:y("govde", 8, 6, 8, q * 11.6, -0.6, -15.4, z.yuz)
		b:d("govde", V(q * 1.5, 1, -22), V(0, 1, 0), 2, 1.4, SIYAH)
	end)
	b:y("cene", 29, 12, 25, 0, -9.6, -8, z.kaya2, z.mal)
	b:y("cene", 24, 7, 10, 0, -9, -17, z.yuz)
	for i = 0, 9 do
		local t = (i - 4.5) / 4.5
		local x, zz = t * 12.4, -21.4 + t * t * 6
		b:d("govde", V(x, -1.6 - t * t * 0.4, zz), V(0, -1, -0.12), if i == 1 or i == 8 then 7 else 4.8 + (i % 2), 2.4, z.dis)
		b:d("cene", V(x * 0.94, -6, zz + 0.4), V(0, 1, -0.1), if i == 2 or i == 7 then 6 else 4 + (i % 2), 2.2, z.dis)
	end
	-- türe özel süs
	if tur == "" then
		cift(function(q)
			b:e("govde", V(q * 12, 15, -10), V(q * 25, 22, -8), V(q * 17, 36, -14), 6, 4.4, 1, z.boynuz, M.Slate)
			for i = 0, 3 do
				b:e("govde", V(q * 18, 8 - i * 4, -8), V(q * 29, 8 - i * 4.6, -14), V(q * 17, 4 - i * 4.4, -23), 4, 2.2, 0.7, z.boynuz, M.Slate)
			end
		end)
	elseif tur == "buz" then
		for i = 0, 12 do
			local a = -0.25 + i / 12 * 3.64
			b:d("govde", V(math.cos(a) * 18, 2 + math.sin(a) * 18, -2), V(math.cos(a), math.sin(a), -0.15), 11 + (i % 2) * 6, 4.6, if i % 2 == 0 then z.boynuz else z.kaya, M.Ice)
		end
		for i = 0, 6 do
			b:d("cene", V((i - 3) * 3.6, -13, -12), V((i - 3) * 0.06, -1, 0), 7 + (i % 2) * 4, 2, z.boynuz, M.Ice)
		end
	elseif tur == "alev" or tur == "lav" then
		cift(function(q)
			b:e("govde", V(q * 12, 14, -9), V(q * 33, 12, -6), V(q * 23, 37, -16), 7, 5.4, 1, z.boynuz, M.Basalt, z.goz)
			b:e("govde", V(q * 19, 0, -8), V(q * 30, -2, -12), V(q * 25, 8, -20), 4, 3, 0.9, z.boynuz, M.Basalt)
		end)
		for i = 0, 8 do
			local a = i / 9 * 3.14
			b:d("govde", V(math.cos(a) * 14, 17 + math.sin(a) * 4, 0), V(math.cos(a) * 0.4, 1, 0.3), 9 + (i % 3) * 3, 4, if i % 2 == 0 then z.goz else z.ic, M.Neon)
			b:b("govde", 1.4, 9, 1.4, math.cos(i * 2.1) * 19, -2 + (i % 3) * 5, -9 + (i % 4) * 5, z.ic, M.Neon, 0.6, i, 0.5)
		end
		if tur == "lav" then
			for i = 0, 2 do
				local a = 0.6 + i * 0.95
				b:s("govde", V(math.cos(a) * 16, 14 + math.sin(a) * 3, 6), V(math.cos(a) * 21, 25, 7), 9, z.kaya2, M.Basalt)
				b:s("govde", V(math.cos(a) * 20.6, 24.4, 7), V(math.cos(a) * 21, 25.4, 7), 6.4, z.dis, M.Neon)
			end
			for i = 0, 5 do
				b:s("cene", V((i - 2.5) * 4, -10, -18), V((i - 2.5) * 4, -17 - (i % 2) * 4, -17), 1.6, z.dis, M.Neon)
			end
		end
	elseif tur == "kum" then
		cift(function(q)
			b:e("govde", V(q * 10, 16, -10), V(q * 24, 18, -10), V(q * 15, 34, -14), 6, 4, 1.4, z.boynuz, M.Metal)
			b:b("govde", 5, 16, 3, q * 18, 0, -13, R("#3a8ac8"), M.Metal, 0, q * 0.6, 0)
			b:b("govde", 5.2, 2, 3.2, q * 18, 4, -13, z.boynuz, M.Metal, 0, q * 0.6, 0)
			b:b("govde", 5.2, 2, 3.2, q * 18, -3, -13, z.boynuz, M.Metal, 0, q * 0.6, 0)
		end)
		b:y("govde", 8, 8, 4, 0, 19, -15, z.goz, M.Neon)
		b:y("govde", 10, 10, 3, 0, 19, -14.4, z.boynuz, M.Metal)
		b:b("cene", 5, 11, 4, 0, -16, -16, z.boynuz, M.Metal)
	elseif tur == "firtina" then
		cift(function(q)
			b:e("govde", V(q * 10, 15, -8), V(q * 22, 19, -8), V(q * 19, 36, -12), 6, 3.6, 1.4, z.boynuz, M.Slate, z.goz)
			for _, w in { { 14, 20, 9, 30 }, { 18, 25, 28, 32 }, { 19.4, 29, 13, 38 } } do
				b:s("govde", V(q * w[1], w[2], -9), V(q * w[3], w[4], -12), 1.8, z.boynuz, M.Slate)
				b:y("govde", 2.4, 2.4, 2.4, q * w[3], w[4], -12, z.goz, M.Neon)
			end
			b:b("govde", 4.6, 2, 4.6, q * 14.4, 19.6, -9, R("#e8b04a"), M.Metal, 0, 0, q * 0.7)
		end)
		b:y("govde", 3.4, 3.4, 2, 0, 14, -20.6, z.goz, M.Neon)
		b:b("cene", 15, 2.4, 4, 0, -12, -18, R("#e8b04a"), M.Metal)
	elseif tur == "kuf" then
		for i = 0, 5 do
			local x, zz, h = (i - 2.5) * 6, -4 + (i % 2) * 8, 6 + (i % 3) * 4
			b:s("govde", V(x, 17 - math.abs(i - 2.5), zz), V(x * 1.1, 19 + h, zz), 3, R("#f4e8d0"))
			b:y("govde", 11 - (i % 2) * 3, 5, 11 - (i % 2) * 3, x * 1.1, 20 + h, zz, if i % 2 == 0 then R("#e0407a") else R("#ff7a5a"))
			b:y("govde", 2, 0.8, 2, x * 1.1 + 2, 22.2 + h, zz - 1, R("#fff0f6"), M.Neon)
		end
		cift(function(q)
			b:e("govde", V(q * 14, 11, -10), V(q * 25, 16, -12), V(q * 24, 30, -10), 5, 2.8, 1, z.boynuz, M.Wood)
			b:s("govde", V(q * 21, 18, -11), V(q * 30, 23, -14), 1.4, z.boynuz, M.Wood)
			b:e("cene", V(q * 12, -8, -12), V(q * 20, -14, -14), V(q * 14, -24, -8), 5, 2.4, 0.9, z.boynuz, M.Wood)
		end)
		for i = 0, 6 do
			b:s("govde", V((i - 3) * 4, -1, -21), V((i - 3) * 4, -7 - (i % 3) * 3, -21), 1.1, z.goz, M.Neon)
		end
	elseif tur == "cark" then
		for i = 0, 3 do
			b:s("govde", V((i - 1.5) * 7, 17, 4), V((i - 1.5) * 7.6, 30 - math.abs(i - 1.5) * 3, 4), 4.4, z.boynuz, M.Metal)
			b:s("govde", V((i - 1.5) * 7.6, 29 - math.abs(i - 1.5) * 3, 4), V((i - 1.5) * 7.6, 31 - math.abs(i - 1.5) * 3, 4), 5.6, z.yuz, M.Metal)
		end
		cift(function(q)
			local ad = if q < 0 then "disl" else "disr"
			b:k(ad, "govde", q * 23, 2, -4)
			b:s(ad, V(-1.4, 0, 0), V(1.4, 0, 0), 17, z.yuz, M.Metal)
			b:s(ad, V(-1.7, 0, 0), V(1.7, 0, 0), 9, z.kaya, M.Metal)
			b:y(ad, 4, 4, 4, q * 1.4, 0, 0, z.goz, M.Neon)
			for i = 0, 9 do
				local a = i / 10 * 6.283
				b:b(ad, 2.8, 3.4, 3, 0, math.cos(a) * 9.4, math.sin(a) * 9.4, z.boynuz, M.Metal, -a)
			end
		end)
		b:s("govde", V(0, 5.6, -21), V(0, 5.6, -24), 13, z.yuz, M.Metal)
		b:s("govde", V(0, 5.6, -24), V(0, 5.6, -24.4), 10.4, z.goz, M.Neon)
		b:b("govde", 0.8, 5, 0.6, 0, 7.6, -24.8, SIYAH)
		b:b("govde", 3.8, 0.8, 0.6, 1.6, 5.6, -24.8, SIYAH)
		for i = 0, 2 do
			b:b("govde", 44 - i * 3, 1.6, 1.6, 0, -4 + i * 9, -13 - i, z.boynuz, M.Metal, 0.1, 0, (i - 1) * 0.12)
		end
	elseif tur == "ejder" then
		b:k("boyun", "govde", 0, 16, -4)
		b:e("boyun", V(0, -4, 2), V(0, 12, 6), V(0, 18, -6), 6, 9, 6, z.yuz, M.Slate)
		b:y("boyun", 11, 9, 14, 0, 19, -11, z.yuz, M.Slate)
		b:y("boyun", 7, 5, 9, 0, 17.6, -19, z.yuz, M.Slate)
		cift(function(q)
			b:y("boyun", 2.4, 1.8, 1.8, q * 4.2, 21, -16, z.goz, M.Neon)
			b:e("boyun", V(q * 3, 22, -8), V(q * 9, 28, -4), V(q * 7, 35, 4), 5, 2.2, 0.6, z.boynuz, M.Metal)
			for i = 0, 3 do
				b:d("boyun", V(q * 2.6, 15.6, -16 - i * 2), V(0, -1, 0), 2, 1, z.dis)
			end
			local ad = if q < 0 then "kanl" else "kanr"
			b:k(ad, "govde", q * 12, 12, 8)
			for i = 0, 6 do
				local a = 0.15 + i * 0.22
				local yn = V(q * math.cos(a), math.sin(a), 0.2)
				b:s(ad, V(0, 0, 0), yn * (34 - i * 1.6), 1.7, z.boynuz, M.Metal)
				b:d(ad, yn * 6, yn, 27 - i * 1.4, 7, if i % 2 == 0 then z.yuz else z.ic, if i % 2 == 0 then M.Slate else M.Neon, 0.7)
			end
			for i = 0, 2 do
				b:e("govde", V(q * (6 + i * 3), 14, -17), V(q * (7 + i * 3), 16, -22), V(q * (6 + i * 3), 9, -23), 3, 1.8, 0.7, z.boynuz, M.Metal)
			end
		end)
	end
	for i = 0, 6 do -- çevresinde kopan taşlar
		local a = i / 7 * 6.283
		local ad = "tas" .. i
		b:k(ad, "govde", math.cos(a) * 29, math.sin(a * 2) * 9, math.sin(a) * 26 + 4)
		b:b(ad, 3 + i % 3, 2.6 + i % 2, 3, 0, 0, 0, if i % 2 == 0 then z.kaya else z.kaya2, z.mal, a, a, a)
	end
	b:isikla("govde", 0, -5, -26, z.goz, 60, 2.4)
	return b
end
X.ay = ayKur

-- ══════════ yavru ejder, tren, roket ══════════
local EJ = { { R("#ff7a2a"), R("#ffd27a") }, { R("#3aa0ff"), R("#c0ecff") }, { R("#4ac85a"), R("#e0ffb0") }, { R("#a05aff"), R("#f0d0ff") }, { R("#e8b83a"), R("#fff4c0") } }
--- 1..5 renkli yavru ejder
function X.ejder(no: number): Kur
	local r = EJ[(no - 1) % #EJ + 1]
	local b = yeni("ejder")
	b:k("govde", nil, 0, 0, 0)
	b:y("govde", 1.5, 1.4, 2.2, 0, 0, 0, r[1])
	b:y("govde", 1.1, 1.1, 1.7, 0, -0.2, -0.1, r[2])
	b:k("bas", "govde", 0, 0.6, -1)
	b:y("bas", 1.4, 1.2, 1.4, 0, 0.3, -0.3, r[1])
	b:y("bas", 0.9, 0.6, 0.8, 0, 0.1, -0.9, r[2])
	cift(function(q)
		b:y("bas", 0.36, 0.46, 0.2, q * 0.4, 0.5, -0.86, SIYAH)
		b:y("bas", 0.14, 0.16, 0.1, q * 0.36, 0.6, -0.97, R("#ffffff"), M.Neon)
		b:e("bas", V(q * 0.4, 0.7, 0), V(q * 0.7, 1.1, 0.2), V(q * 0.6, 1.5, 0.5), 2, 0.26, 0.12, r[2])
		local a = if q < 0 then "sol" else "sag"
		b:k(a, "govde", q * 0.6, 0.5, 0)
		b:s(a, V(0, 0, 0), V(q * 1.7, 0.7, 0), 0.2, r[1])
		for i = 0, 2 do
			b:d(a, V(q * (0.3 + i * 0.6), 0.1 + i * 0.22, 0), V(q * 0.25 * i, -0.15, 1), 1.5, 0.8, r[2], nil, 0.1)
		end
	end)
	for i = 0, 3 do
		b:d("govde", V(0, 0.6 - i * 0.06, -0.7 + i * 0.5), V(0, 1, 0.5), 0.44, 0.3, r[2])
	end
	b:k("kuyruk", "govde", 0, 0, 1)
	b:e("kuyruk", V(0, 0, 0), V(0, -0.2, 1), V(0, 0.5, 1.9), 3, 0.6, 0.2, r[1])
	b:d("kuyruk", V(0, 0.4, 1.8), V(0, 0.5, 1), 0.7, 0.6, r[2])
	return b
end
--- tren araçları: 1 lokomotif, 2..4 vagon. Raydan 1.1 birim yukarısı y=0
function X.vagon(no: number): Kur
	local b = yeni("tren")
	b:k("govde", nil, 0, 0, 0)
	local kir, kr2, alt, koyu, ah = R("#a8322a"), R("#7a2420"), R("#e8b04a"), R("#23252e"), R("#7a4a2c")
	b:b("govde", 7.6, 1, 24, 0, 2.2, 0, koyu, M.Metal)
	local function teker(z: number, cap: number)
		cift(function(q)
			local ad = `t{math.floor(z * 10)}{q}`
			b:k(ad, "govde", q * 2.9, cap / 2, z)
			b:s(ad, V(-0.4, 0, 0), V(0.4, 0, 0), cap, koyu, M.Metal)
			b:s(ad, V(-0.46, 0, 0), V(0.46, 0, 0), cap * 0.74, kir, M.Metal)
			b:b(ad, 0.96, cap * 0.7, 0.4, 0, 0, 0, alt, M.Metal)
			b:b(ad, 0.96, 0.4, cap * 0.7, 0, 0, 0, alt, M.Metal)
		end)
	end
	if no == 1 then
		b:s("govde", V(0, 6, -13), V(0, 6, 3.6), 6.6, koyu, M.Metal)
		b:s("govde", V(0, 6, -13.6), V(0, 6, -12.4), 7, alt, M.Metal)
		for i = 0, 2 do
			b:s("govde", V(0, 6, -9 + i * 5), V(0, 6, -8.4 + i * 5), 6.9, alt, M.Metal)
		end
		b:y("govde", 4, 4, 1.4, 0, 6, -13.8, koyu, M.Metal)
		-- ejder başı burun
		b:y("govde", 4.4, 3, 5, 0, 6.6, -15.6, kir, M.Metal)
		b:y("govde", 3, 1.8, 4, 0, 6, -18.4, kir, M.Metal)
		b:b("govde", 2.4, 0.4, 3.4, 0, 5.2, -18, R("#ffc04a"), M.Neon)
		cift(function(q)
			b:y("govde", 1, 0.8, 0.8, q * 1.6, 7.6, -17.4, R("#fff2b0"), M.Neon)
			b:e("govde", V(q * 1.6, 8, -15), V(q * 3.4, 9.6, -13), V(q * 2.8, 12, -10), 4, 1, 0.3, alt, M.Metal)
			for i = 0, 2 do
				b:d("govde", V(q * 1.1, 5.5, -17.2 - i), V(0, -1, 0), 0.9, 0.5, KEMIK)
			end
			b:b("govde", 0.5, 0.5, 15, q * 3.7, 3.2, -4, alt, M.Metal)
		end)
		b:s("govde", V(0, 8.6, -9.6), V(0, 13, -9.6), 2.2, koyu, M.Metal)
		b:s("govde", V(0, 12.6, -9.6), V(0, 13.6, -9.6), 3.4, alt, M.Metal)
		b:y("govde", 2.8, 2.8, 2.8, 0, 9.4, -3.6, alt, M.Metal)
		b:b("govde", 7.8, 7, 7, 0, 6.2, 7.4, kir, M.Metal)
		b:b("govde", 6, 2.4, 7.2, 0, 8, 7.4, R("#ffe2a0"), M.Neon)
		b:b("govde", 8.8, 0.7, 9, 0, 10.6, 7.4, kr2, M.Metal)
		b:b("govde", 7.6, 0.6, 7.2, 0, 3.4, 7.4, alt, M.Metal)
		for i = 0, 3 do
			b:b("govde", 6.6 - i, 0.5, 0.8, 0, 1.6 - i * 0.3, -14.6 - i * 0.8, alt, M.Metal)
		end
		teker(-9, 3)
		teker(-4.6, 4.2)
		teker(0.4, 4.2)
		teker(6, 4.2)
		b:isikla("govde", 0, 7, -22, R("#ffe2a0"), 60, 2.6)
	else
		b:b("govde", 7.8, 0.4, 24, 0, 2.9, 0, ah, M.WoodPlanks)
		if no == 4 then -- açık seyir vagonu
			b:b("govde", 0.3, 0.3, 23.6, -3.7, 5.6, 0, alt, M.Metal)
			b:b("govde", 0.3, 0.3, 23.6, 3.7, 5.6, 0, alt, M.Metal)
			for i = -4, 4 do
				cift(function(q)
					b:b("govde", 0.3, 2.6, 0.3, q * 3.7, 4.3, i * 2.9, kir, M.Metal)
				end)
			end
			for i = -3, 3, 2 do
				b:b("govde", 5.6, 0.4, 1.6, 0, 4.2, i * 2.8, ah, M.Wood)
				b:b("govde", 5.6, 1.6, 0.3, 0, 5.1, i * 2.8 + 0.8, ah, M.Wood)
			end
			for i = -1, 1, 2 do
				b:s("govde", V(0, 3, i * 11), V(0, 9, i * 11), 0.3, koyu, M.Metal)
				b:y("govde", 1.2, 1.4, 1.2, 0, 9, i * 11, R("#ffe2a0"), M.Neon)
			end
		else
			cift(function(q)
				b:b("govde", 0.4, 2.2, 24, q * 3.7, 4.2, 0, kir, M.Metal)
				b:b("govde", 0.44, 0.4, 24, q * 3.7, 5.4, 0, alt, M.Metal)
				b:b("govde", 0.4, 0.9, 24, q * 3.7, 9.8, 0, kir, M.Metal)
				for i = -3, 3 do
					if i ~= 0 or q < 0 then
						b:b("govde", 0.42, 4.2, 0.6, q * 3.7, 7.4, i * 3.9, kr2, M.Metal)
					end
				end
				local c = b:b("govde", 0.16, 3.6, 23.6, q * 3.7, 7.5, 0, R("#bfe4ff"), M.Glass)
				c.say = 0.72
			end)
			b:b("govde", 7.8, 7.2, 0.4, 0, 6.6, -11.9, kr2, M.Metal)
			b:b("govde", 7.8, 7.2, 0.4, 0, 6.6, 11.9, kr2, M.Metal)
			b:b("govde", 8.8, 0.7, 25, 0, 10.5, 0, kr2, M.Metal)
			b:b("govde", 5, 0.6, 24.4, 0, 11, 0, koyu, M.Metal)
			for i = -2, 2 do
				b:b("govde", 2.2, 0.4, 2, -2.4, 4.2, i * 4.2, R("#3a5a8a"), M.Fabric)
				b:b("govde", 2.2, 2, 0.4, -2.4, 5.3, i * 4.2 + 1, R("#3a5a8a"), M.Fabric)
				b:b("govde", 2.2, 0.4, 2, 2.4, 4.2, i * 4.2, R("#3a5a8a"), M.Fabric)
				b:b("govde", 2.2, 2, 0.4, 2.4, 5.3, i * 4.2 + 1, R("#3a5a8a"), M.Fabric)
				b:y("govde", 0.9, 0.9, 0.9, 0, 9.6, i * 4.6, R("#ffe2a0"), M.Neon)
			end
			b:isikla("govde", 0, 8.6, 0, R("#ffdca0"), 24, 1)
		end
		teker(-8.6, 3)
		teker(-5, 3)
		teker(5, 3)
		teker(8.6, 3)
	end
	return b
end
function X.roket(): Kur
	local b = yeni("roket")
	local ak, kir, met, cam = R("#f0ecE4"), R("#d84a2c"), R("#8a94a8"), R("#5ad0ff")
	b:k("govde", nil, 0, 0, 0)
	b:s("govde", V(0, 6, 0), V(0, 44, 0), 13, ak, M.Metal)
	b:s("govde", V(0, 12, 0), V(0, 15, 0), 13.3, kir, M.Metal)
	b:s("govde", V(0, 34, 0), V(0, 37, 0), 13.3, kir, M.Metal)
	for i = 0, 5 do
		b:s("govde", V(0, 44 + i * 2.4, 0), V(0, 46.6 + i * 2.4, 0), 12.6 - i * i * 0.36 - i * 0.5, if i > 3 then kir else ak, M.Metal)
	end
	b:d("govde", V(0, 57, 0), V(0, 1, 0), 9, 2.4, met, M.Metal)
	for i = 0, 2 do
		b:s("govde", V(0, 40 - i * 8, -6), V(0, 40 - i * 8, -7), 4, met, M.Metal)
		b:s("govde", V(0, 40 - i * 8, -6.6), V(0, 40 - i * 8, -7.2), 2.8, cam, M.Neon)
	end
	b:s("govde", V(0, 2, 0), V(0, 7, 0), 9, met, M.Metal)
	for i = 0, 3 do
		local a = i * 1.5708 + 0.785
		local x, z = math.cos(a), math.sin(a)
		b:s("govde", V(x * 8, 2, z * 8), V(x * 8, 27, z * 8), 5, met, M.Metal)
		b:d("govde", V(x * 8, 26.6, z * 8), V(-x * 0.15, 1, -z * 0.15), 6, 4.4, kir, M.Metal)
		b:s("govde", V(x * 8, 0, z * 8), V(x * 8, 2.4, z * 8), 3.6, SIYAH, M.Metal)
		b:b("govde", 0.8, 12, 8, x * 12, 6.4, z * 12, kir, M.Metal, 0, -a + 1.5708, 0)
	end
	return b
end

-- ══════════ kurulum ve duruş ══════════
export type Rig = { model: Model, parca: { BasePart }, kem: { any }, W: { CFrame }, r: { CFrame }, pk: { number }, pc: { CFrame }, no: { [string]: number }, olc: number, anim: string, renk: { Color3 }, cik: { CFrame } }
function X.kur(b: Kur, olc: number?, ad: string?): Rig
	local s = olc or 1
	local m = Instance.new("Model")
	m.Name = ad or b.anim
	local rig = { model = m, parca = {}, kem = {}, W = {}, r = {}, pk = {}, pc = {}, no = b.no, olc = s, anim = b.anim, renk = {}, cik = {} }
	for i, k in b.kem do
		rig.kem[i] = { ust = k.ust, c = C(k.c.Position * s) }
		rig.r[i] = CFrame.identity
		rig.W[i] = CFrame.identity
	end
	for i, p in b.par do
		local q: BasePart
		if p.t == "w" then
			q = Instance.new("CornerWedgePart")
		else
			local w = Instance.new("Part")
			if p.t == "s" then
				w.Shape = Enum.PartType.Cylinder
			elseif p.t == "y" then
				local sm = Instance.new("SpecialMesh")
				sm.MeshType = Enum.MeshType.Sphere
				sm.Parent = w
			end
			q = w
		end
		q.Anchored = true
		q.CanCollide, q.CanTouch, q.CanQuery = false, false, false
		q.Size = p.b * s
		q.Color = p.r
		q.Material = p.m
		q.CastShadow = p.b.Magnitude * s > 1.6
		if p.say then
			q.Transparency = p.say
		end
		q.Parent = m
		rig.parca[i] = q
		rig.pk[i] = p.k
		rig.pc[i] = C(p.c.Position * s) * p.c.Rotation
		rig.renk[i] = p.r
	end
	for _, l in b.isik do
		local a = Instance.new("Part")
		a.Size = V(0.4, 0.4, 0.4)
		a.Transparency = 1
		a.Anchored = true
		a.CanCollide, a.CanTouch, a.CanQuery = false, false, false
		local pl = Instance.new("PointLight")
		pl.Color, pl.Range, pl.Brightness = l.r, math.min(60, l.m * math.max(0.7, s)), l.g
		pl.Parent = a
		a.Name = "Isik"
		a.Parent = m
		table.insert(rig.parca, a)
		table.insert(rig.pk, l.k)
		table.insert(rig.pc, C(l.c.Position * s))
		table.insert(rig.renk, l.r)
	end
	return rig :: any
end
--- kemik dönüşlerinden parça konumlarını hesapla
function X.durus(rig: Rig, kok: CFrame): { CFrame }
	local W, r, kem = rig.W, rig.r, rig.kem
	for i, k in kem do
		W[i] = (if k.ust == 0 then kok else W[k.ust]) * k.c * r[i]
	end
	local o, pk, pc = rig.cik, rig.pk, rig.pc
	for i = 1, #pk do
		o[i] = W[pk[i]] * pc[i]
	end
	return o
end
function X.dondur(rig: Rig, ad: string, c: CFrame)
	local n = rig.no[ad]
	if n then
		rig.r[n] = c
	end
end
return X
