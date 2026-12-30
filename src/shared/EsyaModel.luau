--!strict
-- Eldeki silahlar, aletler, kalkanlar ve zırh parçaları: hepsi koddan kurulan Roblox parçaları
local P = require(script.Parent:FindFirstChild("Parca") :: ModuleScript) :: any
local N = require(script.Parent:FindFirstChild("Nesne") :: ModuleScript) :: any
local Esyalar = require((script.Parent:FindFirstChild("Veri") :: Folder):FindFirstChild("Esyalar") :: ModuleScript) :: any
local M = Enum.Material
local C, V, A = CFrame.new, Vector3.new, CFrame.Angles
local function R(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local E = {}
-- kademe: { ana, koyu, sap, süs, malzeme, ışıltı }
local KAD = {
	[0] = { R(188, 142, 92), R(140, 100, 62), R(104, 72, 48), R(214, 180, 130), M.Wood, nil },
	{ R(150, 150, 154), R(112, 112, 118), R(118, 82, 54), R(186, 178, 160), M.Slate, nil },
	{ R(214, 220, 228), R(142, 150, 162), R(92, 60, 44), R(232, 188, 84), M.Metal, nil },
	{ R(140, 206, 246), R(66, 116, 176), R(54, 62, 92), R(236, 246, 255), M.Metal, R(120, 226, 255) },
	{ R(68, 54, 62), R(40, 32, 40), R(96, 38, 32), R(255, 176, 70), M.Metal, R(255, 104, 44) },
	{ R(60, 50, 84), R(34, 28, 52), R(58, 40, 70), R(255, 214, 110), M.Metal, R(80, 255, 228) },
} :: { [number]: any }
E.KAD = KAD
local EFSANE: { [string]: any } = {
	dunyayutan = { R(36, 58, 66), R(20, 30, 38), R(48, 38, 60), R(222, 182, 90), M.Metal, R(61, 255, 224) },
	aypence = { R(214, 212, 232), R(120, 116, 156), R(60, 40, 66), R(255, 218, 130), M.Metal, R(255, 80, 104) },
	akrepkuyruk = { R(44, 38, 44), R(226, 178, 74), R(70, 48, 40), R(240, 196, 90), M.Metal, R(47, 240, 216) },
	buzkiran = { R(186, 232, 252), R(96, 160, 206), R(66, 74, 104), R(240, 250, 255), M.Ice, R(127, 227, 255) },
	kozdisi = { R(74, 48, 44), R(48, 34, 36), R(112, 58, 36), R(255, 190, 84), M.Basalt, R(255, 122, 40) },
}

local function kur(f: (any) -> ()): Model
	local m = Instance.new("Model")
	local kok = P.kutu(m, V(0.3, 0.3, 0.3), C(), R(0, 0, 0), M.SmoothPlastic, 1)
	kok.Name = "Sap"
	m.PrimaryPart = kok
	f(function(bx: number, by: number, bz: number, x: number, y: number, z: number, renk: Color3, mal: any, rx: number?, ry: number?, rz: number?, tur: string?): BasePart
		local cf = C(x, y, z) * A(rx or 0, ry or 0, rz or 0)
		if tur == "kama" then
			return P.kama(m, V(bx, by, bz), cf, renk, mal)
		elseif tur == "sil" then
			return P.silindir(m, by, bx, cf, renk, mal)
		elseif tur == "top" then
			return P.top(m, bx, cf, renk, mal)
		end
		return P.kutu(m, V(bx, by, bz), cf, renk, mal)
	end)
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, p.Size.Magnitude > 1.6
		end
	end
	return m
end

local SILAH: { [string]: (any, any, number) -> () } = {}
function SILAH.sword(b, k, t)
	b(0.26, 1.3, 0.26, 0, 0, 0, k[3], M.Wood)
	b(0.42, 0.42, 0.42, 0, -0.75, 0, k[4], M.Metal, 0.7, 0.7, 0)
	b(1.7, 0.28, 0.44, 0, 0.72, 0, k[4], M.Metal)
	b(0.3, 0.5, 0.46, 0.85, 0.86, 0, k[4], M.Metal)
	b(0.3, 0.5, 0.46, -0.85, 0.86, 0, k[4], M.Metal)
	local L = 3.1 + t * 0.2
	b(0.62, L, 0.16, 0, 0.8 + L / 2, 0, k[1], k[5])
	b(0.2, L - 0.3, 0.22, 0, 0.8 + L / 2, 0, k[6] or k[2], if k[6] then M.Neon else k[5])
	b(0.16, 0.6, 0.31, 0.155, 1.1 + L, 0, k[1], k[5], 0, math.pi / 2, 0, "kama")
	b(0.16, 0.6, 0.31, -0.155, 1.1 + L, 0, k[1], k[5], 0, -math.pi / 2, 0, "kama")
end
function SILAH.dagger(b, k, t)
	b(0.24, 0.9, 0.24, 0, 0, 0, k[3], M.Wood)
	b(0.34, 0.34, 0.34, 0, -0.54, 0, k[4], M.Metal)
	b(0.95, 0.22, 0.34, 0, 0.52, 0, k[4], M.Metal)
	local L = 1.5 + t * 0.1
	b(0.46, L, 0.13, 0, 0.6 + L / 2, 0, k[1], k[5])
	b(0.14, L - 0.2, 0.18, 0, 0.6 + L / 2, 0, k[6] or k[2], if k[6] then M.Neon else k[5])
	b(0.13, 0.5, 0.46, 0, 0.85 + L, 0, k[1], k[5], 0, math.pi / 2, 0, "kama")
end
function SILAH.hammer(b, k, t)
	b(0.32, 4.2, 0.32, 0, 1, 0, k[3], M.Wood)
	b(0.44, 0.5, 0.44, 0, -1, 0, k[4], M.Metal)
	local g = 1 + t * 0.06
	b(1.5 * g, 1.3 * g, 2.5 * g, 0, 3.3, 0, k[1], k[5])
	b(1.66 * g, 1.46 * g, 0.4, 0, 3.3, 1.05 * g, k[2], k[5])
	b(1.66 * g, 1.46 * g, 0.4, 0, 3.3, -1.05 * g, k[2], k[5])
	b(1.6 * g, 0.4, 1, 0, 3.3, 0, k[6] or k[4], if k[6] then M.Neon else M.Metal)
	if t >= 3 then
		b(0.5, 0.9, 0.9, 0, 4.3, 0, k[1], k[5], 0, 0, 0, "kama")
	end
end
function SILAH.spear(b, k, _)
	b(0.24, 6.6, 0.24, 0, 0.9, 0, k[3], M.Wood)
	b(0.36, 0.5, 0.36, 0, 4, 0, k[4], M.Metal)
	b(0.62, 1.5, 0.16, 0, 5, 0, k[1], k[5])
	b(0.18, 1.4, 0.22, 0, 5, 0, k[6] or k[2], if k[6] then M.Neon else k[5])
	b(0.16, 0.8, 0.62, 0, 6.1, 0, k[1], k[5], 0, math.pi / 2, 0, "kama")
	b(0.14, 0.7, 0.5, 0.5, 4.5, 0, k[2], k[5], 0, -math.pi / 2, 0, "kama")
	b(0.14, 0.7, 0.5, -0.5, 4.5, 0, k[2], k[5], 0, math.pi / 2, 0, "kama")
	b(0.05, 0.9, 0.4, 0, 3.4, 0.3, R(196, 52, 48), M.Fabric)
end
function SILAH.bow(b, k, _)
	b(0.3, 1.1, 0.36, 0, 0, 0, k[3], M.Wood)
	for _, s in { 1, -1 } do
		b(0.26, 1.2, 0.32, 0, s * 1, 0.14, k[1], k[5], s * 0.25)
		b(0.24, 1.2, 0.28, 0, s * 2, 0.62, k[1], k[5], s * 0.62)
		b(0.34, 0.4, 0.34, 0, s * 2.55, 1, k[6] or k[4], if k[6] then M.Neon else M.Metal)
		b(0.05, 2.5, 0.05, 0, s * 1.25, 1.02, R(238, 234, 222), M.Fabric)
	end
	b(0.36, 0.3, 0.42, 0, 0.62, 0, k[4], M.Metal)
	b(0.36, 0.3, 0.42, 0, -0.62, 0, k[4], M.Metal)
end
function SILAH.staff(b, k, _)
	b(0.26, 5.6, 0.26, 0, 0.9, 0, k[3], M.Wood)
	b(0.44, 0.4, 0.44, 0, 3.5, 0, k[4], M.Metal)
	for i = 0, 2 do
		b(0.2, 1.2, 0.2, math.cos(i * 2.09) * 0.45, 4.2, math.sin(i * 2.09) * 0.45, k[1], k[5], math.sin(i * 2.09) * 0.35, 0, -math.cos(i * 2.09) * 0.35)
	end
	local q = b(0.85, 0.85, 0.85, 0, 4.5, 0, k[6] or R(130, 170, 255), M.Neon, 0, 0, 0, "top")
	q.Name = "Uc"
end
function SILAH.axe(b, k, _)
	b(0.28, 3.4, 0.28, 0, 0.8, 0, k[3], M.Wood)
	b(0.4, 0.9, 0.7, 0, 2.2, 0, k[2], k[5])
	b(0.24, 1.7, 1, 0, 2.2, -0.75, k[1], k[5])
	b(0.2, 0.5, 0.7, 0, 3.2, -0.9, k[1], k[5], 0, 0, 0, "kama")
	if k[6] then
		b(0.28, 1.5, 0.16, 0, 2.2, -1.2, k[6], M.Neon)
	end
end
function SILAH.pickaxe(b, k, _)
	b(0.28, 3.6, 0.28, 0, 0.8, 0, k[3], M.Wood)
	b(0.42, 0.6, 0.7, 0, 2.5, 0, k[4], M.Metal)
	for _, s in { 1, -1 } do
		b(0.34, 0.46, 1.1, 0, 2.5, s * 0.8, k[1], k[5], s * 0.14)
		b(0.28, 0.36, 0.9, 0, 2.28, s * 1.65, k[6] or k[1], if k[6] then M.Neon else k[5], s * 0.42)
	end
end
function SILAH.shovel(b, k, _)
	b(0.26, 3.6, 0.26, 0, 0.8, 0, k[3], M.Wood)
	b(0.9, 0.24, 0.24, 0, -1, 0, k[3], M.Wood)
	b(0.95, 1.3, 0.18, 0, 3.1, 0, k[1], k[5])
	b(0.18, 0.5, 0.95, 0, 3.98, 0, k[1], k[5], 0, math.pi / 2, 0, "kama")
	if k[6] then
		b(0.2, 1.1, 0.24, 0, 3.1, 0, k[6], M.Neon)
	end
end
function SILAH.shield(b, k, _)
	b(2.3, 2.7, 0.24, 0, 0, 0, k[1], k[5])
	b(1.7, 0.6, 0.24, 0, -1.6, 0, k[1], k[5])
	b(2.5, 0.26, 0.34, 0, 1.36, 0, k[4], M.Metal)
	for _, s in { 1, -1 } do
		b(0.26, 2.9, 0.34, s * 1.18, 0, 0, k[4], M.Metal)
	end
	b(0.9, 0.9, 0.4, 0, 0.1, -0.08, k[6] or R(188, 48, 44), if k[6] then M.Neon else M.Metal, 0, 0, 0.785)
end

--- eldeki eşyanın modeli (sap merkezde, uç +Y yönünde)
function E.eldeki(k: string): Model
	local e = Esyalar[k]
	if e and (e.type == "weapon" or e.type == "tool" or e.kind == "shield") and SILAH[e.kind] then
		return kur(function(b)
			SILAH[e.kind](b, EFSANE[k] or KAD[e.tier or 0], e.tier or 0)
		end)
	end
	return kur(function(b)
		if e and e.type == "block" then
			if N.kurucu[k] then
				b(0.9, 0.9, 0.9, 0, 0.5, 0, R(168, 120, 74), M.WoodPlanks)
				if k == "torch" then
					b(0.3, 1.6, 0.3, 0, 1, 0, R(98, 66, 46), M.Wood)
					b(0.5, 0.5, 0.5, 0, 2, 0, R(255, 178, 72), M.Neon)
				end
			else
				b(1, 1, 1, 0, 0.6, 0, N.renk(k), N.malzeme(k))
			end
		elseif e and e.type == "potion" then
			local r = ({ p_heal = R(255, 82, 92), p_stam = R(126, 230, 96), p_fire = R(255, 146, 52), p_might = R(196, 96, 255), p_moon = R(150, 190, 255) })[k] or R(255, 255, 255)
			b(0.7, 0.7, 0.7, 0, 0.4, 0, r, M.Neon, 0, 0, 0, "top")
			b(0.3, 0.5, 0.3, 0, 0.9, 0, R(220, 236, 240), M.Glass)
			b(0.36, 0.2, 0.36, 0, 1.2, 0, R(150, 104, 66), M.Wood)
		elseif e and e.type == "food" then
			local r = ({ berries = R(206, 44, 74), rawmeat = R(224, 104, 100), cookedmeat = R(150, 86, 48), bread = R(216, 158, 84), stew = R(196, 110, 54), skewer = R(176, 96, 52), glowcap = R(96, 240, 190) })[k] or R(220, 180, 120)
			b(1, 0.55, 0.7, 0, 0.5, 0, r, M.SmoothPlastic)
			b(0.7, 0.3, 0.5, 0, 0.85, 0, r:Lerp(R(255, 255, 255), 0.2), M.SmoothPlastic)
		elseif e and e.type == "throw" then
			b(1, 1, 1, 0, 0.5, 0, R(44, 40, 50), M.Metal, 0, 0, 0, "top")
			b(0.2, 0.4, 0.2, 0, 1.1, 0, R(255, 160, 60), M.Neon)
		elseif e and e.type == "call" then
			b(0.7, 1.3, 0.7, 0, 0.6, 0, R(110, 104, 130), M.Slate, 0.4, 0.4, 0)
			b(0.4, 0.9, 0.8, 0, 0.6, 0, R(255, 122, 60), M.Neon, 0.4, 0.4, 0)
		else
			b(0.7, 0.7, 0.7, 0, 0.5, 0, ({ [0] = R(200, 190, 176), R(126, 214, 126), R(96, 160, 255), R(196, 110, 255), R(255, 186, 72) })[e and e.rar or 0], M.SmoothPlastic, 0.4, 0.6, 0)
		end
	end)
end

-- ── zırh: oyuncunun kendi karakterinin üstüne hafif parçalar ──
local ZK: { [number]: any } = { { R(150, 104, 66), R(112, 74, 48), M.Leather, nil }, { R(206, 212, 220), R(140, 148, 160), M.Metal, nil }, { R(116, 178, 232), R(60, 96, 156), M.Metal, R(120, 226, 255) }, { R(74, 52, 58), R(44, 32, 40), M.Metal, R(255, 110, 48) } }
--- { uzuv, r6 uzvu, boyut çarpanı, kayma (uzuv boyuna oranla), şekil }
function E.zirh(k: string): { any }
	local e = Esyalar[k]
	local z = ZK[math.clamp(e.tier or 1, 1, 4)]
	local a, b, mal, isik = z[1], z[2], z[3], z[4]
	local o = {}
	local function p(uz: string, r6: string, bx: number, by: number, bz: number, x: number, y: number, zz: number, renk: Color3, ma: any?, rx: number?, rzz: number?)
		table.insert(o, { uz, r6, V(bx, by, bz), V(x, y, zz), renk, ma or mal, rx or 0, rzz or 0 })
	end
	if e.slot == "helm" then
		p("Head", "Head", 1.12, 0.42, 1.14, 0, 0.4, 0, a)
		p("Head", "Head", 1.18, 0.14, 1.2, 0, 0.17, 0, b)
		p("Head", "Head", 0.16, 0.5, 1.2, 0, 0.62, 0, isik or b, if isik then M.Neon else mal)
		if e.tier >= 3 then
			p("Head", "Head", 0.14, 0.7, 0.2, 0.62, 0.66, 0, b, nil, 0, -0.4)
			p("Head", "Head", 0.14, 0.7, 0.2, -0.62, 0.66, 0, b, nil, 0, 0.4)
		end
	elseif e.slot == "chest" then
		p("UpperTorso", "Torso", 1.06, 0.74, 1.16, 0, 0.1, 0, a)
		p("UpperTorso", "Torso", 1.1, 0.14, 1.22, 0, -0.3, 0, b)
		p("UpperTorso", "Torso", 0.26, 0.3, 1.26, 0, 0.16, 0, isik or b, if isik then M.Neon else mal)
		p("LeftUpperArm", "Left Arm", 1.3, 0.42, 1.3, 0, 0.36, 0, a)
		p("RightUpperArm", "Right Arm", 1.3, 0.42, 1.3, 0, 0.36, 0, a)
		p("LeftLowerArm", "Left Arm", 1.16, 0.5, 1.16, 0, -0.08, 0, b)
		p("RightLowerArm", "Right Arm", 1.16, 0.5, 1.16, 0, -0.08, 0, b)
	elseif e.slot == "legs" then
		p("LowerTorso", "Torso", 1.08, 0.5, 1.16, 0, 0, 0, b)
		p("LeftUpperLeg", "Left Leg", 1.14, 0.6, 1.14, 0, 0.08, 0, a)
		p("RightUpperLeg", "Right Leg", 1.14, 0.6, 1.14, 0, 0.08, 0, a)
	else
		p("LeftLowerLeg", "Left Leg", 1.18, 0.52, 1.18, 0, -0.1, 0, a)
		p("RightLowerLeg", "Right Leg", 1.18, 0.52, 1.18, 0, -0.1, 0, a)
		p("LeftFoot", "Left Leg", 1.16, 1.1, 1.14, 0, 0, 0, b)
		p("RightFoot", "Right Leg", 1.16, 1.1, 1.14, 0, 0, 0, b)
	end
	return o
end

return E
