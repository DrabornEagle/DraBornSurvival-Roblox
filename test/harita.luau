-- Dünya haritasını ham piksele döker: lune run harita <oyun.rbxl> <çıktı> [boy]
local M = require("./motor")
local fs = require("@lune/fs")
local g = M.gerek.sunucu
local ort = M.game:GetService("ReplicatedStorage").Ortak
local D, B = g(ort.Dunya), g(ort.Veri.Biyomlar)
local N = tonumber(M.args[3]) or 1024
local par, kac = tonumber(M.args[4]) or 0, tonumber(M.args[5]) or 1
local y0, y1 = N * par // kac, N * (par + 1) // kac
local b = buffer.create(N * (y1 - y0) * 3)
local a = 4096 / N
local yol = {}
for _, r in D.yollar do
	local dx, dz = r[3] - r[1], r[4] - r[2]
	local uz = math.sqrt(dx * dx + dz * dz)
	for i = 0, uz, 2 do
		local x, z = r[1] + dx * i / uz, r[2] + dz * i / uz
		for q = -1, 1 do
			for w = -1, 1 do
				yol[((x + 2048) // a + q) * 5000 + (z + 2048) // a + w] = true
			end
		end
	end
end
for j = y0, y1 - 1 do
	local on
	for i = 0, N - 1 do
		local x, z = (i + 0.5) * a - 2048, (j + 0.5) * a - 2048
		local h, bi = D.kolon(x, z)
		local r, gg, bb
		if h < 0 then
			local t = math.clamp(-h / 55, 0, 1)
			r, gg, bb = 58 - 34 * t, 140 - 78 * t, 196 - 72 * t
			if h > -3 then
				r, gg, bb = 120, 196, 214
			end
		else
			local m = B[bi + 1].map
			local isik = math.clamp(1 + (h - (on or h)) * (0.16 / a * 4), 0.6, 1.4) * (0.9 + math.min(h, 160) / 900)
			if yol[i * 5000 + j] and h < 150 then
				m = { 222, 192, 138 }
			end
			r, gg, bb = m[1] * isik, m[2] * isik, m[3] * isik
		end
		on = h
		local o = ((j - y0) * N + i) * 3
		buffer.writeu8(b, o, math.clamp(r, 0, 255))
		buffer.writeu8(b, o + 1, math.clamp(gg, 0, 255))
		buffer.writeu8(b, o + 2, math.clamp(bb, 0, 255))
	end
end
fs.writeFile(M.args[2], b)
