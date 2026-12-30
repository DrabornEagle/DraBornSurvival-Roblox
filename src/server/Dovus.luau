--!strict
-- Vuruş, ok, asa, bomba, savunma, kaçınma ve 24 yetenek
local RS = game:GetService("ReplicatedStorage")
local Ortak = RS:WaitForChild("Ortak")
local Siniflar = require(Ortak:WaitForChild("Veri"):WaitForChild("Siniflar") :: ModuleScript) :: any
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local U = require(script.Parent:WaitForChild("Oyuncular") :: ModuleScript) :: any
local G = require(script.Parent:WaitForChild("Doga") :: ModuleScript) :: any
local B = require(script.Parent:WaitForChild("Insa") :: ModuleScript) :: any
local K, O, Esyalar, Arazi = S.K, S.O, S.Esyalar, S.Arazi
local V, C = Vector3.new, CFrame.new
local I = U.istek
local F = {}
S.Dovus = F
type Oy = any

local function vektor(v: any): boolean
	return typeof(v) == "Vector3" and v == v and math.abs(v.X) < 9000 and math.abs(v.Y) < 9000 and math.abs(v.Z) < 9000
end

--- silah hasarı (kritik dahil)
function F.hasar(oy: Oy, carp: number, silah: any?): (number, boolean)
	local s = silah or oy.c.inv[oy.c.hot]
	local h = K.hasar(s)
	if not s or not Esyalar[s.k] or Esyalar[s.k].type ~= "weapon" then
		if silah == nil and carp >= 0 then
			h = K.hasar(s)
		end
	end
	local m = S.etkin(oy, "might")
	local crit = S.rnd:NextNumber() < oy.d.crit
	h *= oy.d.atk * carp * (if m then 1 + m.v else 1) * S.rnd:NextNumber(0.92, 1.08) * (if crit then 1.8 else 1)
	if S.eglence then
		h *= 1.4
	end
	return h, crit
end
--- yetenekler için kısayoldaki en iyi silah
local function enIyi(oy: Oy): any
	local b, bh = oy.c.inv[oy.c.hot], 0
	for i = 1, K.KISAYOL do
		local s = oy.c.inv[i]
		if s and Esyalar[s.k].type == "weapon" and K.hasar(s) > bh then
			b, bh = s, K.hasar(s)
		end
	end
	return b
end

local ACI: { [string]: number } = { sword = 1.15, dagger = 1, hammer = 1.25, spear = 0.6, axe = 1, pickaxe = 0.9, shovel = 0.9 }
local KB: { [string]: number } = { sword = 5, dagger = 2, hammer = 10, spear = 6, axe = 6, pickaxe = 4, shovel = 5 }

local function silahEtki(e: any, o: any)
	local fx = e.fx
	if fx == "leech" then
		o.emme = 0.12
	elseif fx == "poison" then
		o.poison = 90
	elseif fx == "burn" then
		o.burn = 70
	elseif fx == "frost" then
		o.slow = 2.5
		o.stun = 0.6
	end
end

function I.ger(oy: Oy)
	oy.gerT = os.clock()
	S.fxh(oy.hrp.Position, "anim", oy.p.UserId, "ger")
end

