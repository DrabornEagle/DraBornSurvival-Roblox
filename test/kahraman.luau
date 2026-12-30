-- Tanıtım görselleri için: oyunun zırh ve silahlarını giymiş blok Roblox karakterleri → JSON
local D = require("./dok")
local M = D.M
local rbx = M.rbx
local C, A, V, Color = rbx.CFrame.new, rbx.CFrame.Angles, rbx.Vector3.new, rbx.Color3.fromRGB
local E = M.gerek.istemci(M.game:GetService("ReplicatedStorage").Ortak.EsyaModel)
local o = {}
local rad = math.rad
local function kisi(ad, k)
	local l, uz = {}, {}
	local function parca(cf, s, renk, mal, sekil)
		local x, y, z, a, b, c, d, e, f, g, h, i = cf:GetComponents()
		table.insert(l, { sekil or "k", x, y, z, a, b, c, d, e, f, g, h, i, s.X, s.Y, s.Z, math.floor(renk.R * 255), math.floor(renk.G * 255), math.floor(renk.B * 255), mal or "SmoothPlastic", 0 })
	end
	local function u(n, cf, s, renk)
		uz[n] = { cf, s }
		parca(cf, s, renk)
	end
	local ten, ust, alt = k.ten, k.ust, k.alt
	local bel = C(0, 2.7, 0) * A(rad(k.egil or 0), 0, 0)
	u("LowerTorso", bel * C(0, 0.2, 0), V(2, 0.4, 1), alt)
	local gov = bel * C(0, 0.4, 0) * A(rad(k.egil or 0), rad(k.don or 0), 0)
	u("UpperTorso", gov * C(0, 0.8, 0), V(2, 1.6, 1), ust)
	local bas = gov * C(0, 1.6, 0) * A(rad(k.bas or 0), rad(-(k.don or 0) + (k.bak or 0)), 0) * C(0, 0.6, 0)
	u("Head", bas, V(1.2, 1.2, 1.2), ten)
	for _, s in { -1, 1 } do -- yüz
		parca(bas * C(0.26 * s, 0.08, -0.6), V(0.15, 0.3, 0.06), Color(20, 18, 26))
		parca(bas * C(0.26 * s, 0.36, -0.6) * A(0, 0, rad(14 * s)), V(0.34, 0.07, 0.06), k.sac)
	end
	parca(bas * C(0, -0.29, -0.6), V(0.36, 0.09, 0.06), Color(70, 26, 26))
	for _, s in { -1, 1 } do
		parca(bas * C(0.22 * s, -0.24, -0.6) * A(0, 0, rad(38 * s)), V(0.16, 0.08, 0.06), Color(70, 26, 26))
	end
	parca(bas * C(0, 0.62, 0.05), V(1.3, 0.3, 1.3), k.sac)
	parca(bas * C(0, 0.2, 0.52), V(1.3, 0.9, 0.34), k.sac)
	for n, q in { Left = { -1, k.sol }, Right = { 1, k.sag } } do
		local s, p = q[1], q[2]
		local om = gov * C(1.5 * s, 1.35, 0) * A(rad(p[1]), rad(p[4] or 0), rad(p[2] * s))
		u(n .. "UpperArm", om * C(0, -0.4, 0), V(1, 1.15, 1), ust)
		local dir = om * C(0, -0.95, 0) * A(rad(p[3]), 0, 0)
		u(n .. "LowerArm", dir * C(0, -0.45, 0), V(1, 1.05, 1), ust)
		u(n .. "Hand", dir * C(0, -1.05, 0), V(1, 0.3, 1), ten)
	end
	for n, q in { Left = { -1, k.solB }, Right = { 1, k.sagB } } do
		local s, p = q[1], q[2]
		local kal = C(0.5 * s, 2.7, 0) * A(rad(p[1]), 0, rad(p[3] * s))
		u(n .. "UpperLeg", kal * C(0, -0.6, 0), V(1, 1.2, 1), alt)
		local dz = kal * C(0, -1.2, 0) * A(rad(p[2]), 0, 0)
		u(n .. "LowerLeg", dz * C(0, -0.6, 0), V(1, 1.2, 1), alt)
		u(n .. "Foot", dz * C(0, -1.32, 0), V(1, 0.3, 1), alt)
	end
	for _, y in k.zirh do
		for _, q in E.zirh(y) do
			local a = uz[q[1]]
			if a and not (k.yuzAcik and q[1] == "Head" and q[4].Y < 0.3) then
				parca(a[1] * C(a[2] * q[4]) * A(q[7], 0, q[8]), a[2] * q[3], q[5], q[6].Name)
			end
		end
	end
	local function tak(ad_, cf)
		local m = E.eldeki(ad_)
		local pv = m:GetPivot()
		for _, q in m:GetDescendants() do
			if q:IsA("BasePart") and q.Transparency < 0.9 then
				table.insert(l, D.parca(q, cf * pv:Inverse() * q.CFrame))
			end
		end
	end
	if k.silah then
		tak(k.silah, uz.RightHand[1] * A(rad(k.silahAci or -90), 0, 0))
	end
	if k.kalkan then
		local a = uz.LeftLowerArm
		tak(k.kalkan, a[1] * C(-0.75, -0.2, 0) * A(0, rad(90), 0))
	end
	o[ad] = l
	print(ad, #l)
end
local function set(n)
	return { "helm" .. n, "chest" .. n, "legs" .. n, "boots" .. n }
end
local TEN = { Color(234, 184, 146), Color(204, 142, 105), Color(255, 204, 153), Color(124, 92, 70) }
kisi("sovalye", { ten = TEN[1], sac = Color(92, 52, 30), ust = Color(178, 44, 44), alt = Color(50, 48, 62), zirh = set(4), silah = "sword_dragon", kalkan = "shield_dragon", egil = 4, don = 16, bas = 4, bak = 4, sag = { 118, 26, 22 }, sol = { 6, 26, 34 }, sagB = { -16, -14, 7 }, solB = { 20, -16, 7 }, silahAci = -158 })
kisi("okcu", { ten = TEN[3], sac = Color(214, 160, 60), ust = Color(44, 122, 82), alt = Color(60, 52, 44), zirh = { "chest2", "legs2", "boots2" }, silah = "bow_sky", egil = 2, don = 30, bak = 0, sag = { 88, 4, 0 }, sol = { 80, -30, 70 }, sagB = { 12, -8, 8 }, solB = { -12, -8, 8 }, silahAci = -90 })
kisi("bilge", { ten = TEN[4], sac = Color(236, 236, 250), ust = Color(58, 82, 190), alt = Color(38, 40, 86), zirh = { "chest3", "boots3" }, silah = "staff_dragon", egil = 0, don = 10, bak = 8, sag = { 62, 16, 40 }, sol = { 110, 30, 14 }, sagB = { 8, -6, 6 }, solB = { -10, -6, 6 }, silahAci = -100 })
kisi("golge", { ten = TEN[2], sac = Color(40, 34, 48), ust = Color(92, 54, 150), alt = Color(34, 30, 44), zirh = set(3), silah = "dagger_dragon", egil = 12, don = 24, bas = -16, bak = 0, sag = { 78, 20, 50 }, sol = { -30, 20, 40 }, sagB = { -28, -26, 8 }, solB = { 42, -46, 8 }, silahAci = -135 })
kisi("demirci", { ten = TEN[1], sac = Color(150, 60, 30), ust = Color(170, 110, 40), alt = Color(66, 48, 36), zirh = { "chest4", "legs4", "boots4" }, silah = "hammer_dragon", egil = 4, don = 14, bak = 0, sag = { 112, 30, 20 }, sol = { 4, 22, 40 }, sagB = { -14, -10, 9 }, solB = { 18, -14, 9 }, silahAci = -150 })
D.yaz(M.args[2], o)
