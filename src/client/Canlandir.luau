--!strict
-- Canlılar: yaratık ve dev gövdeleri, kemik canlandırması, can çubukları, köylü işaretleri, yerdeki eşyalar, ejderler
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local K = require(script.Parent:WaitForChild("Arayuz"):WaitForChild("Kit") :: ModuleScript) :: any
local F = require(script.Parent:WaitForChild("Efekt") :: ModuleScript) :: any
local Ses = require(script.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local Run = game:GetService("RunService")
local CS = game:GetService("CollectionService")
local Players = game:GetService("Players")
local O, X, E = I.O, I.X, I.E
local smooth = O.smooth :: (number, number, number) -> number
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local sin, cos, abs, max, min, clamp, pi = math.sin, math.cos, math.abs, math.max, math.min, math.clamp, math.pi
local N = {}
local KOK = Instance.new("Folder")
KOK.Name = "Govdeler"
KOK.Parent = workspace
type Can = any
local canlar: { [any]: Can } = {}
local idler: { [number]: Can } = {}
I.canliBul = function(id: number): Can?
	return idler[id]
end
I.canlar = canlar
local D = X.dondur :: (any, string, CFrame) -> ()

-- ── canlandırma ──
--- vuruş eğrisi: (geri çekilme, savurma)
local function darbe(g: number, T: number): (number, number)
	local q = smooth(0, T * 0.75, g) * (1 - smooth(T - 0.09, T + 0.03, g))
	local v = smooth(T - 0.09, T + 0.03, g) * (1 - smooth(T + 0.28, T + 0.75, g))
	return q, v
end
local CAN: { [string]: (any, Can, number) -> () } = {}
-- dev saldırıları → duruş sınıfı ve vuruş anı
local DURUS: { [string]: { any } } = {
	ez = { "iki", 1.1 }, kuyruk = { "don", 1.3 }, isir = { "isir", 1.2 }, nefes = { "agiz", 1 }, isin = { "agiz", 1.2 }, tukur = { "agiz", 0.8 }, ulu = { "ulu", 0.7 }, ofke = { "ulu", 0.8 }, giris = { "ulu", 1.2 },
	bic = { "savur", 1.1, 1.1 }, hilal = { "savur", 0.9, 0.8 }, savur = { "savur", 1, 2 }, tirnak = { "savur", 1, 0.9 }, seri = { "savur", 0.6, 0.52 }, avuc = { "iki", 1.4 }, firlat = { "iki", 1 }, kok = { "iki", 0.9 },
	hucum = { "atil", 0.9 }, hamle = { "atil", 1 }, atil = { "atil", 0.9 }, taht = { "diz", 1 }, golge = { "diz", 0.5 }, kon = { "diz", 1 },
}
local function devDurus(e: Can): (string, number, number)
	local d = DURUS[e.k]
	if d then
		return d[1], d[2], d[3] or 99
	end
	return if e.k == "dur" or e.k == "" then "" else "cagir", 1, 99
end

local function insan(r: any, e: Can, t: number)
	local h, f = e.hiz, e.faz
	local s, c = sin(f), cos(f)
	local tur = r.anim
	local bk, dz = 0.75 * h, 0.95 * h
	local gx, gy, gz, bx, by = sin(t * 1.7) * 0.025 - 0.1 * h, 0, 0, 0, 0
	local kl, kr, kly, krz, dl, dr = -s * 0.6 * h, s * 0.6 * h, -0.08, 0.08, 0.25, 0.25
	local ky, kyaw = -abs(c) * 0.12 * h * r.olc, 0
	local bl, br, zl, zr = s * bk, -s * bk, -max(0, -c) * dz, -max(0, c) * dz
	if tur == "curuk" then
		kl, kr = 1.25 + sin(t * 1.3) * 0.12, 1.35 + sin(t * 1.5 + 1) * 0.12
		dl, dr = 0.2, 0.1
		gz = sin(f) * 0.08 * h + sin(t) * 0.03
		bx = 0.1 + sin(t * 0.8) * 0.08
	elseif tur == "okcu" then
		kl = 0.7
	elseif tur == "dev2" or tur == "bekci" then
		gz = s * 0.05 * h
		gy = c * 0.09 * h
		ky *= 3
	end
	local g = e.gec
	if e.k == "vur" then
		local q, v = darbe(g, e.sure - 0.35)
		if tur == "bekci" then
			kl, kr = q * 2.8 + v * 0.5, q * 2.8 + v * 0.5
			gx = q * 0.25 - v * 0.6
		else
			kr = kr + q * 1.5 - v * 0.9
			kl = kl + q * 0.7 - v * 0.6
			gx += q * 0.18 - v * 0.35
			gy = -q * 0.3 + v * 0.3
		end
	elseif e.k == "at" then
		local q, v = darbe(g, 0.45)
		kl, kr, gy = 1.55 * max(q, v), 1.5 * q + 0.8 * v, 0.5 * max(q, v)
		dr = 1.6 * q
	elseif e.dev then
		local d, T, P = devDurus(e)
		if d == "iki" then
			local q, v = darbe(g, T)
			kl, kr = kl + q * 2.9 + v * 0.7, kr + q * 2.9 + v * 0.7
			gx += q * 0.24 - v * 0.62
			bl, br = bl + v * 0.4, br + v * 0.4
			ky -= v * 1.2 * r.olc
		elseif d == "savur" then
			local z = g
			local tek = false
			if g > T + P * 0.55 and g < e.sure - 0.5 then
				local n = math.floor((g - T - P * 0.55) / P) + 1
				z = T + (g - T - n * P)
				tek = n % 2 == 1
			end
			local q, v = darbe(z, T)
			if tek then
				kl += q * 1.9 + v * 1
				kly = -0.1 - q * 1.2 + v * 0.7
				gy = q * 0.6 - v * 0.8
			else
				kr += q * 1.9 + v * 1
				krz = 0.1 + q * 1.2 - v * 0.7
				gy = -q * 0.6 + v * 0.8
			end
			gx -= v * 0.25
		elseif d == "don" then
			local q = smooth(T - 0.35, T + 0.5, g)
			kyaw = q * 2 * pi
			gx = -0.2 * (1 - q)
		elseif d == "isir" then
			local q, v = darbe(g % 2.2, T)
			gx += q * 0.3 - v * 0.7
			bx = q * 0.4 - v * 0.1
			D(r, "cene", A(-(q + smooth(T - 0.3, T, g)) * 0.6 * (1 - v), 0, 0))
		elseif d == "agiz" then
			local q = smooth(0.1, T, g) * (1 - smooth(e.sure - 0.5, e.sure, g))
			gx += 0.22 * q * (1 - smooth(T - 0.1, T + 0.1, g)) - 0.32 * q * smooth(T - 0.1, T + 0.1, g)
			kl, kr, kly, krz = kl - 0.5 * q, kr - 0.5 * q, -0.5 * q, 0.5 * q
			by = sin(g * 2.2) * 0.25 * q
			D(r, "cene", A(-0.65 * q, 0, 0))
		elseif d == "ulu" then
			local q = smooth(0.1, T, g) * (1 - smooth(e.sure - 0.5, e.sure, g))
			gx += 0.38 * q
			bx = 0.65 * q + sin(t * 34) * 0.02 * q
			kl, kr, kly, krz = -0.5 * q, -0.5 * q, -1 * q, 1 * q
			D(r, "cene", A(-0.7 * q, 0, 0))
		elseif d == "atil" then
			local q = smooth(0, T, g) * (1 - smooth(e.sure - 0.4, e.sure, g))
			gx = -0.65 * q
			kl, kr = -0.9 * q, 1.5 * q
			bx = 0.4 * q
		elseif d == "diz" then
			local q = smooth(0.1, T, g) * (1 - smooth(e.sure - 0.6, e.sure, g))
			bl, zl, br, zr = 1.4 * q, -1.5 * q, -0.1 * q, -1.45 * q
			ky = -2.1 * r.olc * q * (e.boy / 40)
			gx, bx = -0.25 * q, -0.3 * q
			kl, kr = 0.7 * q, 1 * q
		elseif d == "cagir" then
			local q = smooth(0.1, T, g) * (1 - smooth(e.sure - 0.6, e.sure, g))
			kl, kr, kly, krz = 1.9 * q + sin(t * 3) * 0.1, 1.9 * q + sin(t * 3 + 1) * 0.1, -0.7 * q, 0.7 * q
			gx, bx = 0.18 * q, 0.35 * q
			dl, dr = 0.5 * q, 0.5 * q
		end
	end
	if e.sersem > 0 then
		gx, gz = -0.4 + sin(t * 3) * 0.06, sin(t * 2.3) * 0.12
		bx, by = -0.45, sin(t * 2) * 0.3
		kl, kr = 0.35, 0.3
	end
	D(r, "kalca", C(0, ky, 0) * A(0, kyaw, 0))
	D(r, "govde", A(gx, gy, gz))
	D(r, "bas", A(bx - gx * 0.5, by - gy * 0.6, 0))
	D(r, "solkol", A(kl, 0, kly))
	D(r, "sagkol", A(kr, 0, krz))
	D(r, "soldirsek", A(dl, 0, 0))
	D(r, "sagdirsek", A(dr, 0, 0))
	D(r, "solbut", A(bl, 0, 0))
	D(r, "sagbut", A(br, 0, 0))
	D(r, "soldiz", A(zl, 0, 0))
	D(r, "sagdiz", A(zr, 0, 0))
	if e.dev then
		local kq = if e.k == "kuyruk" then smooth(0.2, 1, g) * (1 - smooth(1.9, 2.5, g)) else 0
		for i = 1, 6 do
			D(r, "ku" .. i, A(sin(t * 1.4 - i * 0.5) * 0.04, sin(t * 1.1 - i * 0.55 + f * 0.5) * (0.12 + h * 0.08) + kq * 0.32, 0))
		end
		for i = 0, 3 do
			D(r, "pel" .. i, A(-0.08 - h * 0.14 - sin(t * 2.2 - i * 0.8) * 0.07, sin(t * 1.6 - i) * 0.04, 0))
		end
		local ac = if e.k == "yurek" then smooth(0.4, 1.4, g) * (1 - smooth(e.sure - 0.7, e.sure, g)) else 0
		D(r, "kapakl", A(0, -1.7 * ac, 0))
		D(r, "kapakr", A(0, 1.7 * ac, 0))
		for i = 1, 7 do
			D(r, "goz" .. i, A(sin(t * 0.9 + i) * 0.2, sin(t * 1.3 + i * 2) * 0.35, 0))
		end
		if DURUS[e.k] == nil or (DURUS[e.k][1] ~= "isir" and DURUS[e.k][1] ~= "agiz" and DURUS[e.k][1] ~= "ulu") then
			D(r, "cene", A(-0.05 - max(0, sin(t * 1.1)) * 0.06, 0, 0))
		end
	end
end
CAN.curuk, CAN.okcu, CAN.bekci, CAN.dev2 = insan, insan, insan, insan

function CAN.agci(r, e, t)
	local h, f, g = e.hiz, e.faz * 1.4, e.gec
	local z = if e.k == "zipla" then 1 else 0
	local cek = z * smooth(0, 0.22, g) * (1 - smooth(0.24, 0.3, g))
	local uc = z * smooth(0.24, 0.34, g) * (1 - smooth(0.62, 0.8, g))
	D(r, "govde", C(0, (-0.7 * cek + 0.2 * abs(sin(f)) * h + sin(t * 2) * 0.05) * r.olc, 0) * A(0.45 * uc - 0.15 * cek, 0, 0))
	D(r, "bas", A(sin(t * 3) * 0.05 + uc * 0.4, sin(t * 1.3) * 0.12, 0))
	D(r, "karin", A(-0.1 + sin(t * 1.8) * 0.06 - uc * 0.3, 0, 0))
	for i = 0, 3 do
		local p = f + i * pi * 0.5 + (i % 2) * pi
		local s, k = sin(p), max(0, cos(p))
		D(r, "l" .. i, A(0, s * 0.4 * h, -k * 0.4 * h - uc * 0.5 + cek * 0.3))
		D(r, "r" .. i, A(0, s * 0.4 * h, k * 0.4 * h + uc * 0.5 - cek * 0.3))
	end
end
function CAN.fitil(r, e, t)
	local f, h = e.faz * 1.3, e.hiz
	local q = if e.k == "fitil" then e.gec / 1.15 else 0
	local tit = q * sin(t * 60) * 0.1
	D(r, "govde", C(tit * r.olc, (abs(sin(f)) * 0.5 * h + q * 0.5) * r.olc, tit) * A(-0.12 * h, 0, sin(f) * 0.14 * h))
	D(r, "sol", A(sin(f) * 0.9 * h, 0, 0))
	D(r, "sag", A(-sin(f) * 0.9 * h, 0, 0))
	e.buyu = 1 + q * 0.35 * (1 + sin(t * 30) * 0.15)
end
function CAN.kandil(r, e, t)
	local q, v = 0, 0
	if e.k == "at" then
		q, v = darbe(e.gec, 0.45)
	end
	D(r, "govde", C(0, (sin(t * 1.6) * 0.5 + 0.4) * r.olc, 0) * A(-0.18 * e.hiz - v * 0.3 + q * 0.2, 0, sin(t) * 0.05))
	D(r, "bas", A(sin(t * 0.9) * 0.08, sin(t * 0.7) * 0.2, 0))
	D(r, "kol", A(0.3 + q * 1.6 + v * 0.6 + sin(t * 1.4) * 0.1, 0, 0))
	D(r, "kol2", A(0.5 + sin(t * 1.2) * 0.15 + v * 0.8, 0, 0))
	D(r, "fener", A(-0.3 - q * 1.2 + sin(t * 2.2) * 0.2, 0, sin(t * 1.8) * 0.15))
	for i = 0, 5 do
		D(r, "etek" .. i, A(sin(t * 2.4 + i * 1.1) * 0.22 + e.hiz * 0.4, 0, cos(t * 2 + i) * 0.18))
	end
end
function CAN.ifrit(r, e, t)
	local q, v = 0, 0
	if e.k == "at" then
		q, v = darbe(e.gec, 0.45)
	end
	D(r, "govde", C(0, (sin(t * 2.6) * 0.3 + 0.3) * r.olc, 0) * A(-0.2 * e.hiz + q * 0.3 - v * 0.5, t * 0 + sin(t) * 0.1, 0))
	D(r, "bas", A(sin(t * 1.7) * 0.08, 0, sin(t * 1.3) * 0.08))
	D(r, "sol", A(q * 2.4 + v * 0.8 + sin(t * 2) * 0.2, 0, -0.2))
	D(r, "sag", A(q * 2.4 + v * 0.8 - sin(t * 2) * 0.2, 0, 0.2))
end
function CAN.dort(r, e, t)
	local f, h = e.faz, e.hiz
	local kos = smooth(0.75, 1.1, h)
	local s = sin(f)
	local q, v = 0, 0
	if e.k == "vur" then
		q, v = darbe(e.gec, 0.42)
	end
	local a = 0.8 * h
	D(r, "govde", C(0, abs(cos(f)) * 0.25 * h * r.olc, 0) * A(-sin(f * 2) * 0.05 * h - v * 0.2 + q * 0.12, 0, 0))
	local ot = if h < 0.05 and not e.dev and sin(t * 0.35 + e.id) > 0.35 then 1 else 0
	e.ot = (e.ot or 0) + (ot - (e.ot or 0)) * 0.06
	D(r, "bas", A(-0.75 * e.ot + sin(f * 2) * 0.08 * h + sin(t * 1.1) * 0.04 - v * 0.6 + q * 0.3, sin(t * 0.6 + e.id) * 0.3 * (1 - h) * (1 - e.ot), 0))
	D(r, "os", A(s * a, 0, 0))
	D(r, "od", A((if kos > 0.5 then sin(f + 0.5) else -s) * a, 0, 0))
	D(r, "as", A(-(if kos > 0.5 then sin(f + 0.3) else s) * a, 0, 0))
	D(r, "ad", A((if kos > 0.5 then -sin(f + 0.8) else s) * a, 0, 0))
end
function CAN.kus(r, e, t)
	local f, h = e.faz * 1.6, e.hiz
	local kac = smooth(0.6, 1, h)
	D(r, "govde", C(0, abs(sin(f)) * 0.3 * h * r.olc, 0) * A(-0.1 * h, 0, sin(f) * 0.16 * h))
	local gg = max(0, sin(t * 0.8 + e.id) - 0.55) * 2.2 * (1 - h)
	D(r, "bas", C(0, 0, -abs(sin(f)) * 0.14 * h) * A(-gg * 1.3 * abs(sin(t * 7)), sin(t * 0.9) * 0.4 * (1 - gg), 0))
	D(r, "sol", A(0, 0, -kac * (0.8 + sin(t * 30) * 0.7)))
	D(r, "sag", A(0, 0, kac * (0.8 + sin(t * 30) * 0.7)))
	D(r, "os", A(sin(f) * 0.9 * h, 0, 0))
	D(r, "od", A(-sin(f) * 0.9 * h, 0, 0))
end
function CAN.devdort(r, e, t)
	local f, h, g = e.faz, e.hiz, e.gec
	local s = sin(f)
	local gx, gy, bx, cen, ky, onk = -sin(f * 2) * 0.03 * h, 0, sin(t * 0.9) * 0.05, 0.05, abs(cos(f)) * 0.5 * h, 0
	local k = e.k
	if k == "ez" then
		local q, v = darbe(g, 1)
		gx, onk, bx, ky = q * 0.5 - v * 0.16, q * 1.1, q * 0.2 - v * 0.2, q * 2 - v
	elseif k == "nefes" or k == "alev" or k == "dalga" then
		local q = smooth(0.1, 0.9, g) * (1 - smooth(e.sure - 0.4, e.sure, g))
		cen, bx = 0.7 * q, 0.35 * q * (1 - smooth(0.85, 1, g)) - 0.2 * q
		gy = sin(g * 2.4) * 0.15 * q
	elseif k == "hucum" then
		local q = 1 - smooth(0.8, 0.95, g)
		bx, gx = -0.5, q * 0.1 - 0.06
		if q > 0.5 then
			onk = max(0, sin(g * 14)) * 0.5
		end
	elseif k == "kabuk" then
		local q = smooth(0.1, 0.8, g) * (1 - smooth(e.sure - 0.6, e.sure, g))
		ky -= 3 * q
		bx = -0.4 * q
	elseif k ~= "dur" and k ~= "" and k ~= "sersem" and k ~= "ol" then
		local q = smooth(0.1, 0.7, g) * (1 - smooth(e.sure - 0.5, e.sure, g))
		gx, bx, cen, onk = 0.22 * q, 0.5 * q, 0.65 * q, 0.35 * q
	end
	if e.sersem > 0 then
		bx, gx, ky = -0.6, -0.1, -1
		gy = sin(t * 2) * 0.1
	end
	D(r, "govde", C(0, ky * r.olc, 0) * A(gx, 0, s * 0.03 * h))
	D(r, "gogus", A(gx * 0.4, gy, 0))
	D(r, "bas", A(bx, gy + sin(t * 0.7) * 0.1, 0))
	D(r, "cene", A(-cen, 0, 0))
	local a = 0.55 * h
	for i, q in { { "os", s, true }, { "od", -s, true }, { "as", -s, false }, { "ad", s, false } } :: { any } do
		local on = if q[3] then onk else 0
		D(r, q[1], A(q[2] * a + on, 0, 0))
		D(r, q[1] .. "2", A(-max(0, cos(f + (if i == 1 or i == 4 then pi else 0))) * 0.7 * h - on * 1.2, 0, 0))
	end
end
function CAN.akrep(r, e, t)
	local f, h, g, k = e.faz * 1.3, e.hiz, e.gec, e.k
	local kis, ig, ig2 = 0, 0, 0
	if k == "kiskac" then
		local q, v = darbe(g, 1)
		kis = q * 0.8 - v * 0.7
	elseif k == "igne" then
		local z = if g > 1.35 then (g - 1.35) % 0.75 + 0.35 else g
		local q, v = darbe(z, if g > 1.35 then 0.9 else 1)
		ig, ig2 = q, v
	elseif k == "asit" then
		ig = 0.5 + abs(sin(g * 7)) * 0.4
	elseif k == "ofke" or k == "giris" then
		kis = 0.7 + sin(t * 20) * 0.1
		ig = 0.6
	end
	D(r, "govde", C(0, (sin(t * 1.5) * 0.12 + abs(sin(f)) * 0.2 * h) * r.olc, 0) * A(0, 0, sin(f) * 0.03 * h))
	D(r, "bas", A(sin(t * 1.2) * 0.04, sin(t * 0.8) * 0.1, 0))
	for _, q in { -1, 1 } do
		local ad = if q < 0 then "sol" else "sag"
		D(r, ad, A(0.1 + sin(t * 1.3 + q) * 0.06, -q * kis, 0))
		D(r, ad .. "2", A(sin(t * 1.6 + q) * 0.05, q * kis * 0.6, 0))
		D(r, ad .. "3", A(0, q * (0.1 + abs(sin(t * 2.2 + q)) * 0.2 + max(0, kis) * 0.5), 0))
		D(r, ad .. "4", A(0, -q * (0.1 + abs(sin(t * 2.2 + q)) * 0.2 + max(0, kis) * 0.4), 0))
		for i = 0, 3 do
			local p = f + i * pi / 2 + (if q > 0 then pi else 0)
			D(r, (if q < 0 then "l" else "r") .. i, A(0, sin(p) * 0.32 * h, q * max(0, cos(p)) * 0.3 * h))
		end
	end
	for i = 1, 7 do
		D(r, "ku" .. i, A(sin(t * 1.4 - i * 0.4) * 0.05 + ig * 0.1 - ig2 * 0.28, sin(t * 0.9 - i * 0.3) * 0.05, 0))
	end
end
function CAN.oburgok(r, e, t)
	local g, k = e.gec, e.k
	local ac = 0.25 + sin(t * 1.2) * 0.12
	if k == "cek" or k == "isin" or k == "tukur" or k == "ofke" or k == "giris" then
		ac = 0.25 + smooth(0.2, 0.9, g) * (1 - smooth(e.sure - 0.5, e.sure, g)) * 0.75 + sin(t * 9) * 0.05
	end
	D(r, "govde", C(0, sin(t * 0.8) * 1.2 * r.olc, 0) * A(sin(t * 0.6) * 0.05 + (if e.sersem > 0 then -0.3 else 0), 0, sin(t * 0.5) * 0.06))
	D(r, "agiz", A(0, 0, t * 0.4))
	for i = 0, 11 do
		D(r, "yap" .. i, A(-ac * 0.9 + sin(t * 3 + i) * 0.06, 0, 0))
	end
	local kol = e.part:GetAttribute("Kol") or 4
	for i = 0, 3 do
		if i >= kol then
			D(r, "kol" .. i, C(0, -900, 0))
		else
			local v = if k == "kol" then smooth(0.5, 0.9, (g + i * 0.3) % 1.4) else 0
			D(r, "kol" .. i, A(sin(t * 1.1 + i * 1.7) * 0.2 - v * 0.6, sin(t * 0.7 + i) * 0.2, cos(t * 0.9 + i) * 0.15))
		end
	end
end
function CAN.anka(r, e, t)
	local g, k, h = e.gec, e.k, e.hiz
	local dal = if k == "dalis" then smooth(1.2, 1.5, g) * (1 - smooth(2.2, 2.6, g)) else 0
	local kon = if k == "kon" or e.sersem > 0 then smooth(0, 1, g) else 0
	local vurus = if k == "tuy" or k == "hortum" or k == "ofke" or k == "giris" then 2.2 else 1
	local f = sin(t * (3.4 + h * 1.5) * vurus)
	local kn = (0.15 + f * 0.55) * (1 - dal) * (1 - kon) - kon * 0.5 - dal * 0.9
	local ag = if k == "nefes" or k == "gunes" then smooth(0.1, 0.9, g) * (1 - smooth(e.sure - 0.5, e.sure, g)) else 0
	D(r, "govde", C(0, -f * 0.7 * r.olc * (1 - kon), 0) * A(-0.12 * h - dal * 0.9 + ag * 0.2, 0, sin(t * 0.9) * 0.05))
	D(r, "boyun", A(ag * -0.3 + sin(t * 1.2) * 0.07, 0, 0))
	D(r, "bas", A(-ag * 0.3 + sin(t * 1.5) * 0.06, sin(t * 0.8) * 0.15 + ag * sin(g * 2.4) * 0.3, 0))
	D(r, "sol", A(0, dal * 0.6, -kn))
	D(r, "sag", A(0, -dal * 0.6, kn))
	D(r, "sol2", A(0, 0, -(kn * 0.7 - 0.12) + kon * 0.6))
	D(r, "sag2", A(0, 0, (kn * 0.7 - 0.12) - kon * 0.6))
	D(r, "solayak", A(-0.6 + kon * 0.6 + dal, 0, 0))
	D(r, "sagayak", A(-0.6 + kon * 0.6 + dal, 0, 0))
	D(r, "kuyruk", A(sin(t * 1.7) * 0.12 + f * 0.1, sin(t * 1.1) * 0.12, 0))
end
CAN["dur"] = function(r, e, t)
	D(r, "govde", A(sin(t * 7) * 0.03, 0, sin(t * 5) * 0.04))
	e = e
end
function CAN.ay(r, e, t)
	local g, k = e.gec, e.k
	local cen, gx, gy, yuk, gz = 0.1 + abs(sin(t * 1.3)) * 0.12, sin(t * 0.7) * 0.05, 0, sin(t * 1.1) * 1, sin(t * 0.6) * 0.05
	if k == "isir" then
		local z = g % 1.7
		cen = if z < 0.95 then 0.9 * smooth(0.1, 0.8, z) else 0.05
		gx = 0.25 * smooth(0.1, 0.8, z) - 0.5 * smooth(0.85, 1, z) * (1 - smooth(1.2, 1.6, z))
	elseif k == "yuvar" then
		gx = -g * g * 2.2
		cen = 0.05
	elseif k == "cek" or k == "aynefes" or k == "ayalev" or k == "dis" or k == "moonbeams" then
		cen = 0.95 * smooth(0.1, 0.8, g) * (1 - smooth(e.sure - 0.5, e.sure, g)) + sin(t * 16) * 0.03
	elseif k == "ofke" or k == "giris" then
		cen, gz = 0.9 * smooth(0.1, 0.8, g), sin(t * 26) * 0.03
	elseif k ~= "dur" and k ~= "" and k ~= "sersem" and k ~= "ol" then
		cen = 0.45 + sin(t * 7) * 0.15
		gx = 0.2 * smooth(0.1, 0.7, g)
	end
	if e.sersem > 0 then
		gz, cen, yuk = 0.35 + sin(t * 2) * 0.08, 0.5, 0
	end
	D(r, "govde", C(0, yuk * r.olc, 0) * A(gx, gy, gz))
	D(r, "cene", A(-cen, 0, 0))
	for i = 0, 6 do
		D(r, "tas" .. i, A(0, t * (0.35 + i * 0.03), sin(t * 0.8 + i) * 0.1))
	end
	local h = I.yer()
	local y = e.kok:PointToObjectSpace(h)
	D(r, "bebek", A(clamp(y.Y / max(8, y.Magnitude) - 0.1, -0.5, 0.5), clamp(math.atan2(-y.X, -y.Z), -0.6, 0.6), 0))
	D(r, "disl", A(t * 1.2, 0, 0))
	D(r, "disr", A(-t * 1.2, 0, 0))
	D(r, "boyun", A(sin(t * 1.2) * 0.12 + cen * 0.2, sin(t * 0.8) * 0.2, 0))
	local kn = sin(t * (if k == "aykanat" then 9 else 2.6)) * 0.4
	D(r, "kanl", A(0, 0, -kn))
	D(r, "kanr", A(0, 0, kn))
	for a = 0, 3 do
		for i = 0, 11 do
			local ad = "yap" .. a .. "_" .. i
			if r.no[ad] then
				D(r, ad, A(-cen * (0.7 - a * 0.12) + sin(t * 2 + i) * 0.04, 0, 0))
			end
		end
	end
end
function CAN.ejder(r, e, t)
	local h = e.hiz
	local f = sin(t * (9 + h * 6))
	D(r, "govde", C(0, sin(t * 2.4) * 0.25 - f * 0.08, 0) * A(-0.25 * h, 0, 0))
	D(r, "bas", A(0.15 * h + sin(t * 1.3) * 0.08, sin(t * 0.9) * 0.3 * (1 - h), 0))
	D(r, "sol", A(0, 0, -0.25 - f * 0.65))
	D(r, "sag", A(0, 0, 0.25 + f * 0.65))
	D(r, "kuyruk", A(sin(t * 2) * 0.15, sin(t * 2.6) * 0.3, 0))
end

-- ── can çubuğu ──
local function etiket(e: Can)
	local b = K.y("BillboardGui", {
		Name = "Etiket", Size = UDim2.fromOffset(116, 30), StudsOffsetWorldSpace = V(0, e.boy / 2 + 1.5, 0), AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 78, Adornee = e.part, ResetOnSpawn = false, Parent = K.pg,
	})
	local l = K.yaz({ Size = UDim2.new(1, 0, 0, 16), Font = K.f.orta, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Text = `{e.ad}  <font color="#ffc95e">{e.part:GetAttribute("Sv")}</font>`, RichText = true, Parent = b })
	if e.part:GetAttribute("Akin") then
		l.TextColor3 = Color3.fromRGB(255, 120, 100)
	end
	K.golge(l, 1.2)
	local _, ayar = K.cubuk({ Size = UDim2.new(1, -16, 0, 7), Position = UDim2.new(0, 8, 0, 19), Parent = b }, K.renk.can)
	e.etiket, e.canCiz = b, ayar
	ayar(1)
end

-- ── gövde kur / kaldır ──
local function model(e: Can)
	local p = e.part
	local tur = e.tur
	local def = I.Devler[tur] or I.Canavarlar[tur]
	local kur
	if p:GetAttribute("Yumurta") then
		kur = X.tarif.yumurta()
	elseif tur == "disliay" then
		kur = X.ay((tostring(p:GetAttribute("Ay") or ""):gsub("^ay_?", "")))
	else
		kur = (X.tarif[tur] or X.tarif.curuk)()
	end
	local r = X.kur(kur, if def and not p:GetAttribute("Yumurta") then e.boy / (def.h * 3) else 1, tur)
	r.model.Parent = KOK
	e.rig = r
	e.f = CAN[r.anim] or CAN["dur"]
end
local function sil(e: Can)
	if e.rig then
		e.rig.model:Destroy()
		e.rig = nil
	end
	if e.etiket then
		e.etiket:Destroy()
		e.etiket = nil
	end
end
local function eylem(e: Can)
	local s = e.part:GetAttribute("Eylem")
	if type(s) ~= "string" then
		return
	end
	local q = s:split("|")
	e.k, e.bas, e.sure, e.ek = q[1], tonumber(q[2]) or 0, tonumber(q[3]) or 1, q
	if e.k == "ofke" or e.k == "giris" then
		e.kizgin = e.k == "ofke" or e.kizgin
	end
end
local function ekle(p: Instance)
	if not p:IsA("BasePart") or canlar[p] then
		return
	end
	local kok = p.CFrame * C(0, -p.Size.Y / 2, 0)
	local e: Can = {
		part = p, id = p:GetAttribute("Id") or 0, tur = p:GetAttribute("Tur") or p.Name, ad = p:GetAttribute("Ad") or "", boy = p:GetAttribute("Boy") or p.Size.Y, dev = p:GetAttribute("Dev") == true, yaw = O.yaw(kok.LookVector.X, kok.LookVector.Z), poz = kok.Position,
		kok = kok, k = "dur", bas = 0, sure = 1, gec = 0, hiz = 0, faz = math.random() * 6, sersem = 0, buyu = 1, can = p:GetAttribute("Can") or 1,
	}
	canlar[p] = e
	idler[e.id] = e
	eylem(e)
	p:GetAttributeChangedSignal("Eylem"):Connect(function()
		eylem(e)
	end)
	p:GetAttributeChangedSignal("Can"):Connect(function()
		local c = p:GetAttribute("Can") or 0
		if e.canCiz then
			e.canCiz(c / (p:GetAttribute("CanMax") or 1))
		end
		e.can = c
	end)
	p:GetAttributeChangedSignal("Yumurta"):Connect(function()
		sil(e)
	end)
	if e.dev then
		I.yay("devgirdi", p)
	end
end
local function cikar(p: Instance)
	local e = canlar[p]
	if e then
		canlar[p] = nil
		if idler[e.id] == e then
			idler[e.id] = nil
		end
		if I.kilit == p then
			I.kilit = nil
		end
		sil(e)
		if e.dev then
			I.yay("devgitti", p)
		end
	end
end
do
	local f = workspace:WaitForChild("Canlilar")
	f.ChildAdded:Connect(ekle)
	f.ChildRemoved:Connect(cikar)
	for _, p in f:GetChildren() do
		ekle(p)
	end
end

-- ── vurulma parlaması ──
local isiklar: { Highlight } = {}
I.uzerine("vuruldu", function(id, crit)
	local e = idler[id]
	if not e or not e.rig then
		return
	end
	e.sarsil = 1
	local h: Highlight? = nil
	for _, q in isiklar do
		if not q.Enabled then
			h = q
			break
		end
	end
	if not h then
		if #isiklar >= 6 then
			return
		end
		local q = Instance.new("Highlight")
		q.OutlineTransparency = 1
		q.DepthMode = Enum.HighlightDepthMode.Occluded
		q.Parent = KOK
		table.insert(isiklar, q)
		h = q
	end
	local q = h :: Highlight
	q.FillColor = if crit then Color3.fromRGB(255, 220, 120) else Color3.new(1, 1, 1)
	q.FillTransparency = 0.35
	q.Adornee = e.rig.model
	q.Enabled = true
	task.delay(0.09, function()
		q.Enabled = false
	end)
end)

-- ── hedef işareti ──
local nisan = K.y("BillboardGui", { Name = "Nisan", Size = UDim2.fromOffset(44, 44), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, ResetOnSpawn = false, Parent = K.pg })
do
	for i = 0, 3 do
		local a = K.y("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), Rotation = i * 90, Parent = nisan })
		local q = K.y("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(4, 12), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(255, 92, 60), Parent = a })
		K.kose(q, 2)
		K.cizgi(q, Color3.new(0, 0, 0), 1, 0.4)
	end
end

-- ── yerdeki eşyalar ──
local esyalar: { [any]: any } = {}
local function esyaEkle(p: Instance)
	if p:IsA("BasePart") then
		esyalar[p] = { p = p, a = math.random() * 6 }
	end
end
local function esyaKur(q: any)
	local k = q.p:GetAttribute("K")
	if not k then
		return
	end
	local m: Model
	if k == "coin" then
		m = Instance.new("Model")
		local s = I.P.silindir(m, 0.25, 1.3, C() * A(0, 0, pi / 2), Color3.fromRGB(255, 200, 70), Enum.Material.Metal)
		I.P.silindir(m, 0.3, 0.8, C() * A(0, 0, pi / 2), Color3.fromRGB(255, 232, 140), Enum.Material.Neon)
		m.PrimaryPart = s
	else
		local ok, r = pcall(function()
			return if I.N.kurucu[k] then I.N.kur(k, C()) else E.eldeki(k)
		end)
		if not ok then
			return
		end
		m = r
		if not m.PrimaryPart then
			m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")
		end
		local _, b = m:GetBoundingBox()
		m:ScaleTo(math.clamp(1.7 / max(0.6, b.Magnitude / 1.7), 0.15, 1.2))
	end
	for _, z in m:GetDescendants() do
		if z:IsA("BasePart") then
			z.Anchored, z.CanCollide, z.CanQuery, z.CanTouch, z.CastShadow = true, false, false, false, false
		elseif z:IsA("Light") or z:IsA("ParticleEmitter") then
			z:Destroy()
		end
	end
	local e = I.Esyalar[k]
	if e and (e.rar or 0) >= 2 then
		I.P.isik(m.PrimaryPart, K.nadir(k), 9, 1.6)
	end
	m.Parent = KOK
	q.m = m
end
do
	local f = workspace:WaitForChild("Esyalar")
	f.ChildAdded:Connect(esyaEkle)
	f.ChildRemoved:Connect(function(p)
		local q = esyalar[p]
		if q then
			esyalar[p] = nil
			if q.m then
				q.m:Destroy()
			end
		end
	end)
	for _, p in f:GetChildren() do
		esyaEkle(p)
	end
end

-- ── köylüler: ad, unvan, görev işareti, bekleme hareketi ──
local koyluler: { [Instance]: any } = {}
local function koyluEkle(m: Instance)
	if not m:IsA("Model") then
		return
	end
	local b = K.y("BillboardGui", { Name = "Koylu", Size = UDim2.fromOffset(170, 84), StudsOffsetWorldSpace = V(0, 5.6, 0), AlwaysOnTop = false, LightInfluence = 0, MaxDistance = 130, ResetOnSpawn = false, Adornee = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart"), Parent = K.pg })
	local is = K.yaz({ Size = UDim2.new(1, 0, 0, 44), Font = K.f.kalin, TextSize = 40, TextXAlignment = Enum.TextXAlignment.Center, Text = "", TextColor3 = K.renk.altin, Parent = b })
	K.golge(is, 2.5)
	local ad = K.yaz({ Position = UDim2.new(0, 0, 0, 44), Size = UDim2.new(1, 0, 0, 20), Font = K.f.kalin, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, Text = m:GetAttribute("Ad") or "", Parent = b })
	K.golge(ad, 1.6)
	local un = K.yaz({ Position = UDim2.new(0, 0, 0, 63), Size = UDim2.new(1, 0, 0, 16), Font = K.f.orta, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = K.renk.altin, Text = m:GetAttribute("Baslik") or "", Parent = b })
	K.golge(un, 1.4)
	koyluler[m] = { m = m, b = b, is = is, key = m:GetAttribute("Npc") }
	task.spawn(function()
		local h = m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("AnimationController")
		local an = h and h:FindFirstChildOfClass("Animator")
		if an then
			local a = Instance.new("Animation")
			a.AnimationId = "rbxassetid://507766388"
			local ok, tr = pcall(function()
				return (an :: Animator):LoadAnimation(a)
			end)
			if ok and tr then
				tr.Looped = true
				tr:Play(0.2)
			end
		end
	end)
end
for _, m in CS:GetTagged("Npc") do
	koyluEkle(m)
end
CS:GetInstanceAddedSignal("Npc"):Connect(koyluEkle)
CS:GetInstanceRemovedSignal("Npc"):Connect(function(m)
	local q = koyluler[m]
	if q then
		koyluler[m] = nil
		q.b:Destroy()
	end
end)
local function isaretler()
	local c = I.c
	if not c then
		return
	end
	for _, q in koyluler do
		local t: string, r = "", K.renk.altin
		for _, g in I.K.gorevListe(c, q.key) do
			local s = c.quests[g.id]
			if s and s.s == 1 then
				t, r = "?", K.renk.yesil
				break
			elseif not s and (t :: string) ~= "!" then
				t, r = "!", if g.main then Color3.fromRGB(255, 122, 46) else K.renk.altin
			elseif s and s.s == 0 and t == "" then
				t, r = "…", K.renk.soluk
			end
		end
		q.is.Text, q.is.TextColor3 = t, r
	end
end
I.uzerine("kar", isaretler)
CS:GetInstanceAddedSignal("Npc"):Connect(function()
	task.defer(isaretler)
end)

-- ── ejder yoldaşlar ──
local ejderler: { [Player]: any } = {}
local function ejderGuncelle(dt: number, t: number, bp: { BasePart }, bc: { CFrame })
	for _, p in Players:GetPlayers() do
		local k = p.Character
		local h = k and k:FindFirstChild("HumanoidRootPart") :: BasePart?
		local no = k and k:GetAttribute("Ejder") or 0
		local q = ejderler[p]
		if q and (q.no ~= no or not h) then
			q.rig.model:Destroy()
			ejderler[p] = nil
			q = nil
		end
		if h and no > 0 and (h.Position - I.yer()).Magnitude < 260 then
			if not q then
				local r = X.kur(X.ejder(no), 1, "Ejder")
				r.model.Parent = KOK
				q = { rig = r, no = no, poz = h.Position, yaw = 0, e = { hiz = 0 } }
				ejderler[p] = q
			end
			local a = t * 0.5
			local hd = h.CFrame * V(2.6 + sin(a) * 0.5, 3.6 + sin(t * 1.5) * 0.4, 2.4 + cos(a) * 0.6)
			local av = q.av
			if av and av > t and I.kilit then
				hd = (I.kilit :: BasePart).Position + V(sin(t * 5) * 5, 4, cos(t * 5) * 5)
			end
			local es = q.poz
			q.poz = es:Lerp(hd, 1 - math.exp(-dt * 4.5))
			local v = (q.poz - es) / max(dt, 0.001)
			q.e.hiz = q.e.hiz + (clamp(v.Magnitude / 18, 0, 1) - q.e.hiz) * min(1, dt * 5)
			local hy = if v.Magnitude > 4 then O.yaw(v.X, v.Z) else O.yaw(h.CFrame.LookVector.X, h.CFrame.LookVector.Z)
			q.yaw += O.acifark(hy, q.yaw) * min(1, dt * 6)
			CAN.ejder(q.rig, q.e, t)
			local cik = X.durus(q.rig, C(q.poz) * A(0, q.yaw, 0))
			for i, z in q.rig.parca do
				table.insert(bp, z)
				table.insert(bc, cik[i])
			end
		elseif q then
			q.rig.model:Destroy()
			ejderler[p] = nil
		end
	end
end
Players.PlayerRemoving:Connect(function(p)
	if ejderler[p] then
		ejderler[p].rig.model:Destroy()
		ejderler[p] = nil
	end
end)
I.uzerine("vuruldu", function()
	local q = ejderler[I.oyuncu]
	if q then
		q.av = os.clock() + 2.5
	end
end)

-- ── her kare ──
local kare = 0
local sesT = 0
Run.PreRender:Connect(function(dt)
	dt = min(dt, 0.1)
	kare += 1
	local t = os.clock()
	local sn = workspace:GetServerTimeNow()
	local kam = workspace.CurrentCamera
	if not kam then
		return
	end
	local kp, kl = kam.CFrame.Position, kam.CFrame.LookVector
	local bp: { BasePart }, bc: { CFrame } = {}, {}
	local kuruldu = 0
	for p, e in canlar do
		local uz = (p.Position - kp).Magnitude
		local gor = if e.dev then 900 else 250
		if uz > gor then
			if e.rig and uz > gor + 40 then
				sil(e)
			end
			continue
		end
		if not e.rig then
			if kuruldu >= 1 then
				continue
			end
			kuruldu += 1
			model(e)
			e.poz = p.Position - V(0, p.Size.Y / 2, 0)
		end
		if not e.dev and not e.etiket and uz < 80 then
			etiket(e)
			e.canCiz(e.can / (p:GetAttribute("CanMax") or 1))
		end
		-- yumuşatılmış konum
		local hd = p.Position - V(0, p.Size.Y / 2, 0)
		if p:GetAttribute("Gomulu") then
			hd -= V(0, e.boy * 1.6, 0)
		end
		local es = e.poz
		if (hd - es).Magnitude > 60 then
			es = hd
		end
		e.poz = es:Lerp(hd, 1 - math.exp(-dt * (if e.dev then 9 else 13)))
		local v = (e.poz - es) * V(1, 0, 1) / dt
		e.v = v
		local tam = if e.dev then 14 * max(1, e.boy / 24) else 15
		e.hiz += (clamp(v.Magnitude / tam, 0, 1.2) - e.hiz) * min(1, dt * 8)
		e.faz += v.Magnitude * dt / (e.boy * 0.17 + 0.6)
		local lv = p.CFrame.LookVector
		e.yaw += O.acifark(O.yaw(lv.X, lv.Z), e.yaw) * min(1, dt * 9)
		-- uzaktakiler seyrek
		local yn = (e.poz - kp)
		local ark = yn:Dot(kl) < -20 and uz > 60 + e.boy
		local ad = if ark then 8 elseif uz > 160 and not e.dev then 3 elseif uz > 90 and not e.dev then 2 else 1
		if (kare + e.id) % ad ~= 0 then
			continue
		end
		e.gec = max(0, sn - e.bas)
		if e.gec > e.sure + 0.1 and e.k ~= "ol" and e.k ~= "dur" then
			e.k = "dur"
		end
		local ss = p:GetAttribute("Sersem") or 0
		e.sersem = if e.k == "sersem" then 1 elseif type(ss) == "number" and ss > sn then 1 else 0
		local kok = C(e.poz) * A(0, e.yaw, 0)
		e.kok = kok
		e.f(e.rig, e, t)
		if e.sarsil and e.sarsil > 0 then
			e.sarsil = max(0, e.sarsil - dt * 6)
			local g = e.sarsil * (if e.dev then 0.03 else 0.12)
			kok *= A(g, 0, sin(t * 60) * g * 0.5)
		end
		if e.k == "ol" then
			local u = clamp(e.gec / e.sure, 0, 1)
			if e.dev then
				kok *= C(0, -e.boy * 0.75 * u * u, 0) * A(-0.35 * smooth(0, 0.7, u), 0, sin(t * 30) * 0.02 * (1 - u))
			else
				kok *= A(1.5 * smooth(0, 0.35, u), 0, 0) * C(0, -e.boy * 0.8 * smooth(0.5, 1, u), 0)
			end
			if e.etiket then
				e.etiket.Enabled = false
			end
		end
		local r = e.rig
		local cik = X.durus(r, kok)
		if e.buyu ~= 1 then
			for i, z in cik do
				cik[i] = kok * C((kok:PointToObjectSpace(z.Position)) * e.buyu) * (kok.Rotation:Inverse() * z.Rotation)
			end
		end
		if e.dev then
			local b = r.no.bas or r.no.agiz or r.no.govde
			if b then
				e.agiz = (r.W[b] * C(0, 0, -min(9, e.boy * 0.09))).Position
			end
			-- öfke alevi
			if (p:GetAttribute("Evre") or 1) >= 2 and not e.alev then
				local at = Instance.new("ParticleEmitter")
				at.Texture = F.DOKU.ates
				at.Color = ColorSequence.new(F.R(p:GetAttribute("Renk")))
				at.LightEmission = 0.9
				at.Size = NumberSequence.new(e.boy * 0.06 + 1, 0)
				at.Transparency = NumberSequence.new(0.35, 1)
				at.Lifetime = NumberRange.new(0.6, 1.2)
				at.Speed = NumberRange.new(4, 12)
				at.Acceleration = V(0, 14, 0)
				at.Rate = 34
				at.Parent = p
				e.alev = at
			end
		end
		for i, z in r.parca do
			table.insert(bp, z)
			table.insert(bc, cik[i])
		end
	end
	ejderGuncelle(dt, t, bp, bc)
	if #bp > 0 then
		workspace:BulkMoveTo(bp, bc, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- hedef işareti
	local kt = I.kilit
	if kt and kt.Parent and canlar[kt] then
		local e = canlar[kt]
		nisan.Adornee = kt
		nisan.Enabled = e.k ~= "ol"
		local b = clamp(1700 / max(10, (kt.Position - kp).Magnitude) * (e.boy / 12 + 0.4) * 0.7, 40, 130)
		nisan.Size = UDim2.fromOffset(b, b)
		for _, a in nisan:GetChildren() do
			(a :: any).Rotation = (a :: any).Rotation + dt * 60
		end
	else
		nisan.Enabled = false
	end
	-- yerdeki eşyalar
	for p, q in esyalar do
		local uz = (p.Position - kp).Magnitude
		if uz < 150 then
			if not q.m then
				if kuruldu < 3 then
					kuruldu += 1
					esyaKur(q)
				end
			else
				q.m:PivotTo(C(p.Position + V(0, 0.5 + sin(t * 2.4 + q.a) * 0.25, 0)) * A(0, t * 1.6 + q.a, 0))
			end
		elseif q.m then
			q.m:Destroy()
			q.m = nil
		end
	end
	-- yaratık sesleri
	if t > sesT then
		sesT = t + 1.6 + math.random() * 2
		for p, e in canlar do
			if not e.dev and (p.Position - kp).Magnitude < 60 and math.random() < 0.3 then
				local d = I.Canavarlar[e.tur]
				if d and d.snd then
					Ses.cal(d.snd, 0.4, 1, p.Position, 70)
				end
				break
			end
		end
	end
end)
--- en yakın / en uygun hedef: bakış yönüne ağırlık verir
function N.hedef(p: Vector3, yon: Vector3, menzil: number, genis: number?): BasePart?
	local en, b = 1e9, nil
	local y = V(yon.X, 0, yon.Z)
	y = if y.Magnitude > 0.01 then y.Unit else V(0, 0, -1)
	for q, e in canlar do
		if e.k ~= "ol" and not q:GetAttribute("Oldu") then
			local d = e.poz - p
			local uz = max(0, V(d.X, 0, d.Z).Magnitude - q.Size.X / 2)
			if uz < menzil and abs(d.Y) < menzil + e.boy then
				local a = if uz < 3 then 1 else V(d.X, 0, d.Z).Unit:Dot(y)
				if a > (genis or -1) then
					local pn = uz * (1.6 - a * 0.7) + (if I.Canavarlar[e.tur] and I.Canavarlar[e.tur].ai == "passive" then menzil * 0.6 else 0)
					if pn < en then
						en, b = pn, q :: any
					end
				end
			end
		end
	end
	return b
end
N.can = CAN
N.kok = KOK
return N
