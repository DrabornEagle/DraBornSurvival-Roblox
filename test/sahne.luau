-- Dünyanın bir parçasını çizime döker: lune run sahne <oyun.rbxl> <klasör> ad:x:z:r …  (yer anahtarı da olur: ad:home:r)
local D0 = require("./dok")
local M = D0.M
local workspace = M.workspace
local src = M.game:GetService("ServerScriptService"):FindFirstChild("Sunucu")
local ort = M.game:GetService("ReplicatedStorage").Ortak
local D = M.gerek.sunucu(ort.Dunya)
M.D = D
M.gerek.sunucu(src.Arazi).parca = function() end
M.calistir(src.Basla, "sunucu")
for _ = 1, 400 do
	M.kare(1 / 30)
	if workspace:GetAttribute("Bitti") then
		break
	end
end
local B = M.gerek.sunucu(ort.Veri.Biyomlar)
local kok = { workspace.Dunya, workspace.Yapilar }
local is = {}
for i = 3, #M.args do
	local q = M.args[i]:split(":")
	local x, z, r
	local ek = {}
	if q[2] == "tren" then -- ad:tren:<durak>:<durağa uzaklık>:<r>: tren rayda
		local X = M.gerek.istemci(ort.Modeller)
		local s = D.hat.duraklar[tonumber(q[3])].s + tonumber(q[4])
		local b = D.hat.yer(s)
		x, z, r = b.X, b.Z, tonumber(q[5])
		for i, u in { 0, -34, -62, -90 } do
			local m = X.kur(X.vagon(i), 1, "Vagon")
			local cik = X.durus(m, D.hat.arac(s, u, 9))
			for n, w in m.parca do
				table.insert(ek, D0.parca(w, cik[n]))
			end
		end
	elseif D.yer[q[2]] then
		x, z, r = D.yer[q[2]].x, D.yer[q[2]].z, tonumber(q[3])
	else
		x, z, r = tonumber(q[2]), tonumber(q[3]), tonumber(q[4])
	end
	if q[2] == "tren" then
		local s0 = D.hat.duraklar[tonumber(q[3])].s + tonumber(q[4])
		local a, b = D.hat.yer(s0), D.hat.yer(s0 + 10)
		print(q[1], "ray yüksekliği", math.floor(a.Y - D.yukseklik(x, z)), "yön", math.floor(b.X - a.X), math.floor(b.Z - a.Z))
	end
	table.insert(is, { ad = q[1], x = x, z = z, r = r, p = ek, b = {} })
end
local n = 0
for _, k in kok do
	for _, q in k:GetDescendants() do
		if q:IsA("BasePart") and q.Transparency < 0.97 then
			local p = q.CFrame.Position
			for _, s in is do
				local dx, dz = p.X - s.x, p.Z - s.z
				if dx * dx + dz * dz < s.r * s.r then
					table.insert(s.p, D0.parca(q))
				end
			end
		end
	end
end
for _, s in is do
	local a = if s.r > 400 then 12 else 6
	local g = math.ceil(s.r * 1.5 / a)
	local h = {}
	for j = -g, g do
		for i = -g, g do
			local x, z = s.x + i * a, s.z + j * a
			local y, b = D.kolon(x, z)
			local m = B[b + 1].map
			if D.koyde(x, z, -6) then
				m = { m[1] * 0.6 + 80, m[2] * 0.6 + 70, m[3] * 0.6 + 56 }
			end
			table.insert(h, { math.floor(y * 10) / 10, math.floor(m[1]), math.floor(m[2]), math.floor(m[3]) })
		end
	end
	D0.yaz(`{M.args[2]}/{s.ad}.json`, { x = s.x, z = s.z, y = (D.yukseklik(s.x, s.z)), a = a, g = g, h = h, p = s.p, r = s.r })
	print(s.ad, #s.p)
end
