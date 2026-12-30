--!strict
--!native
--!optimize 2
-- Araziyi köyden dışa doğru, sunucuyu dondurmadan parça parça üretir
local RS = game:GetService("ReplicatedStorage")
local Ortak = RS:WaitForChild("Ortak")
local D = require(Ortak:WaitForChild("Dunya") :: ModuleScript) :: any
local Z = require(Ortak:WaitForChild("Zemin") :: ModuleScript) :: any
local T = workspace.Terrain
local floor, clamp, min, max, noise = math.floor, math.clamp, math.min, math.max, math.noise

local A = {}
A.hazir = {} :: { [number]: boolean }
A.bitti = false
A.oran = 0
A.kaya = {} :: { [number]: { () -> () } }
local N = D.YARI * 2 / 256
local kanal = true -- WriteVoxelChannels desteği

local function anahtar(x: number, z: number): number
	return clamp(floor((x + D.YARI) / 256), 0, N - 1) * 64 + clamp(floor((z + D.YARI) / 256), 0, N - 1)
end

function A.hazirMi(x: number, z: number): boolean
	return A.hazir[anahtar(x, z)] == true
end

--- verilen yerin arazisi hazır olunca işi çalıştırır
function A.olunca(x: number, z: number, f: () -> ())
	local k = anahtar(x, z)
	if A.hazir[k] then
		f()
	else
		local l = A.kaya[k] or {}
		A.kaya[k] = l
		table.insert(l, f)
	end
end

function A.parca(ti: number, tj: number)
	local x0, z0 = -D.YARI + ti * 256, -D.YARI + tj * 256
	local bg = D.baglam(x0 - 8, z0 - 8, x0 + 264, z0 + 264)
	-- 8 birimlik örnek ızgarası (kenarlarda bir fazla)
	local G = 35
	local H, B, Y, K = table.create(G * G, 0), table.create(G * G, 0), table.create(G * G, 0), table.create(G * G, 0)
	local lo, hi = 1e9, -1e9
	for j = 0, G - 1 do
		for i = 0, G - 1 do
			local h, b, y, k = D.kolon(x0 + i * 8 - 8, z0 + j * 8 - 8, bg)
			local n = j * G + i + 1
			H[n], B[n], Y[n], K[n] = h, b, y, k
			lo, hi = min(lo, h), max(hi, h)
		end
	end
	local y0 = max(D.TABAN, floor((lo - 22) / 4) * 4)
	local y1 = max(4, floor(hi / 4) * 4 + 8)
	local ny = (y1 - y0) / 4
	if y0 > D.TABAN then
		T:FillBlock(CFrame.new(x0 + 128, (D.TABAN + y0) / 2, z0 + 128), Vector3.new(256, y0 - D.TABAN, 256), Enum.Material.Slate)
	end
	local mal, dol, su = table.create(64) :: { any }, table.create(64) :: { any }, table.create(64) :: { any }
	local vx, vz = D.yanardag.X, D.yanardag.Z
	for ix = 1, 64 do
		local mx, dx, sx = table.create(ny) :: { any }, table.create(ny) :: { any }, table.create(ny) :: { any }
		for iy = 1, ny do
			mx[iy], dx[iy], sx[iy] = table.create(64, 0), table.create(64, 0), table.create(64, 0)
		end
		local fx = (ix - 0.5) / 2 + 1
		local i0 = floor(fx)
		local tx = fx - i0
		local X = x0 + ix * 4 - 2
		for iz = 1, 64 do
			local fz = (iz - 0.5) / 2 + 1
			local j0 = floor(fz)
			local tz = fz - j0
			local n = j0 * G + i0 + 1
			local a, b, c, d = H[n], H[n + 1], H[n + G], H[n + G + 1]
			local h = (a * (1 - tx) + b * tx) * (1 - tz) + (c * (1 - tx) + d * tx) * tz
			local egim = (math.abs(b - a) + math.abs(d - c) + math.abs(c - a) + math.abs(d - b)) / 16
			local q = n + (if tx > 0.5 then 1 else 0) + (if tz > 0.5 then G else 0)
			local Zz = z0 + iz * 4 - 2
			local bi = B[q]
			local krater = bi == 9 and (X - vx) ^ 2 + (Zz - vz) ^ 2 < 52 ^ 2
			local s1, s2, s3 = Z.sec(h, bi, Y[q], K[q], egim, X, Zz, krater)
			if K[q] < 0.5 then
				h += noise(X * 0.09, Zz * 0.09, 2.2) * 0.9
			end
			local ust = min(ny, floor((h - y0) / 4) + 1)
			for iy = 1, ust do
				local taban = y0 + (iy - 1) * 4
				local o = (h - taban) / 4
				if o > 0.02 then
					local der = h - taban
					mx[iy][iz] = if der < 7 then s1 elseif der < 16 then s2 else s3
					dx[iy][iz] = if o > 1 then 1 else o
				end
			end
			if h < 0 then
				for iy = max(1, ust), ny do
					if y0 + iy * 4 <= 0 then
						sx[iy][iz] = if dx[iy][iz] > 0.99 then 0 else 1
					end
				end
			end
		end
		mal[ix], dol[ix], su[ix] = mx, dx, sx
	end
	local bolge = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + 256, y1, z0 + 256))
	if kanal then
		local ok, h = pcall(function()
			(T :: any):WriteVoxelChannels(bolge, 4, { SolidMaterialIndex = mal, SolidOccupancy = dol, LiquidOccupancy = su })
		end)
		if not ok then
			kanal = false
			warn("[arazi] yeni kanal yazımı desteklenmiyor, klasik yazıma geçildi: " .. tostring(h))
			Z.yedek(T)
		end
	end
	if not kanal then
		local yv = Z.yuva
		for ix = 1, 64 do
			for iy = 1, ny do
				local m, d, s = mal[ix][iy], dol[ix][iy], su[ix][iy]
				for iz = 1, 64 do
					if d[iz] > 0.02 and (d[iz] > 0.5 or s[iz] == 0) then
						m[iz] = yv[m[iz]][3]
					elseif s[iz] > 0 then
						m[iz], d[iz] = Enum.Material.Water, 1
					else
						m[iz], d[iz] = Enum.Material.Air, 0
					end
				end
			end
		end
		T:WriteVoxels(bolge, 4, mal, dol)
	end
