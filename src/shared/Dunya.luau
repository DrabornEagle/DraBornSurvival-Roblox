--!strict
--!native
--!optimize 2
-- Dünya planı: iklimler, yükseklik, yerleşimler, yollar, mağaralar, gökadalar, demiryolu.
-- Her şey tek tohumdan türetilir; sunucu araziyi, istemci haritayı aynı işlevlerle üretir.
local O = require(script.Parent:FindFirstChild("Ortak") :: ModuleScript) :: any
local floor, noise, sqrt, abs, clamp, min, max = math.floor, math.noise, math.sqrt, math.abs, math.clamp, math.min, math.max
local fbm, ridge, smooth, hash2 = O.fbm, O.ridge, O.smooth, O.hash2

local D = {}
D.TOHUM = 717
D.DENIZ = 0
D.TABAN = -84
D.YARI = 2048
D.ADIM = 760

-- iklim numaraları kaynak oyunla aynı: 0 ova 1 orman 2 kehribar 3 kar 4 çam 5 çöl 6 kızıl 7 yağmur 8 mantar 9 kül 10 gökada 11 deniz
local SABLON = { { 4, 3, 3, 3, 4 }, { 9, 4, 4, 1, 8 }, { 9, 2, 0, 1, 8 }, { 6, 6, 10, 7, 7 }, { 6, 5, 5, 5, 7 } }
export type Hucre = { x: number, z: number, b: number }
local hucre: { { Hucre } } = {}
for j = 1, 5 do
	hucre[j] = {}
	for i = 1, 5 do
		local ort = i == 3 and j == 3
		local s = if ort then 0 else 110
		hucre[j][i] = {
			x = (i - 3) * D.ADIM + (hash2(i, j, 5) * 2 - 1) * s,
			z = (j - 3) * D.ADIM + (hash2(i, j, 9) * 2 - 1) * s,
			b = SABLON[j][i],
		}
	end
end
D.hucre = hucre
local volX, volZ = hucre[2][1].x + 40, hucre[2][1].z
D.yanardag = Vector3.new(volX, 0, volZ)

local function hb(b: number, x: number, z: number): number
	if b == 0 then
		return 17 + fbm(x * 0.003, z * 0.003, 4, 1) * 17
	elseif b == 1 then
		return 24 + fbm(x * 0.0035, z * 0.0035, 5, 1) * 36
	elseif b == 2 then
		local h = fbm(x * 0.0033, z * 0.0033, 4, 1) * 32
		return 24 + O.lerp(h, floor(h / 9 + 0.5) * 9, 0.55)
	elseif b == 3 then
		return 26 + ridge(x * 0.0021, z * 0.0021, 5, 2) ^ 2.1 * 300
	elseif b == 4 then
		return 26 + fbm(x * 0.003, z * 0.003, 5, 1) * 44 + ridge(x * 0.0025, z * 0.0025, 3, 2) * 18
	elseif b == 5 then
		local w = noise(x * 0.002, z * 0.002, 3.3) * 5
		return 14 + (1 - abs(math.sin(x * 0.011 + z * 0.017 + w))) ^ 1.6 * 26 + fbm(x * 0.004, z * 0.004, 3, 1) * 10
	elseif b == 6 then
		local m = fbm(x * 0.0026, z * 0.0026, 4, 1) + 0.12
		return 15 + 40 * smooth(0.078, 0.122, m) + 40 * smooth(0.27, 0.314, m) + 36 * smooth(0.45, 0.494, m) + fbm(x * 0.01, z * 0.01, 3, 4) * 6
	elseif b == 7 then
		return 17 + max(0, fbm(x * 0.004, z * 0.004, 5, 1) + 0.15) * 82 + noise(x * 0.01, z * 0.01, 2.2) * 4
	elseif b == 8 then
		return 19 + fbm(x * 0.0035, z * 0.0035, 4, 1) * 32 + max(0, noise(x * 0.0045, z * 0.0045, 6.6) * 2) ^ 3 * 46
	elseif b == 9 then
		local h = 19 + fbm(x * 0.0045, z * 0.0045, 5, 1) * 26 + ridge(x * 0.005, z * 0.005, 3, 2) * 12
		local d = sqrt((x - volX) ^ 2 + (z - volZ) ^ 2) + noise(x * 0.01, z * 0.01, 8.8) * 26
		if d < 350 then
			h = max(h, 14 + (1 - max(d, 0) / 350) ^ 1.45 * 270)
			if d < 58 then
				h = min(h, 150 + max(d, 0) ^ 2 * 0.02)
			end
		end
		return h
	elseif b == 10 then
		return 17 + fbm(x * 0.003, z * 0.003, 4, 1) * 20
	end
	return -44
