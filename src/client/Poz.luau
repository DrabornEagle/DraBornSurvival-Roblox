--!strict
-- Oyuncu karakterlerinin savaş hareketleri: Roblox'un kendi yürüyüşünün üstüne kemik kemik eklenir (R15 ve R6)
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local A, C = CFrame.Angles, CFrame.new
local smooth = I.O.smooth :: (number, number, number) -> number
local pi, sin = math.pi, math.sin
local P = {}
-- eklem adları: R15, R6
local EK: { [string]: { string } } = {
	kok = { "Root", "RootJoint" }, bel = { "Waist" }, bas = { "Neck", "Neck" }, sk = { "RightShoulder", "Right Shoulder" }, sd = { "RightElbow" }, lk = { "LeftShoulder", "Left Shoulder" }, ld = { "LeftElbow" }, sb = { "RightHip", "Right Hip" }, lb = { "LeftHip", "Left Hip" }, sz = { "RightKnee" }, lz = { "LeftKnee" },
}
type Kar = { k: Model, e: { [string]: any }, an: any?, w: number, blok: number, ger: number }
local karlar: { [Player]: Kar } = {}
local function kur(p: Player, k: Model)
	local e: { [string]: any } = {}
	for ad, l in EK do
		for _, n in l do
			for _, o in k:GetDescendants() do
				if o.Name == n and (o:IsA("Motor6D") or o.ClassName == "AnimationConstraint") and not e[ad] then
					local d = CFrame.identity
					if o:IsA("Motor6D") then
						d = o.C0.Rotation
					end
					e[ad] = { m = o, d = d, t = d:Inverse() }
				end
			end
		end
	end
	karlar[p] = { k = k, e = e, an = nil, w = 0, blok = 0, ger = 0 }
end