end

local function ada(a: any, no: number)
	local r = a.r
	local n = math.ceil(r / 4) * 2 + 2
	local x0, z0 = floor(a.x / 4) * 4 - n * 2, floor(a.z / 4) * 4 - n * 2
	local dip = floor(r * 1.05 / 4) * 4 + 8
	local y0 = floor(a.y / 4) * 4 - dip
	local ny = dip / 4 + 4
	local mal, dol, su = {} :: { any }, {} :: { any }, {} :: { any }
	for ix = 1, n do
		mal[ix], dol[ix], su[ix] = {}, {}, {}
		for iy = 1, ny do
			mal[ix][iy], dol[ix][iy], su[ix][iy] = table.create(n, 0), table.create(n, 0), table.create(n, 0)
		end
		for iz = 1, n do
			local X, Zz = x0 + ix * 4 - 2, z0 + iz * 4 - 2
			local d = math.sqrt((X - a.x) ^ 2 + (Zz - a.z) ^ 2) + noise(X * 0.05, Zz * 0.05, no) * 14
			if d < r then
				local k = d / r
				local ust = a.y + noise(X * 0.03, Zz * 0.03, no + 5) * 5 * (1 - k)
				local alt = a.y - 5 - (1 - k * k) * r * 0.85 - noise(X * 0.12, Zz * 0.12, no) * 9 * (1 - k)
				for iy = 1, ny do
					local y = y0 + (iy - 1) * 4
					local o = min(1, (ust - y) / 4, (y + 4 - alt) / 4)
					if o > 0.02 then
						dol[ix][iy][iz] = o
						mal[ix][iy][iz] = if ust - y < 7 then 33 elseif ust - y < 14 then 38 else 36
					end
				end
			end
		end
	end
	local bolge = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + n * 4, y0 + ny * 4, z0 + n * 4))
	if kanal then
		(T :: any):WriteVoxelChannels(bolge, 4, { SolidMaterialIndex = mal, SolidOccupancy = dol, LiquidOccupancy = su })
	else
		for ix = 1, n do
			for iy = 1, ny do
				for iz = 1, n do
					local m = mal[ix][iy][iz]
					mal[ix][iy][iz] = if m == 0 then Enum.Material.Air else Z.yuva[m][3]
				end
			end
		end
		T:WriteVoxels(bolge, 4, mal, dol)
	end