end

--- düzleştirme uygulanmamış kolon: yükseklik, iklim
function D.ham(x: number, z: number): (number, number)
	local wx = x + (noise(x * 0.0026, z * 0.0026, 11.3) + noise(x * 0.0071, z * 0.0071, 4.1) * 0.4) * 190
	local wz = z + (noise(x * 0.0026, z * 0.0026, 23.7) + noise(x * 0.0071, z * 0.0071, 9.4) * 0.4) * 190
	local ci, cj = clamp(floor(wx / 760 + 3.5), 1, 5), clamp(floor(wz / 760 + 3.5), 1, 5)
	local d0, d1, d2, b0, b1, b2 = 1e9, 1e9, 1e9, 11, 11, 11
	for j = max(1, cj - 1), min(5, cj + 1) do
		local r = hucre[j]
		for i = max(1, ci - 1), min(5, ci + 1) do
			local c = r[i]
			local d = sqrt((wx - c.x) ^ 2 + (wz - c.z) ^ 2)
			if d < d0 then
				d2, b2, d1, b1, d0, b0 = d1, b1, d0, b0, d, c.b
			elseif d < d1 then
				d2, b2, d1, b1 = d1, b1, d, c.b
			elseif d < d2 then
				d2, b2 = d, c.b
			end
		end
	end
	local h, t = hb(b0, x, z), 1
	if b1 ~= b0 then
		local w = max(0, 1 - (d1 - d0) / 170) ^ 2
		if w > 0.004 then
			h += hb(b1, x, z) * w
			t += w
		end
	end
	if b2 ~= b0 and b2 ~= b1 then
		local w = max(0, 1 - (d2 - d0) / 170) ^ 2
		if w > 0.004 then
			h += hb(b2, x, z) * w
			t += w
		end
	end
	h /= t
	local b, rr = b0, sqrt(x * x + z * z)
	-- nehirler
	if b ~= 5 and rr > 190 then
		local rv = abs(fbm(x * 0.00105 + 40, z * 0.00105 - 9, 3, 7))
		if rv < 0.05 then
			local k = smooth(0.05, 0.018, rv) * smooth(190, 320, rr) * smooth(130, 40, h)
			if k > 0 then
				h = O.lerp(h, min(h, -9), k)
			end
		end
	end
	-- kıyı ve deniz
	local kara = smooth(1985, 1740, rr + fbm(x * 0.002, z * 0.002, 4, 12) * 110)
	if kara < 1 then
		h = O.lerp(-46 + fbm(x * 0.005, z * 0.005, 3, 13) * 10, h, kara)
		if h < -1 and kara < 0.8 then
			b = 11
		end
	end
	return h, b
end

-- ── yerler ──
export type Yer = { key: string, ad: string, tip: string, x: number, z: number, y: number, r: number, dev: string?, tema: string?, b: number }
local yerler: { Yer } = {}
D.yerler = yerler
D.yer = {} :: { [string]: Yer }
local function yer(key: string, ad: string, tip: string, x: number, z: number, r: number, ek: any?): Yer
	local t, n = 0, 0
	for i = 0, 8 do
		local a = i / 8 * math.pi * 2
		local l = if i == 8 then 0 else r * 0.7
		t += (D.ham(x + math.cos(a) * l, z + math.sin(a) * l))
		n += 1
	end
	local _, b = D.ham(x, z)
	local y = clamp(t / n, 10, 96)
	local s: Yer = { key = key, ad = ad, tip = tip, x = x, z = z, y = floor(y / 4) * 4 + 2, r = r, dev = ek and ek.dev, tema = ek and ek.tema, b = b }
	table.insert(yerler, s)
	D.yer[key] = s
	return s
