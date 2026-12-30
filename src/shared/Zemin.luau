--!strict
--!native
--!optimize 2
-- Arazi malzemeleri: her iklimin kendi renginde zemini (Terrain malzeme yuvaları) ve yüzey seçimi
local O = require(script.Parent:FindFirstChild("Ortak") :: ModuleScript) :: any
local M = Enum.Material
local Z = {}
-- yuva = { temel malzeme, renk, yuvalar desteklenmezse kullanılacak malzeme, kazınca çıkan blok }
Z.yuva = {
	[23] = { M.Grass, { 122, 172, 72 }, M.Grass, "dirt" }, -- ova
	[24] = { M.Grass, { 70, 128, 58 }, M.LeafyGrass, "dirt" }, -- orman
	[25] = { M.Grass, { 206, 142, 56 }, M.Ground, "dirt" }, -- kehribar
	[26] = { M.Snow, { 238, 246, 252 }, M.Snow, "snow" }, -- kar
	[27] = { M.Grass, { 134, 176, 146 }, M.Grass, "dirt" }, -- çam
	[28] = { M.Sand, { 238, 208, 138 }, M.Sand, "sand" }, -- çöl
	[29] = { M.Sandstone, { 206, 108, 66 }, M.Sandstone, "redsand" }, -- kızıl
	[30] = { M.Grass, { 44, 142, 66 }, M.LeafyGrass, "dirt" }, -- yağmur
	[31] = { M.Grass, { 146, 100, 208 }, M.Slate, "dirt" }, -- mantar
	[32] = { M.Ground, { 88, 78, 84 }, M.Basalt, "ash" }, -- kül
	[33] = { M.Grass, { 104, 196, 150 }, M.Grass, "dirt" }, -- gökada
	[34] = { M.Sand, { 226, 204, 154 }, M.Sand, "sand" }, -- kıyı
	[35] = { M.Ground, { 176, 142, 98 }, M.Ground, "path" }, -- yol
	[36] = { M.Rock, { 128, 126, 124 }, M.Rock, "cobble" }, -- kaya
	[37] = { M.Slate, { 88, 90, 104 }, M.Slate, "deepstone" }, -- derin taş
	[38] = { M.Ground, { 118, 86, 60 }, M.Ground, "dirt" }, -- toprak
	[39] = { M.Sandstone, { 178, 84, 54 }, M.Sandstone, "redrock" }, -- kızıl kaya
	[40] = { M.Basalt, { 62, 56, 64 }, M.Basalt, "basalt" }, -- bazalt
	[41] = { M.CrackedLava, { 255, 104, 32 }, M.CrackedLava, "blackglass" }, -- lav
	[42] = { M.Ice, { 176, 226, 250 }, M.Ice, "ice" }, -- buz
	[43] = { M.Glacier, { 206, 234, 252 }, M.Glacier, "deepice" }, -- buzul kaya
	[44] = { M.Ground, { 104, 74, 140 }, M.Slate, "mud" }, -- mantar kaya
	[45] = { M.Cobblestone, { 196, 178, 148 }, M.Cobblestone, "path" }, -- köy meydanı
	[46] = { M.Sandstone, { 222, 184, 118 }, M.Sandstone, "sandstone" }, -- kum taşı
	[47] = { M.Grass, { 238, 150, 176 }, M.Grass, "dirt" }, -- kiraz çiçekli
} :: { [number]: { any } }

function Z.kur(t: Terrain): boolean
	return (pcall(function()
		for i, y in Z.yuva do
			(t :: any):SetMaterialSlot(i, y[1], "", O.rgb(y[2]))
		end
	end))
end

--- yuva desteği yoksa genel renkler
function Z.yedek(t: Terrain)
	for _, q in { { M.Grass, 118, 170, 74 }, { M.LeafyGrass, 58, 134, 60 }, { M.Ground, 178, 128, 72 }, { M.Snow, 240, 246, 252 }, { M.Sand, 238, 208, 138 }, { M.Sandstone, 200, 104, 64 }, { M.Slate, 118, 90, 160 }, { M.Basalt, 72, 64, 70 }, { M.Rock, 128, 126, 124 }, { M.CrackedLava, 255, 104, 32 }, { M.Ice, 176, 226, 250 }, { M.Glacier, 206, 234, 252 }, { M.Cobblestone, 196, 178, 148 } } do
		t:SetMaterialColor(q[1] :: any, Color3.fromRGB(q[2] :: number, q[3] :: number, q[4] :: number))
	end
end

local UST = { [0] = 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34 }
local ALT = { [0] = 38, 38, 38, 43, 38, 46, 39, 38, 44, 40, 38, 34 }
local KAYA = { [0] = 36, 36, 36, 43, 36, 46, 39, 36, 44, 40, 36, 36 }

--- yüzey, ara ve derin katman yuvaları
function Z.sec(h: number, b: number, yol: number, koy: number, egim: number, x: number, z: number, krater: boolean): (number, number, number)
	local derin = if b == 9 then 40 elseif b == 6 then 39 else 37
	if krater then
		return 41, 40, 40
	end
	if h < 3.2 then
		if b == 3 or b == 4 then
			return if h < -2 then 38 else 27, 38, derin
		end
		return if b == 9 then 40 else 34, 34, derin
	end
	if koy > 0.97 and yol == 2 then
		return 45, 38, derin
	end
	if yol == 2 or (yol == 1 and O.hash2(x, z, 7) < 0.5) then
		return 35, 38, derin
	end
	local n = math.noise(x * 0.02, z * 0.02, 3.7)
	if egim > 1.25 + n * 0.5 then
		return KAYA[b], KAYA[b], derin
	end
	if b == 4 and h > 74 + n * 20 then
		return 26, 38, derin
	elseif b == 3 and n > 0.32 then
		return 42, 43, derin
	elseif b == 9 and math.noise(x * 0.012, z * 0.012, 9.1) > 0.36 and h < 60 then
		return 41, 40, derin
	elseif b == 0 and n > 0.36 then
		return 47, 38, derin
	elseif b == 1 and n < -0.4 then
		return 23, 38, derin
	elseif b == 7 and n < -0.38 then
		return 38, 38, derin
	end
	return UST[b], ALT[b], derin
end

--- kazılan noktadan çıkan blok
function Z.kazi(derinlik: number, b: number, r: number): string
	if derinlik < 5 then
		return Z.yuva[UST[b]][4]
	elseif derinlik < 14 then
		return Z.yuva[ALT[b]][4]
	end
	return if b == 9 then "basalt" elseif b == 6 then "redrock" elseif b == 5 then "sandstone" elseif r < 0.12 then "gravel" elseif derinlik > 60 then "deepstone" else "cobble"
end

return Z