-- hareketler: her biri (u: 0..1, kombo) → eklem dönüşleri. sk/lk +X öne kaldırır
type Poz = { [string]: CFrame }
local HAR: { [string]: { any } } = {}
local function ara(u: number, l: { { number } }): (number, number, number)
	-- anahtar kareler: { u, x, y, z }
	for i = 2, #l do
		if u <= l[i][1] then
			local a, b = l[i - 1], l[i]
			local q = smooth(0, 1, (u - a[1]) / math.max(1e-4, b[1] - a[1]))
			return a[2] + (b[2] - a[2]) * q, a[3] + (b[3] - a[3]) * q, a[4] + (b[4] - a[4]) * q
		end
	end
	local s = l[#l]
	return s[2], s[3], s[4]
end
local function yap(sure: number, t: { [string]: { { number } } })
	return { sure, function(u: number): Poz
		local o: Poz = {}
		for ad, l in t do
			o[ad] = A(ara(u, l))
		end
		return o
	end }
end
local KESIS = {
	yap(0.42, { sk = { { 0, 0.6, 0, 0 }, { 0.22, 1.6, 0, 1.5 }, { 0.5, 1.4, 0, -0.9 }, { 0.75, 1.1, 0, -1 }, { 1, 0, 0, 0 } }, sd = { { 0, 0.3, 0, 0 }, { 0.22, 0.9, 0, 0 }, { 0.5, 0.05, 0, 0 }, { 1, 0.1, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.22, 0, -0.6, 0 }, { 0.5, -0.1, 0.65, 0 }, { 1, 0, 0, 0 } }, lk = { { 0, 0, 0, 0 }, { 0.5, -0.5, 0, -0.5 }, { 1, 0, 0, 0 } } }),
	yap(0.42, { sk = { { 0, 1.2, 0, -0.9 }, { 0.2, 1.5, 0, -1.1 }, { 0.5, 1.5, 0, 1.2 }, { 0.75, 1.2, 0, 1.3 }, { 1, 0, 0, 0 } }, sd = { { 0, 0.8, 0, 0 }, { 0.2, 1, 0, 0 }, { 0.5, 0.05, 0, 0 }, { 1, 0.1, 0, 0 } }, bel = { { 0, 0, 0.4, 0 }, { 0.2, 0, 0.6, 0 }, { 0.5, -0.1, -0.65, 0 }, { 1, 0, 0, 0 } }, lk = { { 0, 0, 0, 0 }, { 0.5, -0.4, 0, -0.6 }, { 1, 0, 0, 0 } } }),
	yap(0.52, { sk = { { 0, 1.5, 0, 0 }, { 0.28, 2.95, 0, 0.1 }, { 0.52, 0.7, 0, -0.1 }, { 0.76, 0.6, 0, -0.1 }, { 1, 0, 0, 0 } }, sd = { { 0, 0.6, 0, 0 }, { 0.28, 1.1, 0, 0 }, { 0.52, 0, 0, 0 }, { 1, 0.1, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.28, 0.35, -0.2, 0 }, { 0.52, -0.6, 0.1, 0 }, { 0.76, -0.5, 0, 0 }, { 1, 0, 0, 0 } }, lk = { { 0, 0.8, 0, 0 }, { 0.28, 1.6, 0, -0.3 }, { 0.52, -0.5, 0, -0.4 }, { 1, 0, 0, 0 } } }),
}
HAR.sword, HAR.axe, HAR.shovel = KESIS, KESIS, { KESIS[3], KESIS[3], KESIS[3] }
HAR.pickaxe = { KESIS[3], KESIS[3], KESIS[3] }
HAR.yumruk = {
	yap(0.34, { sk = { { 0, 0.5, 0, 0 }, { 0.25, 0.4, 0, 0.3 }, { 0.5, 1.6, 0, -0.2 }, { 1, 0, 0, 0 } }, sd = { { 0, 1.4, 0, 0 }, { 0.25, 2, 0, 0 }, { 0.5, 0, 0, 0 }, { 1, 0.2, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.25, 0, -0.4, 0 }, { 0.5, 0, 0.5, 0 }, { 1, 0, 0, 0 } } }),
	yap(0.34, { lk = { { 0, 0.5, 0, 0 }, { 0.25, 0.4, 0, -0.3 }, { 0.5, 1.6, 0, 0.2 }, { 1, 0, 0, 0 } }, ld = { { 0, 1.4, 0, 0 }, { 0.25, 2, 0, 0 }, { 0.5, 0, 0, 0 }, { 1, 0.2, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.25, 0, 0.4, 0 }, { 0.5, 0, -0.5, 0 }, { 1, 0, 0, 0 } } }),
	yap(0.4, { sk = { { 0, 0.5, 0, 0 }, { 0.3, -0.7, 0, 0.3 }, { 0.55, 2.4, 0, 0 }, { 1, 0, 0, 0 } }, sd = { { 0, 1.2, 0, 0 }, { 0.3, 1.8, 0, 0 }, { 0.55, 0.6, 0, 0 }, { 1, 0.2, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.3, -0.3, -0.4, 0 }, { 0.55, 0.25, 0.5, 0 }, { 1, 0, 0, 0 } } }),
}
HAR.dagger = {
	yap(0.28, { sk = { { 0, 0.8, 0, 0 }, { 0.25, 0.8, 0, 0.8 }, { 0.5, 1.5, 0, -0.7 }, { 1, 0, 0, 0 } }, sd = { { 0, 1, 0, 0 }, { 0.25, 1.4, 0, 0 }, { 0.5, 0.1, 0, 0 }, { 1, 0.1, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.5, 0, 0.5, 0 }, { 1, 0, 0, 0 } } }),
	yap(0.28, { sk = { { 0, 1.2, 0, -0.8 }, { 0.5, 1.4, 0, 1 }, { 1, 0, 0, 0 } }, sd = { { 0, 1, 0, 0 }, { 0.5, 0.1, 0, 0 }, { 1, 0.1, 0, 0 } }, bel = { { 0, 0, 0.3, 0 }, { 0.5, 0, -0.5, 0 }, { 1, 0, 0, 0 } } }),
	yap(0.36, { sk = { { 0, 1, 0, 0 }, { 0.3, 0.3, 0, 0.2 }, { 0.55, 1.65, 0, -0.1 }, { 1, 0, 0, 0 } }, sd = { { 0, 1, 0, 0 }, { 0.3, 1.9, 0, 0 }, { 0.55, 0, 0, 0 }, { 1, 0.1, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.3, 0, -0.5, 0 }, { 0.55, -0.2, 0.6, 0 }, { 1, 0, 0, 0 } } }),
}
local CEKIC = { sk = { { 0, 1.2, 0, -0.2 }, { 0.38, 2.9, 0, -0.2 }, { 0.55, 0.6, 0, -0.3 }, { 0.78, 0.5, 0, -0.3 }, { 1, 0, 0, 0 } }, lk = { { 0, 1.2, 0, 0.3 }, { 0.38, 2.9, 0, 0.4 }, { 0.55, 0.6, 0, 0.5 }, { 0.78, 0.5, 0, 0.5 }, { 1, 0, 0, 0 } }, sd = { { 0, 0.4, 0, 0 }, { 0.38, 0.8, 0, 0 }, { 0.55, 0, 0, 0 }, { 1, 0, 0, 0 } }, ld = { { 0, 0.6, 0, 0 }, { 0.38, 1, 0, 0 }, { 0.55, 0.3, 0, 0 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.38, 0.4, 0, 0 }, { 0.55, -0.8, 0, 0 }, { 0.78, -0.7, 0, 0 }, { 1, 0, 0, 0 } } }
HAR.hammer = { yap(0.6, CEKIC), yap(0.6, CEKIC), yap(0.72, CEKIC) }
local MIZ = { sk = { { 0, 0.4, 0, 0.1 }, { 0.3, -0.2, 0, 0.2 }, { 0.5, 1.5, 0, -0.1 }, { 0.7, 1.4, 0, -0.1 }, { 1, 0, 0, 0 } }, sd = { { 0, 0.8, 0, 0 }, { 0.3, 1.7, 0, 0 }, { 0.5, 0, 0, 0 }, { 1, 0, 0, 0 } }, lk = { { 0, 1, 0, 0.3 }, { 0.3, 1.2, 0, 0.5 }, { 0.5, 0.9, 0, 0.5 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.3, 0, -0.6, 0 }, { 0.5, -0.25, 0.5, 0 }, { 1, 0, 0, 0 } } }
HAR.spear = { yap(0.44, MIZ), KESIS[1], yap(0.52, MIZ) }
HAR.asa = {
	yap(0.42, { sk = { { 0, 1, 0, 0 }, { 0.25, 2.3, 0, 0.2 }, { 0.5, 1.5, 0, -0.1 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.25, 0.15, -0.3, 0 }, { 0.5, -0.15, 0.3, 0 }, { 1, 0, 0, 0 } }, lk = { { 0, 0, 0, 0 }, { 0.5, 0.9, 0, -0.3 }, { 1, 0, 0, 0 } } }),
	yap(0.42, { sk = { { 0, 1.4, 0, -0.6 }, { 0.5, 1.5, 0, 0.5 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0.3, 0 }, { 0.5, 0, -0.3, 0 }, { 1, 0, 0, 0 } } }),
	yap(0.5, { sk = { { 0, 1, 0, 0 }, { 0.35, 2.9, 0, 0 }, { 0.55, 1.4, 0, 0 }, { 1, 0, 0, 0 } }, lk = { { 0, 1, 0, 0 }, { 0.35, 2.7, 0, 0 }, { 0.55, 1.4, 0, 0 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.35, 0.3, 0, 0 }, { 0.55, -0.3, 0, 0 }, { 1, 0, 0, 0 } } }),
}
HAR.ok = { yap(0.34, { lk = { { 0, 1.57, 0, 0 }, { 0.6, 1.57, 0, 0 }, { 1, 0, 0, 0 } }, sk = { { 0, 1.57, 0, 0.6 }, { 0.25, 1.1, 0, 1.5 }, { 1, 0, 0, 0 } }, sd = { { 0, 1.4, 0, 0 }, { 0.25, 0.4, 0, 0 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, -0.7, 0 }, { 0.6, 0, -0.6, 0 }, { 1, 0, 0, 0 } }, bas = { { 0, 0, 0.6, 0 }, { 0.6, 0, 0.5, 0 }, { 1, 0, 0, 0 } } }) }
HAR.at = { yap(0.44, { sk = { { 0, 1, 0, 0 }, { 0.3, 2.9, 0, 0.3 }, { 0.55, 1, 0, -0.2 }, { 1, 0, 0, 0 } }, sd = { { 0, 0.8, 0, 0 }, { 0.3, 1.4, 0, 0 }, { 0.55, 0, 0, 0 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.3, 0.25, -0.5, 0 }, { 0.55, -0.35, 0.4, 0 }, { 1, 0, 0, 0 } } }) }
HAR.yuvarlan = { { 0.5, function(u: number): Poz
	local q = smooth(0, 0.16, u) * smooth(1, 0.8, u)
	return { kok = C(0, -1.1 * q, 0) * A(-2 * pi * smooth(0, 0.92, u), 0, 0), sk = A(1.3 * q, 0, 0), lk = A(1.3 * q, 0, 0), sd = A(1.6 * q, 0, 0), ld = A(1.6 * q, 0, 0), sb = A(1.9 * q, 0, 0), lb = A(1.9 * q, 0, 0), sz = A(-2.1 * q, 0, 0), lz = A(-2.1 * q, 0, 0), bel = A(-0.6 * q, 0, 0), bas = A(-0.5 * q, 0, 0) }
end } }
-- yetenek duruşları
local KALDIR = yap(0.8, { sk = { { 0, 0.5, 0, 0 }, { 0.3, 2.7, 0, 0.35 }, { 0.6, 2.6, 0, 0.35 }, { 1, 0, 0, 0 } }, lk = { { 0, 0.5, 0, 0 }, { 0.3, 2.7, 0, -0.35 }, { 0.6, 2.6, 0, -0.35 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.3, 0.3, 0, 0 }, { 0.6, 0.25, 0, 0 }, { 1, 0, 0, 0 } }, bas = { { 0, 0, 0, 0 }, { 0.3, 0.35, 0, 0 }, { 0.6, 0.3, 0, 0 }, { 1, 0, 0, 0 } } })
local ITIS = yap(0.55, { sk = { { 0, 0.4, 0, 0 }, { 0.3, 0.3, 0, 0.3 }, { 0.5, 1.6, 0, 0.1 }, { 0.75, 1.5, 0, 0.1 }, { 1, 0, 0, 0 } }, lk = { { 0, 0.4, 0, 0 }, { 0.3, 0.3, 0, -0.3 }, { 0.5, 1.6, 0, -0.1 }, { 0.75, 1.5, 0, -0.1 }, { 1, 0, 0, 0 } }, sd = { { 0, 1, 0, 0 }, { 0.3, 1.9, 0, 0 }, { 0.5, 0.1, 0, 0 }, { 1, 0, 0, 0 } }, ld = { { 0, 1, 0, 0 }, { 0.3, 1.9, 0, 0 }, { 0.5, 0.1, 0, 0 }, { 1, 0, 0, 0 } }, bel = { { 0, 0, 0, 0 }, { 0.3, 0.2, 0, 0 }, { 0.5, -0.35, 0, 0 }, { 1, 0, 0, 0 } } })
local DONUS: { any } = { 0.5, function(u: number): Poz
	local q = smooth(0, 0.15, u) * smooth(1, 0.8, u)
	return { kok = A(0, -2 * pi * smooth(0.05, 0.85, u), 0), sk = A(0.3 * q, 0, 1.45 * q), lk = A(0.3 * q, 0, -1.45 * q), bel = A(-0.15 * q, 0, 0) }
end }
local COKUS: { any } = { 0.95, function(u: number): Poz
	local q = smooth(0, 0.35, u) * smooth(0.98, 0.6, u)
	return { sk = A(2.9 * q, 0, 0), lk = A(2.9 * q, 0, 0), sb = A(1.3 * q, 0, 0), sz = A(-1.7 * q, 0, 0), lb = A(-0.3 * q, 0, 0), lz = A(-1 * q, 0, 0), bel = A(0.35 * q - 0.8 * smooth(0.75, 0.85, u) * smooth(1, 0.9, u), 0, 0) }
end }
local PENCE: { any } = { 2, function(u: number): Poz
	local f = u * 44
	return { kok = A(0, -f * 0.7, 0), sk = A(1.5 + sin(f) * 0.6, 0, sin(f * 1.3) * 1), lk = A(1.5 - sin(f) * 0.6, 0, -sin(f * 1.3 + 1) * 1), bel = A(-0.2, sin(f) * 0.4, 0) }
end }
local YET: { [string]: any } = {
	kor = KESIS[1], hucum = ITIS, duvar = KALDIR, meteor = COKUS, adim = ITIS, yelpaze = HAR.dagger[1], duman = HAR.at[1], binpence = PENCE, delici = HAR.ok[1], sicra = COKUS, yagmur = HAR.ok[1], yildirim = KALDIR, yildiz = ITIS, ayaz = KALDIR, sifa = KALDIR, cokus = KALDIR, ruhmizrak = HAR.at[1],
	kapan = KESIS[3], nefes = KALDIR, ata = ITIS, sarsinti = HAR.hammer[3], taret = KESIS[3], zirh = KALDIR, dagkiran = HAR.hammer[3], donus = DONUS,
}

function P.oynat(p: Player, ad: string, ko: any)
	local k = karlar[p]
	if not k then
		return
	end
	if ad == "ger" then
		k.ger = os.clock()
		return
	end
	if ad == "ok" then
		k.ger = 0
	end
	local h
	if ad == "yetenek" then
		h = YET[ko] or KALDIR
	else
		local l = HAR[ad]
		h = l and (l[(tonumber(ko) or 0) + 1] or l[1])
	end
	if h then
		k.an = { h = h, t = os.clock() }
	end
end
I.uzerine("anim", function(uid, ad, ko)
	local p = Players:GetPlayerByUserId(uid)
	if p and not (p == I.oyuncu and ad ~= "yetenek") then
		P.oynat(p, ad, ko)
	end
end)

local GER: Poz = { lk = A(1.57, 0, 0), sk = A(1.5, 0, 0.75), sd = A(1.75, 0, 0), bel = A(0, -0.75, 0), bas = A(0, 0.65, 0) }
local BLOK: Poz = { lk = A(1.35, 0, 0.55), ld = A(1.1, 0, 0), bel = A(-0.12, -0.25, 0), sk = A(0.2, 0, 0.3) }
local function uygula(k: Kar, ad: string, T: CFrame, w: number)
	local e = k.e[ad]
	if e and w > 0.01 then
		local m = e.m
		local hd = e.t * T * e.d
		m.Transform = m.Transform:Lerp(hd, w)
	end
end
Run.PreSimulation:Connect(function(dt)
	local kam = workspace.CurrentCamera
	local n = os.clock()
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local k = karlar[p]
		if not c then
			karlar[p] = nil
			continue
		end
		if not k or k.k ~= c then
			if c:FindFirstChildOfClass("Humanoid") and (c:FindFirstChild("Head")) then
				kur(p, c)
				k = karlar[p]
			else
				continue
			end
		end
		local r = c:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not k or not r or (kam and (kam.CFrame.Position - r.Position).Magnitude > 190) then
			continue
		end
		if next(k.e) == nil then
			karlar[p] = nil -- eklemler henüz yüklenmedi
			continue
		end
		-- savunma duruşu
		k.blok += ((if c:GetAttribute("Blok") then 1 else 0) - k.blok) * math.min(1, dt * 14)
		if k.blok > 0.02 then
			for ad, T in BLOK do
				uygula(k, ad, T, k.blok)
			end
		end
		if k.ger > 0 then
			if n - k.ger > 6 then
				k.ger = 0
			end
			local w = smooth(0, 0.2, n - k.ger)
			for ad, T in GER do
				uygula(k, ad, T, w)
			end
		end
		local a = k.an
		if a then
			local u = (n - a.t) / a.h[1]
			if u >= 1 then
				k.an = nil
			else
				local w = smooth(0, 0.1, u) * smooth(1, 0.82, u)
				for ad, T in a.h[2](u) do
					uygula(k, ad, T, if ad == "kok" then 1 else w)
				end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p)
	karlar[p] = nil
end)
P.HAR, P.YET, P.GER, P.BLOK, P.EK = HAR, YET, GER, BLOK, EK
return P