--- vuruş: hedef noktası, istemcinin kilitlediği canlı, işaret edilen blok/arazi
function I.vur(oy: Oy, hedef: any, kilit: any, blok: any)
	if not S.canli(oy) or not vektor(hedef) or S.etkin(oy, "sersem") then
		return
	end
	local g = os.clock()
	local s = oy.c.inv[oy.c.hot]
	local e = s and Esyalar[s.k]
	local tur = e and e.kind
	local silahMi = e and (e.type == "weapon" or e.type == "tool")
	local bekle = if silahMi then e.spd else 0.45
	if g - oy.vurT < bekle * 0.86 then
		return
	end
	local p = oy.hrp.Position
	local bak = V(hedef.X - p.X, 0, hedef.Z - p.Z)
	bak = if bak.Magnitude > 0.5 then bak.Unit else V(oy.hrp.CFrame.LookVector.X, 0, oy.hrp.CFrame.LookVector.Z).Unit
	oy.blok = false
	local gizli = S.etkin(oy, "hide")
	local yon = (hedef - (p + V(0, 1, 0)))
	yon = if yon.Magnitude > 1 then yon.Unit else bak
	if tur == "bow" then
		local ger = math.clamp((g - (oy.gerT or g)) / 0.75, 0.25, 1)
		oy.gerT = nil
		oy.vurT = g
		if not S.eglence and not K.al(oy.c, "arrow", 1) then
			S.soyle(oy, "Okun bitti! Çantadan ok üret ya da Pırpır’dan al", "#ff9a7a")
			return
		end
		oy.kirli = true
		local h, cr = F.hasar(oy, ger * (if gizli then 3 else 1) * (if ger >= 1 then 1.15 else 1), s)
		oy.bf.hide = nil
		S.fxh(p, "anim", oy.p.UserId, "ok")
		S.mermi({
			tip = "arrow", oy = oy, p = p + V(0, 1.4, 0) + bak * 2, v = yon * (90 + 130 * ger) + V(0, 3, 0), g = 34, r = 0.9, omur = 2.6, renk = if ger >= 1 then "#ffe9a8" else nil,
			vur = function(q, y)
				local o = { oy = oy, crit = cr, kb = 3 * ger, p = y }
				silahEtki(e, o)
				S.canliVur(q, h, o)
			end,
		})
		return
	elseif tur == "staff" then
		oy.vurT = g
		oy.kombo = (oy.kombo + 1) % 3
		local h, cr = F.hasar(oy, if gizli then 3 else 1, s)
		oy.bf.hide = nil
		S.fxh(p, "anim", oy.p.UserId, "asa", oy.kombo)
		local t = type(kilit) == "number" and S.canlilar[kilit]
		S.mermi({
			tip = "star", oy = oy, p = p + V(0, 2, 0) + bak * 2.4, v = yon * 105, r = 1.2, omur = 1.6, ev = if t and (t.p - p).Magnitude < 100 then kilit else nil, don = 5, renk = if (e.tier or 0) >= 4 then "#ff9a4a" else "#8fb4ff",
			vur = function(q, y)
				S.canliVur(q, h, { oy = oy, crit = cr, kb = 2, p = y })
			end,
		})
		return
	end
	-- yakın dövüş
	oy.vurT = g
	oy.kombo = if g - oy.komboT < bekle + 0.75 then (oy.kombo + 1) % 3 else 0
	oy.komboT = g
	local ko = oy.kombo
	S.fxh(p, "anim", oy.p.UserId, tur or "yumruk", ko)
	local uz = (if silahMi then e.reach else 2.4) * 2.7 + 1.2
	local aci = ACI[tur or ""] or 0.9
	local gecik = if tur == "hammer" then 0.24 else 0.1
	task.delay(gecik, function()
		if not S.canli(oy) then
			return
		end
		p = oy.hrp.Position
		local carp = (if ko == 2 then 1.5 elseif ko == 1 then 1.1 else 1) * (if gizli then 3 else 1)
		local vurdu = 0
		local merkez = p
		if tur == "hammer" and ko == 2 then -- son vuruş yeri sarsar
			merkez = p + bak * 5
			S.fx(V(merkez.X, p.Y - 2.8, merkez.Z), "sarsinti", 11, "#ffb52e")
		end
		for _, q in S.icinde(merkez, if tur == "hammer" and ko == 2 then 11 else uz) do
			local dx, dz = q.p.X - p.X, q.p.Z - p.Z
			local d = math.sqrt(dx * dx + dz * dz)
			local ok = d < q.r + 3 or math.abs(O.acifark(O.yaw(dx, dz), O.yaw(bak.X, bak.Z))) < aci + math.atan2(q.r, math.max(1, d))
			if ok or (tur == "hammer" and ko == 2) then
				local h, cr = F.hasar(oy, carp * (if vurdu > 0 then 0.7 else 1), s)
				local o = { oy = oy, crit = cr or gizli ~= nil, kb = (KB[tur or ""] or 3) * (if ko == 2 then 1.6 else 1), up = if ko == 2 then 2 else 0 }
				if tur == "hammer" then
					o.stun = if ko == 2 then 0.9 else 0.35
				end
				if e then
					silahEtki(e, o)
				end
				S.canliVur(q, h, o)
				vurdu += 1
			end
		end
		if vurdu > 0 then
			oy.bf.hide = nil
			if e and e.fx == "pull" and ko == 2 then
				S.fx(p, "girdap", 26, "#3dffe0")
				for _, q in S.icinde(p, 28) do
					if not q.boss then
						local y = p - q.p
						q.v += V(y.X, 0, y.Z) * 2.2 + V(0, 14, 0)
						S.canliVur(q, F.hasar(oy, 0.5, s), { oy = oy, sessiz = true })
					end
				end
			end
			return
		end
		-- canlı yoksa: blok, doğa, arazi
		local alet = if e and e.type == "tool" then e.kind elseif tur == "axe" then "axe" else nil
		local sev = if e and alet then e.tier or 0 else 0
		if typeof(blok) == "Instance" and blok:IsA("Model") and blok:IsDescendantOf(workspace) and blok:GetAttribute("Blok") and blok.PrimaryPart and (blok.PrimaryPart.Position - p).Magnitude < 24 then
			if B.vur(oy, blok, alet, sev) then
				return
			end
		end
		local guc = if e and silahMi then math.max(4, (e.mine or 1) * 3.2 + (if e.type == "tool" then 5 else 2)) else 4
		if e and e.fx == "burn" then
			guc = 200
		end
		local d = G.bul(p, bak, 9, hedef)
		if d then
			G.vur(oy, d, guc, alet, sev)
			return
		end
		if (alet == "pickaxe" or alet == "shovel") and typeof(blok) == "Vector3" and vektor(blok) then
			B.kaz(oy, blok, alet, sev)
		end
	end)