end
local function hc(i: number, j: number): (number, number)
	local c = hucre[j][i]
	return c.x, c.z
end
yer("home", "Ejder Ocağı", "koy", 0, 0, 150, { tema = "ana" }).y = 18
do
	local x, z = hc(3, 1)
	yer("arena_ice", "Buz Tahtı", "arena", x, z + 60, 74, { dev = "buzboynuz" })
	x, z = hc(2, 5)
	yer("arena_sand", "Akrep Mabedi", "arena", x - 40, z, 74, { dev = "akrepsah" })
	yer("arena_fire", "Köz Ağzı", "arena", volX + 90, volZ + 440, 74, { dev = "kozkabuk" })
	x, z = hc(4, 2)
	yer("arena_moon", "Ay Gözlemevi", "arena", x, z, 74, { dev = "vorlun" })
	x, z = hc(1, 4)
	yer("arena_sky", "Gök Yarası", "arena", x + 60, z, 84, { dev = "oburgok" })
	yer("koy_kar", "Akçaçam", "koy", 70, -840, 96, { tema = "kar" })
	yer("koy_mantar", "Fısıltı Oyuğu", "koy", 1545, -130, 96, { tema = "mantar" })
	yer("koy_orman", "Sarmaşıklı", "koy", 1040, 800, 96, { tema = "orman" })
	yer("koy_col", "Kumpınar", "koy", 60, 1510, 96, { tema = "col" })
	yer("koy_guz", "Kehribar Harman", "koy", -730, -110, 96, { tema = "guz" })
	yer("camp0", "Kehribar Kampı", "kamp", -640, 170, 34)
	x, z = hc(2, 2)
	yer("camp1", "Ayaz Kampı", "kamp", x + 40, z - 30, 34)
	x, z = hc(5, 4)
	yer("camp2", "Yağmur Kampı", "kamp", x - 30, z - 40, 34)
	x, z = hc(5, 2)
	yer("camp3", "Fısıltı Kampı", "kamp", x, z, 34)
	yer("camp4", "Gökaltı Kampı", "kamp", 150, 620, 34)
	yer("ruin0", "Yıkık Bekçi Kulesi", "kule", 300, 230, 22)
	yer("ruin1", "Sessiz Kule", "kule", -390, -300, 22)
	yer("ruin2", "Kehribar Kulesi", "kule", -980, 60, 22)
	yer("ruin3", "Sarmaşık Kulesi", "kule", 1120, 1060, 22)
	yer("ruin4", "Işıl Kule", "kule", 1420, -520, 22)
	x, z = hc(4, 5)
	yer("bones1", "Kadim Ejder Mezarı", "kemik", x, z - 40, 50)
	yer("bones2", "Kızıl Ejderin Kaburgası", "kemik", -1090, 1000, 50)
	x, z = hc(1, 3)
	yer("bones3", "Külde Yatan", "kemik", x, z + 60, 50)
	yer("rampa", "Şafak Rampası", "rampa", 470, -130, 84)
end

