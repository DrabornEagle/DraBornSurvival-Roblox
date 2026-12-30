--!strict
-- Yerleştirilebilir bloklar ve eşyalar (tezgâh, ocak, sandık, yatak, meşale…) + doğa parçaları
local P = require(script.Parent:FindFirstChild("Parca") :: ModuleScript) :: any
local Bloklar = require((script.Parent:FindFirstChild("Veri") :: Folder):FindFirstChild("Bloklar") :: ModuleScript) :: any
local M = Enum.Material
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local function R(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local N = {}

local MAL: { [string]: Enum.Material } = {
	grass = M.Grass, dirt = M.Ground, stone = M.Rock, deepstone = M.Slate, cobble = M.Cobblestone, moss_stone = M.Cobblestone, sand = M.Sand, redsand = M.Sand, sandstone = M.Sandstone,
	redrock = M.Sandstone, snow = M.Snow, ice = M.Ice, deepice = M.Glacier, gravel = M.Pebble, mud = M.Mud, ash = M.Ground, basalt = M.Basalt, blackglass = M.Glass, glowmoss = M.Neon,
	path = M.Pavement, log = M.Wood, logdark = M.Wood, logpale = M.Wood, planks = M.WoodPlanks, planksdark = M.WoodPlanks, stonebrick = M.Brick, redbrick = M.Brick, whitebrick = M.Brick,
	darkbrick = M.Brick, roof = M.RoofShingles, roofblue = M.RoofShingles, hay = M.Fabric, cloth = M.Fabric, clothred = M.Fabric, clothblue = M.Fabric, clothgold = M.Fabric,
	leaves = M.LeafyGrass, leavesamber = M.LeafyGrass, leavesruby = M.LeafyGrass, leavesrose = M.LeafyGrass, needles = M.LeafyGrass, snowneedles = M.Snow, cactus = M.Grass,
	shroom = M.Fabric, shroomstem = M.Fabric, bone = M.Limestone, crystal = M.Glass, ironblock = M.DiamondPlate, goldblock = M.Foil, rune = M.Slate, voidrock = M.Basalt, moonrock = M.Limestone,
	glass = M.Glass, lamp = M.Neon, ore_coal = M.Rock, ore_iron = M.Rock, ore_gold = M.Rock, ore_sky = M.Slate, ore_dragon = M.Basalt,
}
local RENK: { [string]: Color3 } = {
	log = R(126, 88, 54), logdark = R(78, 56, 44), logpale = R(214, 200, 176), planks = R(188, 138, 84), planksdark = R(98, 68, 50), roof = R(176, 62, 48), roofblue = R(58, 98, 156), stonebrick = R(150, 148, 146),
	redbrick = R(164, 76, 56), whitebrick = R(224, 218, 206), darkbrick = R(74, 66, 78), glass = R(200, 232, 244), lamp = R(255, 214, 130), leaves = R(82, 148, 62), leavesamber = R(226, 146, 46), leavesruby = R(196, 58, 52),
	leavesrose = R(244, 158, 186), needles = R(48, 104, 74), snowneedles = R(222, 236, 240), hay = R(224, 186, 90), cloth = R(236, 230, 218), clothred = R(188, 48, 44), clothblue = R(52, 92, 170), clothgold = R(228, 176, 62),
	crystal = R(150, 214, 255), ironblock = R(196, 200, 206), goldblock = R(246, 196, 70), rune = R(86, 100, 130), glowmoss = R(110, 230, 160), blackglass = R(34, 26, 44), dirt = R(118, 86, 60), stone = R(128, 126, 124), cobble = R(140, 138, 136),
	sand = R(236, 210, 150), sandstone = R(222, 188, 126), snow = R(242, 248, 252), ice = R(170, 222, 248), basalt = R(66, 60, 68), grass = R(110, 164, 72), path = R(180, 150, 108), gravel = R(140, 134, 128),
}
function N.renk(k: string): Color3
	local b = Bloklar[k]
	return RENK[k] or (if b then R(b.col[1], b.col[2], b.col[3]) else R(160, 160, 160))
end
function N.malzeme(k: string): Enum.Material
	return MAL[k] or M.SmoothPlastic
end

local AH, KA, DE, TA = R(156, 108, 64), R(98, 66, 44), R(70, 72, 82), R(132, 130, 130)
local K: { [string]: (Model, CFrame) -> () } = {}

function K.torch(m, c)
	P.kutu(m, V(0.5, 2.6, 0.5), c * C(0, 1.3, 0), KA, M.Wood)
	local a = P.kutu(m, V(0.7, 0.7, 0.7), c * C(0, 2.8, 0), R(255, 178, 72), M.Neon)
	P.isik(a, R(255, 178, 92), 26, 1.6)
	P.ates(a, 0.8)
end
function K.lantern(m, c)
	P.kutu(m, V(0.4, 5, 0.4), c * C(0, 2.5, 0), KA, M.Wood)
	P.kutu(m, V(1.6, 0.3, 0.3), c * C(0.6, 4.9, 0), KA, M.Wood)
	P.kutu(m, V(1.2, 0.3, 1.2), c * C(1.2, 4.6, 0), DE, M.Metal)
	local a = P.kutu(m, V(0.9, 1.1, 0.9), c * C(1.2, 3.9, 0), R(255, 212, 128), M.Neon)
	P.kutu(m, V(1.2, 0.2, 1.2), c * C(1.2, 3.3, 0), DE, M.Metal)
	P.isik(a, R(255, 206, 130), 32, 1.5)
end
function K.campfire(m, c)
	for i = 0, 5 do
		P.kutu(m, V(1, 0.9, 0.8), c * A(0, i * 1.047, 0) * C(0, 0.35, 1.6), TA, M.Cobblestone)
	end
	for i = 0, 2 do
		P.kutu(m, V(0.6, 0.6, 2.8), c * A(0, i * 1.047, 0) * C(0, 0.6, 0) * A(0.25, 0, 0), KA, M.Wood)
	end
	local a = P.kutu(m, V(1.1, 0.6, 1.1), c * C(0, 0.8, 0), R(255, 128, 44), M.Neon)
	P.isik(a, R(255, 160, 80), 34, 2)
	P.ates(a, 1.9)
end
function K.workbench(m, c)
	P.kutu(m, V(4, 0.5, 3), c * C(0, 2.7, 0), AH, M.WoodPlanks)
	for _, q in { { 1.6, 1.1 }, { -1.6, 1.1 }, { 1.6, -1.1 }, { -1.6, -1.1 } } do
		P.kutu(m, V(0.5, 2.5, 0.5), c * C(q[1], 1.25, q[2]), KA, M.Wood)
	end
	P.kutu(m, V(3.4, 0.3, 2.4), c * C(0, 0.8, 0), KA, M.WoodPlanks)
	P.kutu(m, V(1.6, 0.12, 1.1), c * C(-0.8, 3, 0.4), R(196, 60, 48), M.Fabric)
	P.kutu(m, V(0.25, 0.25, 1.6), c * C(0.9, 3.08, 0) * A(0, 0.5, 0), AH, M.Wood)
	P.kutu(m, V(0.5, 0.45, 0.9), c * C(1.2, 3.15, -0.6) * A(0, 2, 0), DE, M.Metal)
end
function K.furnace(m, c)
	P.kutu(m, V(3.8, 3.4, 3.6), c * C(0, 1.7, 0), TA, M.Cobblestone)
	P.kutu(m, V(4.1, 0.5, 3.9), c * C(0, 3.5, 0), DE, M.Slate)
	P.kutu(m, V(1.4, 2.2, 1.4), c * C(0, 4.8, 0.6), TA, M.Cobblestone)
	P.kutu(m, V(2, 1.6, 0.3), c * C(0, 1.3, -1.75), R(30, 24, 24), M.Slate)
	local a = P.kutu(m, V(1.5, 0.9, 0.2), c * C(0, 1.1, -1.88), R(255, 126, 40), M.Neon)
	P.isik(a, R(255, 140, 60), 20, 1.6)
	P.ates(a, 0.9)
end
function K.anvil(m, c)
	P.kutu(m, V(2, 1, 1.6), c * C(0, 0.5, 0), KA, M.Wood)
	P.kutu(m, V(1.4, 0.9, 1), c * C(0, 1.4, 0), DE, M.Metal)
	P.kutu(m, V(3, 0.9, 1.4), c * C(0, 2.3, 0), DE, M.Metal)
	P.kama(m, V(1.2, 0.8, 1.2), c * C(0, 2.35, -1.9) * A(0, math.pi / 2, 0) * C(0, 0, 0), DE, M.Metal)
	local a = P.kutu(m, V(1.6, 0.08, 0.5), c * C(0, 2.8, 0), R(110, 214, 255), M.Neon)
	P.isik(a, R(110, 214, 255), 10, 1)
end
function K.cauldron(m, c)
	P.silindir(m, 2.2, 3.4, c * C(0, 1.7, 0), R(58, 56, 66), M.Metal)
	P.silindir(m, 0.4, 3.8, c * C(0, 2.9, 0), R(78, 76, 88), M.Metal)
	local a = P.silindir(m, 0.2, 3, c * C(0, 3.05, 0), R(126, 240, 130), M.Neon)
	P.isik(a, R(126, 240, 130), 14, 1.2)
	for i = 0, 2 do
		P.kutu(m, V(0.5, 0.9, 0.5), c * A(0, i * 2.09, 0) * C(0, 0.4, 1.3), DE, M.Metal)
	end
end
function K.chest(m, c)
	P.kutu(m, V(3, 1.5, 2), c * C(0, 0.75, 0), AH, M.WoodPlanks)
	P.kutu(m, V(3.1, 0.9, 2.1), c * C(0, 1.95, 0), KA, M.WoodPlanks)
	P.kutu(m, V(0.35, 2.5, 2.2), c * C(-1.1, 1.24, 0), R(214, 164, 62), M.Metal)
	P.kutu(m, V(0.35, 2.5, 2.2), c * C(1.1, 1.24, 0), R(214, 164, 62), M.Metal)
	P.kutu(m, V(0.6, 0.7, 0.2), c * C(0, 1.4, -1.08), R(255, 214, 96), M.Metal)
end
function K.bed(m, c)
	P.kutu(m, V(3, 0.8, 4), c * C(0, 0.6, 0), KA, M.WoodPlanks)
	P.kutu(m, V(2.8, 0.6, 3.8), c * C(0, 1.2, 0), R(236, 230, 218), M.Fabric)
	P.kutu(m, V(2.9, 0.35, 2.4), c * C(0, 1.45, 0.7), R(188, 48, 44), M.Fabric)
	P.kutu(m, V(2, 0.5, 0.9), c * C(0, 1.7, -1.3), R(250, 246, 238), M.Fabric)
	P.kutu(m, V(3, 2.4, 0.3), c * C(0, 1.2, -1.95), KA, M.Wood)
end
function K.altar(m, c)
	P.silindir(m, 1, 9, c * C(0, 0.5, 0), R(92, 90, 108), M.Slate)
	P.silindir(m, 1, 6.6, c * C(0, 1.5, 0), R(112, 110, 130), M.Slate)
	P.kutu(m, V(3, 2.6, 3), c * C(0, 3.2, 0), R(80, 78, 96), M.Slate)
	P.kutu(m, V(4, 0.6, 4), c * C(0, 4.7, 0), R(112, 110, 130), M.Slate)
	local a = P.kutu(m, V(1.6, 1.6, 1.6), c * C(0, 6.6, 0) * A(0.8, 0.6, 0.6), R(255, 122, 60), M.Neon)
	a.Name = "Goz"
	P.isik(a, R(255, 122, 60), 30, 2)
end
function K.door(m, c)
	P.kutu(m, V(0.5, 7.6, 0.8), c * C(-1.8, 3.8, 0), KA, M.Wood)
	P.kutu(m, V(0.5, 7.6, 0.8), c * C(1.8, 3.8, 0), KA, M.Wood)
	P.kutu(m, V(4, 0.5, 0.8), c * C(0, 7.7, 0), KA, M.Wood)
	local k = P.kutu(m, V(3.1, 7.3, 0.4), c * C(0, 3.7, 0), AH, M.WoodPlanks)
	k.Name = "Kanat"
	local t = P.kutu(m, V(0.3, 0.3, 0.8), c * C(1.1, 3.6, 0), R(240, 196, 90), M.Metal)
	t.Name = "Kol"
end
function K.barrel(m, c)
	P.silindir(m, 3.4, 2.8, c * C(0, 1.7, 0), AH, M.WoodPlanks)
	P.silindir(m, 0.3, 3, c * C(0, 0.8, 0), DE, M.Metal)
	P.silindir(m, 0.3, 3, c * C(0, 2.6, 0), DE, M.Metal)
end
function K.crate(m, c)
	P.kutu(m, V(3.2, 3.2, 3.2), c * C(0, 1.6, 0), AH, M.WoodPlanks)
	for _, y in { 0.25, 2.95 } do
		P.kutu(m, V(3.4, 0.5, 3.4), c * C(0, y, 0), KA, M.Wood)
	end
end
function K.fence(m, c)
	for _, x in { -1.7, 0, 1.7 } do
		P.kutu(m, V(0.5, 3.4, 0.5), c * C(x, 1.7, 0), KA, M.Wood)
	end
	P.kutu(m, V(4, 0.4, 0.3), c * C(0, 2.6, 0), AH, M.Wood)
	P.kutu(m, V(4, 0.4, 0.3), c * C(0, 1.3, 0), AH, M.Wood)
end
local function cicek(renk: Color3, isik: boolean?): (Model, CFrame) -> ()
	return function(m, c)
		for i = 0, 2 do
			local h = 1.5 + i * 0.35
			local d = c * A(0, i * 2.2, 0) * C(0, 0, 0.55)
			P.kutu(m, V(0.18, h, 0.18), d * C(0, h / 2, 0), R(74, 140, 62), M.Grass).CanCollide = false
			local b = P.top(m, 0.75, d * C(0, h, 0), renk, if isik then M.Neon else M.SmoothPlastic)
			b.CanCollide = false
			P.top(m, 0.35, d * C(0, h + 0.3, 0), R(255, 226, 120), M.SmoothPlastic).CanCollide = false
		end
	end
end
local function ot(renk: Color3, boy: number, n: number): (Model, CFrame) -> ()
	return function(m, c)
		for i = 1, n do
			P.kutu(m, V(0.25, boy, 0.5), c * A(0, i * 2.4, 0) * C(0, boy / 2, 0.5) * A(0.25, 0, 0), renk, M.Grass).CanCollide = false
		end
	end
end
K.poppy = cicek(R(226, 58, 52))
K.bluebell = cicek(R(92, 116, 232))
K.sunbloom = cicek(R(255, 206, 62))
K.frostlily = cicek(R(156, 232, 255), true)
K.emberbloom = cicek(R(255, 116, 40), true)
K.tallgrass = ot(R(120, 176, 78), 2.4, 6)
K.fern = ot(R(66, 142, 74), 2, 7)
K.reed = ot(R(170, 180, 92), 4, 6)
K.deadbush = ot(R(146, 108, 66), 2, 6)
function K.berry(m, c)
	P.top(m, 3, c * C(0, 1.2, 0), R(70, 132, 60), M.LeafyGrass)
	for i = 0, 6 do
		P.top(m, 0.5, c * A(0, i * 0.9, 0) * C(0, 1.2 + (i % 3) * 0.5, 1.38), R(206, 44, 74), M.SmoothPlastic).CanCollide = false
	end
end
function K.glowcap(m, c)
	for i = 0, 2 do
		local h = 1.3 + i * 0.7
		local d = c * A(0, i * 2.1, 0) * C(0, 0, 0.7)
		P.silindir(m, h, 0.35, d * C(0, h / 2, 0), R(232, 240, 226), M.SmoothPlastic).CanCollide = false
		local b = P.silindir(m, 0.4, 1.4 - i * 0.2, d * C(0, h, 0), R(96, 240, 190), M.Neon)
		b.CanCollide = false
		if i == 0 then
			P.isik(b, R(96, 240, 190), 12, 0.9)
		end
	end
end
function K.gemcluster(m, c)
	for i = 0, 4 do
		local h = 1.8 + (i % 3) * 0.9
		local g = P.kutu(m, V(0.7, h, 0.7), c * A(0, i * 1.3, 0) * A(0.45, 0, 0) * C(0, h / 2, 0), R(120, 226, 255), M.Glass)
		g.Transparency = 0.15
		if i == 0 then
			P.isik(g, R(120, 226, 255), 14, 1.2)
		end
	end
end
N.kurucu = K
N.istasyon = { workbench = "workbench", furnace = "furnace", anvil = "anvil", cauldron = "cauldron", campfire = "campfire" } :: { [string]: string }

--- blok ya da eşya kurar. cf: ızgara gözünün tabanının ortası
function N.kur(k: string, cf: CFrame, ust: Instance?): Model
	local m = Instance.new("Model")
	m.Name = k
	local f = K[k]
	if f then
		f(m, cf)
	else
		local p = P.kutu(m, V(4, 4, 4), cf * C(0, 2, 0), N.renk(k), N.malzeme(k))
		if k == "glass" or k == "crystal" or k == "ice" then
			p.Transparency = if k == "glass" then 0.55 else 0.25
		end
		if k == "lamp" or k == "glowmoss" then
			P.isik(p, p.Color, 28, 1.5)
		end
	end
	if N.istasyon[k] then
		m:SetAttribute("Istasyon", k)
		m:AddTag("Istasyon")
	end
	if not m.PrimaryPart then
		m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart")
	end
	m.Parent = ust
	return m
end

return N