end

function F.bomba(oy: Oy)
	local g = os.clock()
	local s = oy.c.inv[oy.c.hot]
	if not s or s.k ~= "bomb" or (oy.bomT or 0) > g then
		return
	end
	oy.bomT = g + 0.8
	s.n -= 1
	if s.n <= 0 then
		oy.c.inv[oy.c.hot] = false
		U.eldeki(oy)
	end
	oy.kirli = true
	S.fxh(oy.hrp.Position, "anim", oy.p.UserId, "at")
	local bak = oy.nisan or oy.hrp.CFrame.LookVector
	local function patla(q: Vector3)
		S.fx(q, "patlama", 11, "#ff9a4a")
		for _, e in S.icinde(q, 11) do
			S.canliVur(e, 60 * oy.d.atk * (1 + oy.c.lv * 0.06), { oy = oy, kb = 10, up = 8, burn = 20 })
		end
	end
	S.mermi({ tip = "bomb", oy = oy, p = oy.hrp.Position + V(0, 2, 0), v = bak * 58 + V(0, 34, 0), g = 90, r = 1.2, omur = 3, vur = function() end, son = patla })
end

function I.blok(oy: Oy, v: any)
	if v == true and S.canli(oy) and not S.etkin(oy, "yorgun") then
		if not oy.blok then
			oy.blok = true
			oy.blokT = os.clock()
		end
	else
		oy.blok = false
	end
	if oy.kar then
		oy.kar:SetAttribute("Blok", oy.blok)
	end
end
function I.kac(oy: Oy)
	local g = os.clock()
	if not S.canli(oy) or g - (oy.kacmaT or 0) < 0.62 or oy.st < 16 then
		return
	end
	oy.kacmaT = g
	oy.st -= if S.etkin(oy, "wind") then 0 else 18
	oy.iT = g + 0.46
	oy.blok = false
	S.fxh(oy.hrp.Position, "anim", oy.p.UserId, "yuvarlan")