-- ── demiryolu ──
local H = { DS = 8, TUR = 300, BEKLE = 22, KAPI = 1.6 }
D.hat = H :: any
export type Durak = { key: string, ad: string, x: number, z: number, dx: number, dz: number, s: number, y: number }
local duraklar: { Durak } = {
	{ key = "gar0", ad = "Ejder Ocağı Garı", x = -222, z = 0, dx = 0, dz = -1, s = 0, y = 0 },
	{ key = "gar1", ad = "Ayaz İstasyonu", x = 40, z = -655, dx = 1, dz = 0, s = 0, y = 0 },
	{ key = "gar2", ad = "Fısıltı İstasyonu", x = 1372, z = -190, dx = 0, dz = 1, s = 0, y = 0 },
	{ key = "gar3", ad = "Yağmur İstasyonu", x = 890, z = 660, dx = -0.6, dz = 0.8, s = 0, y = 0 },
	{ key = "gar4", ad = "Altınkum İstasyonu", x = 50, z = 1335, dx = -1, dz = 0, s = 0, y = 0 },
	{ key = "gar5", ad = "Son Durak", x = -930, z = 560, dx = 0, dz = -1, s = 0, y = 0 },
}
H.duraklar = duraklar
local PX: { number }, PY: { number }, PZ: { number } = {}, {}, {}
do
	local ham: { Vector2 } = {}
	for k, a in duraklar do
		local b = duraklar[k % 6 + 1]
		local p0, p1 = Vector2.new(a.x + a.dx * 84, a.z + a.dz * 84), Vector2.new(b.x - b.dx * 84, b.z - b.dz * 84)
		for i = 0, 20 do
			table.insert(ham, Vector2.new(a.x + a.dx * (i * 8.4 - 84), a.z + a.dz * (i * 8.4 - 84)))
		end
		local L = (p1 - p0).Magnitude * 1.15
		for i = 1, 79 do
			local t = i / 80
			local t2, t3 = t * t, t * t * t
			table.insert(ham, p0 * (2 * t3 - 3 * t2 + 1) + Vector2.new(a.dx, a.dz) * L * (t3 - 2 * t2 + t) + p1 * (3 * t2 - 2 * t3) + Vector2.new(b.dx, b.dz) * L * (t3 - t2))
		end
	end
	local N, S = #ham, { 0 }
	for i = 1, N do
		S[i + 1] = S[i] + (ham[i % N + 1] - ham[i]).Magnitude
	end
	local uz = S[N + 1]
	local n = floor(uz / H.DS)
	H.n = n
	H.ds = uz / n
	H.L = uz
	local j = 1
	for i = 0, n - 1 do
		local s = i * uz / n
		while S[j + 1] < s do
			j += 1
		end
		local p = ham[j]:Lerp(ham[j % N + 1], (s - S[j]) / max(1e-6, S[j + 1] - S[j]))
		PX[i + 1], PZ[i + 1] = p.X, p.Y
	end
	for k, d in duraklar do
		d.s = (S[(k - 1) * 100 + 11] :: number)
	end
	-- tabliye yüksekliği
	local hy: { number } = {}
	for i = 1, n do
		hy[i] = max((D.ham(PX[i], PZ[i])), 1) + 9
	end
	local function al(t: { number }, i: number): number
		return t[(i - 1) % n + 1]
	end
	local m: { number } = {}
	for i = 1, n do
		local v = -1e9
		for q = -5, 5 do
			v = max(v, al(hy, i + q))
		end
		m[i] = min(v, 92)
	end
	for _ = 1, 3 do
		local o: { number } = {}
		for i = 1, n do
			local t = 0
			for q = -12, 12 do
				t += al(m, i + q)
			end
			o[i] = t / 25
		end
		m = o
	end
	for _, d in duraklar do
		local i0 = floor(d.s / H.ds + 0.5) + 1
		local y = 0
		for q = -8, 8 do
			y += al(m, i0 + q)
		end
		d.y = if d.key == "gar0" then 24 else clamp(floor(y / 17), 12, 80)
		for q = -46, 46 do
			local i = (i0 + q - 1) % n + 1
			local w = smooth(46, 13, abs(q))
			m[i] = O.lerp(m[i], d.y, w)
		end
	end
	for i = 1, n do
		PY[i] = m[i]
	end
end
H.X, H.Y, H.Z = PX, PY, PZ