end

--- iş bütçesi: her karede birkaç milisaniye çalışıp nefes verir
local t0 = os.clock()
local BUTCE = 0.011
function A.nefes()
	if os.clock() - t0 > BUTCE then
		task.wait()
		t0 = os.clock()
	end
end

function A.uret(bilgi: (number) -> ())
	kanal = Z.kur(T)
	if not kanal then
		Z.yedek(T)
	end
	local sira = {}
	for i = 0, N - 1 do
		for j = 0, N - 1 do
			local x, z = -D.YARI + i * 256 + 128, -D.YARI + j * 256 + 128
			table.insert(sira, { i, j, math.sqrt(x * x + z * z) })
		end
	end
	table.sort(sira, function(a, b)
		return a[3] < b[3]
	end)
	t0 = os.clock()
	local kalan = {}
	for i, m in D.magaralar do
		kalan[i] = m
	end
	for n, s in sira do
		if s[3] < D.YARI * 1.2 then
			A.parca(s[1], s[2])
		else
			T:FillBlock(CFrame.new(-D.YARI + s[1] * 256 + 128, -22, -D.YARI + s[2] * 256 + 128), Vector3.new(256, 44, 256), Enum.Material.Water)
		end
		local k = s[1] * 64 + s[2]
		A.hazir[k] = true
		-- bütün parçaları hazır olan mağaraları oy
		for i, m in kalan do
			if A.hazirMi(m.x0, m.z0) and A.hazirMi(m.x1, m.z0) and A.hazirMi(m.x0, m.z1) and A.hazirMi(m.x1, m.z1) then
				for q, d in m.d do
					T:FillBall(Vector3.new(d.x, d.y, d.z), d.r, Enum.Material.Air)
					local e = m.d[q + 1]
					if e then
						T:FillBall(Vector3.new((d.x + e.x) / 2, (d.y + e.y) / 2, (d.z + e.z) / 2), min(d.r, e.r) * 0.95, Enum.Material.Air)
					end
				end
				kalan[i] = nil
			end
		end
		local l = A.kaya[k]
		if l then
			A.kaya[k] = nil
			for _, f in l do
				f()
				A.nefes()
			end
		end
		A.oran = n / #sira
		bilgi(A.oran)
		A.nefes()
	end
	for i, a in D.adalar do
		ada(a, i)
		A.nefes()
	end
	A.bitti = true
end

local isin = RaycastParams.new()
isin.FilterType = Enum.RaycastFilterType.Include
isin.FilterDescendantsInstances = { T }
isin.IgnoreWater = true
--- arazinin gerçek yüksekliği; bulunamazsa hesaplanan değer
function A.yer(x: number, z: number, y: number?): number
	local r = workspace:Raycast(Vector3.new(x, y or 420, z), Vector3.new(0, -640, 0), isin)
	return if r then r.Position.Y else max(D.yukseklik(x, z), -40)
end

local isin2 = RaycastParams.new()
isin2.FilterType = Enum.RaycastFilterType.Include
isin2.IgnoreWater = true
isin2.RespectCanCollide = true
A.isin = isin2
function A.suzgec(l: { Instance })
	isin2.FilterDescendantsInstances = l
end
--- arazi + yapı zemini
function A.zemin(x: number, y: number, z: number): number
	local r = workspace:Raycast(Vector3.new(x, y + 7, z), Vector3.new(0, -260, 0), isin2)
	return if r then r.Position.Y else max(D.yukseklik(x, z), 0)
end

return A