end
--- istemcinin nişan yönü (bomba ve yetenekler için)
function I.nisan(oy: Oy, v: any)
	if vektor(v) and v.Magnitude > 0.5 and v.Magnitude < 2 then
		oy.nisan = v.Unit
	end
end

-- ── yetenekler ──
local M = 3 -- 1 metre ≈ 3 birim
local Y: { [string]: (any) -> () } = {}

function I.yetenek(oy: Oy, no: any, hedef: any, kilit: any)
	local sn = Siniflar.Harita[oy.c.cls]
	local sk = type(no) == "number" and sn.skills[no]
	local g = os.clock()
	if not sk or not S.canli(oy) or not vektor(hedef) or S.etkin(oy, "sersem") then
		return
	end
	if oy.c.lv < sk.lv then
		S.soyle(oy, `{sk.name}: seviye {sk.lv} gerekli`, "#ff9a7a")
		return
	end
	if (oy.cd[sk.key] or 0) > g + 0.1 then
		return
	end
	if oy.c.mp < sk.mp and not S.eglence then
		S.soyle(oy, "Özün yetmiyor", "#8fb4ff")
		return
	end
	if not S.eglence then
		oy.c.mp -= sk.mp
	end
	local cd = if S.eglence then 0.4 else sk.cd
	oy.cd[sk.key] = g + cd
	S.yolla(oy, "bekleme", no, cd)
	local p = oy.hrp.Position
	local t = type(kilit) == "number" and S.canlilar[kilit] or nil
	if t and (t.oldu or (t.p - p).Magnitude > 110) then
		t = nil
	end
	local yn = V(hedef.X - p.X, 0, hedef.Z - p.Z)
	local uz = math.min(24 * M, yn.Magnitude)
	yn = if yn.Magnitude > 0.5 then yn.Unit else V(oy.hrp.CFrame.LookVector.X, 0, oy.hrp.CFrame.LookVector.Z).Unit
	local T = if t then t.p else p + yn * uz
	T = V(T.X, Arazi.zemin(T.X, p.Y + 14, T.Z), T.Z)
	local silah = enIyi(oy)
	local pw = oy.d.sk / oy.d.atk
	local ayak = V(p.X, p.Y - 2.9, p.Z)
	local x: any = { oy = oy, p = p, ayak = ayak, yn = yn, yaw = O.yaw(yn.X, yn.Z), T = T, t = t, renk = sk.col }
	function x.vur(e: any, mul: number, o: any?)
		local h, cr = F.hasar(oy, mul * pw * (if S.etkin(oy, "hide") then 2 else 1), silah)
		local q = o or {}
		q.oy, q.crit = oy, cr or q.crit
		S.canliVur(e, h, q)
	end
	function x.daire(c: Vector3, r: number, mul: number, o: any?): number
		local l = S.icinde(c, r * M)
		for _, e in l do
			local q = table.clone(o or {})
			local d = V(e.p.X - c.X, 0, e.p.Z - c.Z)
			q.yon = if d.Magnitude > 0.3 then d.Unit else yn
			x.vur(e, mul, q)
		end
		return #l
	end
	function x.yak(): number
		return 14 + oy.c.lv * 2.4
	end
	function x.simdi(): Vector3
		return if oy.hrp then oy.hrp.Position else p
	end
	function x.mermi(q: any)
		q.oy = oy
		q.renk = q.renk or sk.col
		local mul, o = q.mul, q.o or {}
		q.vur = function(e, y)
			local z = table.clone(o)
			z.p = y
			x.vur(e, mul, z)
			if q.can then
				S.iyilestir(oy, oy.d.hp * q.can)
			end
		end
		S.mermi(q)
	end
	function x.dost(c: Vector3, r: number): { any }
		return S.hedefler(c, r * M)
	end
	S.fx(ayak, "yetenek", sk.key, oy.p.UserId, x.yaw, T, sk.col)
	Y[sk.key](x)
	if sk.key ~= "duman" then
		oy.bf.hide = nil
	end