--- s metresindeki konum
function H.yer(s: number): Vector3
	local n: number, q = H.n, (s / H.ds) % H.n
	local i = floor(q)
	local k = q - i
	local a, b = i % n + 1, (i + 1) % n + 1
	return Vector3.new(O.lerp(PX[a], PX[b], k), O.lerp(PY[a], PY[b], k), O.lerp(PZ[a], PZ[b], k))
end

--- iki tekerlek noktasından araç duruşu (o: araç merkezinin loko başına göre kayması)
function H.arac(s: number, o: number, b: number): CFrame
	local p, q = H.yer(s + o + b), H.yer(s + o - b)
	return CFrame.lookAt((p + q) / 2, (p + q) / 2 + (p - q))
end

local izgara: { [number]: { number } } = {}
for i = 1, H.n do
	local gx, gz = floor(PX[i] / 64), floor(PZ[i] / 64)
	for a = gx - 1, gx + 1 do
		for b = gz - 1, gz + 1 do
			local k = (a + 64) * 256 + b + 64
			local l = izgara[k]
			if not l then
				l = {}
				izgara[k] = l
			end
			table.insert(l, i)
		end
	end
end
--- en yakın ray noktası: uzaklık, ray yüksekliği (64 birimden uzaksa nil)
function H.yakin(x: number, z: number): (number?, number)
	local l = izgara[(floor(x / 64) + 64) * 256 + floor(z / 64) + 64]
	if not l then
		return nil, 0
	end
	local b, bi = 1e9, 1
	for _, i in l do
		local d = (x - PX[i]) ^ 2 + (z - PZ[i]) ^ 2
		if d < b then
			b, bi = d, i
		end
	end
	return sqrt(b), PY[bi]
end

do -- sefer çizelgesi: bir tur 300 sn, her durakta 22 sn
	local A = 5
	local function sure(d: number, v: number): number
		local m = v * v / A
		return if d > m then d / v + v / A else 2 * sqrt(d / A)
	end
	local function ara(k: number): number
		local a, b = duraklar[k].s, duraklar[k % 6 + 1].s
		return if b > a then b - a else b - a + H.L
	end
	local top, lo, hi = H.TUR - 6 * H.BEKLE, 20, 220
	for _ = 1, 40 do
		local v = (lo + hi) / 2
		local t = 0
		for k = 1, 6 do
			t += sure(ara(k), v)
		end
		if t > top then
			lo = v
		else
			hi = v
		end
	end
	local V = hi
	H.V = V
	local var: { number }, t = {}, 0
	for k = 1, 6 do
		var[k] = t
		t += H.BEKLE + sure(ara(k), V)
	end
	--- verilen saniyede tren: yol, hız, durduğu istasyon (yoksa nil), kapı açıklığı, sıradaki istasyon, kalan süre
	function H.tren(sn: number): (number, number, number?, number, number, number)
		local u = sn % H.TUR
		local k = 6
		while var[k] > u do
			k -= 1
		end
		local d = u - var[k]
		if d < H.BEKLE then
			local kapi = smooth(0.6, 0.6 + H.KAPI, d) * smooth(H.BEKLE - 0.8, H.BEKLE - 0.8 - H.KAPI, d)
			return duraklar[k].s, 0, k, kapi, k % 6 + 1, H.BEKLE - d
		end
		d -= H.BEKLE
		local yol = ara(k)
		local v = min(V, sqrt(yol * A))
		local ta = v / A
		local tc = (yol - v * v / A) / v
		local T = 2 * ta + tc
		local s, hiz
		if d < ta then
			s, hiz = A * d * d / 2, A * d
		elseif d < ta + tc then
			s, hiz = v * v / A / 2 + v * (d - ta), v
		else
			local r = max(0, T - d)
			s, hiz = yol - A * r * r / 2, A * r
		end
		return duraklar[k].s + s, hiz, nil, 0, k % 6 + 1, T - d
	end
	--- Son Durak'a varış anları (tur içindeki saniye)
	H.sonVaris = var[6]