end

local sonra = S.sonra
function Y.kor(x)
	sonra(0.22, function()
		local p = x.simdi()
		for _, e in S.icinde(p, 6.4 * M) do
			local d = V(e.p.X - p.X, 0, e.p.Z - p.Z)
			if d.Magnitude < e.r + 4 or d.Unit:Dot(x.yn) > 0.3 then
				x.vur(e, 2.1, { burn = x.yak(), kb = 8 })
			end
		end
	end)
end
function Y.hucum(x)
	local oy = x.oy
	oy.iT = os.clock() + 0.5
	S.yolla(oy, "atil", x.yn * 74 + V(0, 8, 0), 0.42)
	local gor = {}
	for i = 1, 9 do
		sonra(i * 0.05, function()
			for _, e in S.icinde(x.simdi(), 2.6 * M) do
				if not gor[e] then
					gor[e] = true
					x.vur(e, 1.5, { stun = 1.8, kb = 12, up = 4, yon = x.yn })
				end
			end
		end)
	end
end
function Y.duvar(x)
	for _, q in x.dost(x.p, 9) do
		S.etki(q, "wall", 7, 1, "Ejder Duvarı", "#4db4ff", "shield_sky")
	end
end
function Y.meteor(x)
	local oy = x.oy
	oy.iT = os.clock() + 1.3
	local d = x.T - x.ayak
	S.yolla(oy, "atil", V(d.X / 0.85, 66, d.Z / 0.85), 0.8)
	S.fx(x.T, "tele", 6.5 * M, 0.85, "#ff9a3c")
	sonra(0.85, function()
		local p = x.simdi()
		p = V(p.X, Arazi.zemin(p.X, p.Y, p.Z), p.Z)
		S.yolla(oy, "atil", V(0, -90, 0), 0.15)
		S.fx(p, "patlama", 6.5 * M, "#ff5a2a")
		x.daire(p, 6.8, 4.6, { kb = 14, up = 9, burn = 30 + oy.c.lv * 3, stun = 1.2 })
	end)
end
function Y.adim(x)
	local oy, e = x.oy, x.t
	oy.iT = os.clock() + 0.4
	if e and (e.p - x.p).Magnitude < 52 then
		local yn = O.yon(e.yaw)
		local q = e.p - yn * (e.r + 3.4)
		q = V(q.X, Arazi.zemin(q.X, e.p.Y + 5, q.Z) + 3, q.Z)
		oy.kar:PivotTo(CFrame.lookAt(q, V(e.p.X, q.Y, e.p.Z)))
		S.yolla(oy, "bak", e.p)
		x.vur(e, 2.3 * 1.75, { crit = true, kb = 3, stun = 0.5 })
		S.fx(q, "golge")
	else
		local q = x.p
		for i = 1, 8 do
			local n = x.p + x.yn * i * M
			local y = Arazi.zemin(n.X, q.Y + 4, n.Z)
			if y > q.Y + 5 then
				break
			end
			q = V(n.X, y + 3, n.Z)
		end
		oy.kar:PivotTo(C(q, q + x.yn))
		S.fx(q, "golge")
	end
end
function Y.yelpaze(x)
	sonra(0.12, function()
		local p = x.simdi() + V(0, 0.6, 0)
		local dy = math.clamp((x.T.Y + 3 - p.Y) / 40, -0.4, 0.5)
		for i = 0, 6 do
			local a = x.yaw + (i - 3) * 0.16
			x.mermi({ tip = "knife", p = p, v = (O.yon(a) + V(0, dy, 0)) * 92, r = 1.8, omur = 0.8, mul = 1.05, olcek = 1.3 })
		end
	end)
end
function Y.duman(x)
	S.etki(x.oy, "hide", 5, 1, "Görünmez", "#8f86b8", "p_might")
	for _, e in S.canlilar do
		if e.hedef == x.oy and not e.boss then
			e.hedef = nil
		end
	end
end
function Y.binpence(x)
	x.oy.iT = os.clock() + 2.1
	for i = 0, 13 do
		sonra(0.12 + i * 0.135, function()
			x.daire(x.simdi(), 5.2, 0.72, { kb = 0.6, sessiz = i % 3 > 0 })
		end)
	end
end
function Y.delici(x)
	local p = x.p + V(0, 1, 0)
	local d = (x.T + V(0, if x.t then x.t.h * 0.5 else 3, 0) - p).Unit
	x.mermi({ tip = "arrow", p = p, v = d * 200, r = 2.6, omur = 0.9, del = 14, olcek = 2.6, mul = 2.7, o = { kb = 6 } })
end
function Y.sicra(x)
	x.oy.iT = os.clock() + 0.5
	S.yolla(x.oy, "atil", x.yn * -48 + V(0, 34, 0), 0.3)
	sonra(0.16, function()
		for i = -1, 1 do
			x.mermi({ tip = "arrow", p = x.simdi(), v = O.yon(x.yaw + i * 0.2) * 116 + V(0, -6, 0), r = 2, omur = 1, olcek = 1.7, mul = 1.1, o = { slow = 3 } })
		end
	end)
end
function Y.yagmur(x)
	for i = 0, 7 do
		sonra(0.45 + i * 0.48, function()
			x.daire(x.T, 6.2, 0.62, { kb = 0.5, slow = 1, sessiz = i % 2 > 0 })
		end)
	end
end
function Y.yildirim(x)
	sonra(0.24, function()
		local e = x.t
		local c = if e and not e.oldu then e.p + V(0, e.h * 0.6, 0) else x.T + V(0, 3, 0)
		S.fx(c, "simsek", nil, "#ffe14d")
		S.fx(c, "patlama", 5 * M, "#ffe14d")
		x.daire(c, 5, 3.4, { kb = 9, up = 6, stun = 1 })
		local kul = {}
		if e then
			kul[e] = true
		end
		for _ = 1, 6 do
			local b, bd = nil, 13 * M
			for _, q in S.canlilar do
				if not q.oldu and not kul[q] and (q.p - c).Magnitude < bd then
					b, bd = q, (q.p - c).Magnitude
				end
			end
			if not b then
				break
			end
			kul[b] = true
			local n = b.p + V(0, b.h * 0.6, 0)
			S.fx(c, "simsek", n, "#ffe14d")
			x.vur(b, 1.8, { stun = 0.8 })
			c = n
		end
	end)
end
function Y.yildiz(x)
	for i = 0, 2 do
		sonra(0.18 + i * 0.11, function()
			local p = x.simdi() + V(0, 3, 0)
			local d = CFrame.Angles(0, (i - 1) * 0.35, 0):VectorToWorldSpace((x.T + V(0, 3, 0) - p).Unit)
			x.mermi({ tip = "star", p = p, v = (d + V(0, 0.15, 0)) * 78, r = 2.2, omur = 1.9, olcek = 1.5, mul = 1.05, ev = if x.t then x.t.id else nil, don = 7 })
		end)
	end
end
function Y.ayaz(x)
	sonra(0.38, function()
		x.daire(x.simdi(), 8.4, 1.5, { slow = 4, stun = 1.3, kb = 3 })
	end)
end
function Y.sifa(x)
	for i = 0, 5 do
		sonra(i + 0.25, function()
			for _, q in x.dost(x.p, 6.3) do
				S.iyilestir(q, q.d.hp * 0.075 + 5)
			end
		end)
	end
end
function Y.cokus(x)
	for i = 0, 8 do
		local a, q = i * 2.4, if i > 0 then (2 + math.sqrt(i) * 1.7) * M else 0
		local n = x.T + V(math.cos(a) * q, 0, math.sin(a) * q)
		sonra(0.3 + i * 0.19, function()
			local c = V(n.X, Arazi.zemin(n.X, x.T.Y + 16, n.Z), n.Z)
			S.fx(c, "meteor", 3.4 * M, 0.75, "#ff8a4a")
			sonra(0.75, function()
				S.fx(c, "patlama", 3.6 * M, "#ff8a4a")
				x.daire(c, 3.7, 1.5, { kb = 5, up = 5, burn = 14 + x.oy.c.lv })
			end)
		end)
	end