end
for k, d in duraklar do
	table.insert(yerler, { key = d.key, ad = d.ad, tip = "durak", x = d.x, z = d.z, y = d.y - 5, r = 62, b = 0 })
	D.yer[d.key] = yerler[#yerler]
end

-- ── yollar ──
local yollar: { { number } } = {}
D.yollar = yollar
local function yolEkle(a: string, b: string)
	local p, q = D.yer[a], D.yer[b]
	table.insert(yollar, { p.x, p.z, q.x, q.z })
end
for _, k in { "gar0", "rampa", "ruin0", "ruin1", "koy_kar", "koy_guz", "arena_moon", "camp4", "camp0" } do
	yolEkle("home", k)
end
for _, q in { { "koy_kar", "gar1" }, { "koy_mantar", "gar2" }, { "koy_orman", "gar3" }, { "koy_col", "gar4" }, { "gar5", "arena_sky" }, { "koy_kar", "arena_ice" }, { "koy_col", "arena_sand" }, { "koy_guz", "arena_fire" }, { "koy_guz", "gar5" }, { "koy_mantar", "ruin4" }, { "koy_guz", "ruin2" }, { "koy_orman", "camp2" }, { "arena_moon", "camp3" } } do
	yolEkle(q[1], q[2])
end

-- ── gökadalar ──
D.adalar = {} :: { { x: number, y: number, z: number, r: number } }
do
	local ix, iz = hc(3, 4)
	for i = 0, 10 do
		local a = i / 11 * math.pi * 2 + (hash2(i, 3, 31) - 0.5) * 0.4
		local d = if i == 0 then 0 else 110 + hash2(i, 4, 31) * 150
		table.insert(D.adalar, { x = ix + math.cos(a) * d, z = iz + math.sin(a) * d, y = if i == 0 then 236 else 208 + hash2(i, 5, 31) * 64, r = if i == 0 then 78 else 26 + hash2(i, 6, 31) * 26 })
	end
end

-- ── mağaralar ──
export type Dugum = { x: number, y: number, z: number, r: number }
export type Magara = { d: { Dugum }, b: number, x0: number, x1: number, z0: number, z1: number }
local magaralar: { Magara } = {}
D.magaralar = magaralar

function D.bos(x: number, z: number, pay: number): boolean
	for _, s in yerler do
		if (x - s.x) ^ 2 + (z - s.z) ^ 2 < (s.r + pay) ^ 2 then
			return false
		end
	end
	local d = H.yakin(x, z)
	return not (d and d < 20 + pay * 0.4)
end

do
	local rnd = Random.new(D.TOHUM)
	local dene = 0
	while #magaralar < 40 and dene < 900 do
		dene += 1
		local x, z = rnd:NextNumber(-1650, 1650), rnd:NextNumber(-1650, 1650)
		local h, b = D.ham(x, z)
		if h > 16 and h < 120 and b ~= 11 and b ~= 5 and D.bos(x, z, 50) then
			local yakin = false
			for _, m in magaralar do
				if (m.d[1].x - x) ^ 2 + (m.d[1].z - z) ^ 2 < 210 ^ 2 then
					yakin = true
				end
			end
			if not yakin then
				local a, eg = rnd:NextNumber(0, 6.28), -0.55
				local d: { Dugum } = {}
				local px, py, pz = x, h + 3, z
				local n = rnd:NextInteger(18, 30)
				local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
				for i = 1, n do
					local oda = i == n or (i > 8 and i % 9 == 0)
					local r = if oda then rnd:NextNumber(24, 32) elseif i < 3 then 11 else rnd:NextNumber(9.5, 14)
					py = max(py, D.TABAN + 14 + r)
					table.insert(d, { x = px, y = py, z = pz, r = r })
					x0, x1, z0, z1 = min(x0, px - r), max(x1, px + r), min(z0, pz - r), max(z1, pz + r)
					a += rnd:NextNumber(-0.55, 0.55)
					eg = clamp(eg + rnd:NextNumber(-0.16, 0.2), -0.6, if i < 7 then -0.4 else 0.1)
					local ad = if oda then 24 else 14
					px += math.cos(a) * ad
					pz += math.sin(a) * ad
					py += eg * ad
				end
				table.insert(magaralar, { d = d, b = b, x0 = x0, x1 = x1, z0 = z0, z1 = z1 })
			end
		end
	end
end

-- ── kolon ──
export type Baglam = { yer: { Yer }, yol: { { number } } }
--- bir dikdörtgeni ilgilendiren yer ve yolları seçer (büyük taramalarda hız için)
function D.baglam(x0: number, z0: number, x1: number, z1: number): Baglam
	local y, l = {}, {}
	for _, s in yerler do
		local p = s.r + 90
		if s.x > x0 - p and s.x < x1 + p and s.z > z0 - p and s.z < z1 + p then
			table.insert(y, s)
		end
	end
	local mx, mz, R = (x0 + x1) / 2, (z0 + z1) / 2, sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2) / 2 + 60
	for _, q in yollar do
		local dx, dz = q[3] - q[1], q[4] - q[2]
		local t = clamp(((mx - q[1]) * dx + (mz - q[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		if sqrt((q[1] + dx * t - mx) ^ 2 + (q[2] + dz * t - mz) ^ 2) < R then
			table.insert(l, q)
		end
	end
	return { yer = y, yol = l }
end
local tum: Baglam = { yer = yerler, yol = yollar }

--- yükseklik, iklim, yol (0 yok, 1 kenar, 2 orta), yerleşim ağırlığı
function D.kolon(x: number, z: number, bg: Baglam?): (number, number, number, number)
	local g = bg or tum
	local h, b = D.ham(x, z)
	local ky = 0
	for _, s in g.yer do
		local dx, dz = x - s.x, z - s.z
		local R = s.r + 80
		local d2 = dx * dx + dz * dz
		if d2 < R * R then
			local k = smooth(R, s.r, sqrt(d2))
			h = O.lerp(h, s.y, k)
			if k > ky then
				ky = k
			end
			if b == 11 and k > 0.4 then
				b = s.b
			end
		end
	end
	local rd, ry = H.yakin(x, z)
	if rd and rd < 60 then
		local ust = ry - 5 + max(0, rd - 14) * 1.1
		if h > ust then
			h = ust
		end
	end
	local yol = 0
	if h > 0.5 then
		local wob = noise(x * 0.01, z * 0.01, 5.5) * 20
		for _, q in g.yol do
			local dx, dz = q[3] - q[1], q[4] - q[2]
			local L2 = dx * dx + dz * dz
			local t = ((x - q[1]) * dx + (z - q[2]) * dz) / L2
			if t > 0 and t < 1 then
				local l = sqrt(L2)
				local uc = smooth(0, 0.1, t) * smooth(1, 0.9, t)
				local yan = abs(((x - q[1]) * dz - (z - q[2]) * dx) / l + (math.sin(t * l * 0.0105) * 32 + wob) * uc)
				if yan < 9 then
					yol = max(yol, if yan < 6 then 2 else 1)
				end
			end
		end
	end
	return h, b, yol, ky
end

function D.yukseklik(x: number, z: number): number
	return (D.kolon(x, z))
end

function D.iklim(x: number, z: number): number
	local _, b = D.ham(x, z)
	return b
end

--- noktanın içinde bulunduğu köy (rün koruması), yoksa nil
function D.koyde(x: number, z: number, pay: number?): Yer?
	for _, s in yerler do
		if s.tip == "koy" and (x - s.x) ^ 2 + (z - s.z) ^ 2 < (s.r + (pay or 0)) ^ 2 then
			return s
		end
	end
	return nil
end

function D.yakinYer(x: number, z: number, uz: number): Yer?
	local b, bd = nil :: Yer?, uz
	for _, s in yerler do
		local d = sqrt((x - s.x) ^ 2 + (z - s.z) ^ 2) - s.r
		if d < bd then
			b, bd = s, d
		end
	end
	return b
end

return D