end
function Y.ruhmizrak(x)
	sonra(0.24, function()
		local p = x.simdi() + V(0, 1, 0)
		x.mermi({ tip = "spirit", p = p, v = (x.T + V(0, if x.t then x.t.h * 0.5 else 3, 0) - p).Unit * 124, r = 2.6, omur = 1.4, olcek = 1.7, del = 2, mul = 2.4, can = 0.06, o = { kb = 7 } })
	end)
end
function Y.kapan(x)
	sonra(0.32, function()
		x.daire(x.T, 5.8, 1, { stun = 2.8, slow = 5 })
		for i = 1, 3 do
			sonra(i * 0.8, function()
				x.daire(x.T, 5.8, 0.35, { sessiz = true })
			end)
		end
	end)
end
function Y.nefes(x)
	for _, q in x.dost(x.p, 11) do
		S.iyilestir(q, q.d.hp * 0.35)
		q.bf.zehir, q.bf.yan, q.bf.yavas = nil, nil, nil
	end
end
function Y.ata(x)
	for i = 0, 17 do
		sonra(i * 0.1, function()
			local p = x.p + x.yn * (i * 2.6 - 10) * M * 0.9
			x.daire(V(p.X, Arazi.zemin(p.X, x.p.Y + 14, p.Z), p.Z), 4.4, 0.85, { kb = 6, up = 4, sessiz = i % 3 > 0 })
		end)
	end
end
function Y.sarsinti(x)
	sonra(0.38, function()
		local p = x.simdi() - V(0, 2.9, 0)
		S.fx(p, "sarsinti", 6 * M, "#ffb52e")
		x.daire(p, 6.3, 1.8, { up = 9, kb = 5, stun = 0.9 })
	end)
end
function Y.taret(x)
	local q = x.p + x.yn * 7
	q = V(q.X, Arazi.zemin(q.X, x.p.Y + 6, q.Z), q.Z)
	S.fx(q, "taret", 14)
	for i = 0, 26 do
		sonra(0.6 + i * 0.5, function()
			local b, bd = nil, 66
			for _, e in S.canlilar do
				if not e.oldu and (e.p - q).Magnitude < bd and not (e.d and e.d.ai == "passive") then
					b, bd = e, (e.p - q).Magnitude
				end
			end
			if b then
				local p = q + V(0, 5, 0)
				x.mermi({ tip = "orb", p = p, v = (b.p + V(0, b.h * 0.5, 0) - p).Unit * 120, r = 1.4, omur = 1, mul = 0.62, renk = "#5fe0ff", ev = b.id, don = 9 })
			end
		end)
	end
end
function Y.zirh(x)
	S.etki(x.oy, "armor", 8, 1, "Kızgın Zırh", "#ff6a36", "chest4")
end
function Y.dagkiran(x)
	S.yolla(x.oy, "atil", V(0, 52, 0), 0.2)
	sonra(0.72, function()
		local p = x.simdi()
		local o = V(p.X, Arazi.zemin(p.X, p.Y, p.Z), p.Z)
		S.fx(o, "sarsinti", 5 * M, "#ff9a3d")
		x.daire(o, 5, 1.6, { up = 9, kb = 7, stun = 1 })
		for i = 1, 11 do
			sonra(i * 0.065, function()
				local c = o + x.yn * i * 2.2 * M
				c = V(c.X, Arazi.zemin(c.X, o.Y + 10, c.Z), c.Z)
				S.fx(c, "yarik", 3 * M, "#ff7a1c")
				x.daire(c, 3, 1.5, { up = 8, kb = 6, stun = 0.6 })
			end)
		end
	end)
end
F.Y = Y
return F
