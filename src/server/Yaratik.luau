--!strict
-- Yaratıklar: doğma, yapay zekâ, vuruş, ganimet; köy savunması ve mağara bekçileri
local RS = game:GetService("ReplicatedStorage")
local Ortak = RS:WaitForChild("Ortak")
local Canavarlar = require(Ortak:WaitForChild("Veri"):WaitForChild("Canavarlar") :: ModuleScript) :: any
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local D, O, H, Arazi = S.D, S.O, S.H, S.Arazi
local V, C = Vector3.new, CFrame.new
local Y = {}
S.Yaratik = Y
local KOK = workspace:WaitForChild("Canlilar")
local rnd: Random = S.rnd
local canliNo = 0
type E = any

--- ortak canlı kaydı (yaratık ve dev)
function Y.canli(ad: string, tur: string, p: Vector3, r: number, h: number, can: number, lv: number): E
	canliNo += 1
	local b = Instance.new("Part")
	b.Name = tur
	b.Anchored = true
	b.CanCollide, b.CanTouch, b.CanQuery = false, false, false
	b.Transparency = 1
	b.Size = V(math.min(r * 2, 60), math.min(h, 90), math.min(r * 2, 60))
	b.CFrame = C(p + V(0, h / 2, 0))
	b:SetAttribute("Id", canliNo)
	b:SetAttribute("Tur", tur)
	b:SetAttribute("Ad", ad)
	b:SetAttribute("Sv", lv)
	b:SetAttribute("Can", can)
	b:SetAttribute("CanMax", can)
	b:SetAttribute("Boy", h)
	local e = { id = canliNo, tur = tur, ad = ad, p = p, yaw = rnd:NextNumber(0, 6.28), v = Vector3.zero, r = r, h = h, hp = can, max = can, lv = lv, part = b, katki = {}, cd = 0, dogT = os.clock() }
	S.canlilar[canliNo] = e
	return e
end
function Y.eylem(e: E, k: string, sure: number, ...: any)
	e.part:SetAttribute("Eylem", string.format("%s|%.3f|%.2f", k, workspace:GetServerTimeNow(), sure) .. (if select("#", ...) > 0 then "|" .. table.concat({ ... }, "|") else ""))
end
function Y.sil(e: E)
	S.canlilar[e.id] = nil
	e.part:Destroy()
end

local TEMEL: { [number]: number } = { [0] = 1, 3, 4, 8, 6, 7, 10, 9, 10, 13, 12, 5 }
function Y.seviye(p: Vector3): number
	local b = D.iklim(p.X, p.Z)
	local l = TEMEL[b]
	if b == 0 then
		l += math.floor(math.sqrt(p.X * p.X + p.Z * p.Z) / 260)
	end
	local yer = D.yukseklik(p.X, p.Z)
	if p.Y < yer - 16 then
		l += math.clamp(math.floor((yer - p.Y) / 24), 1, 4)
	end
	return l
end

function Y.dogur(tur: string, p: Vector3, lv: number?, ek: any?): E
	local d = Canavarlar[tur]
	local l = math.clamp(lv or Y.seviye(p), 1, 34)
	local can = math.floor(d.hp * (1 + 0.17 * (l - 1)))
	local e = Y.canli(d.name, tur, p, d.r * 3, d.h * 3, can, l)
	e.d = d
	e.dmg = d.dmg * (1 + 0.085 * (l - 1))
	e.xp = d.xp * (1 + 0.13 * (l - 1))
	e.ev = p
	e.olum = Y.olum
	e.uc = d.ai == "ghost"
	for k, v in ek or {} do
		e[k] = v
	end
	if e.akin then
		e.part:SetAttribute("Akin", true)
	end
	e.part.Parent = KOK
	return e
end

function Y.olum(e: E, _: any)
	Y.eylem(e, "ol", 1.2)
	S.fx(e.p + V(0, e.h / 2, 0), "canoldu", e.tur, e.d.col)
	local l = {}
	for q, dm in e.katki do
		if S.oyuncular[q.p] and dm > 0 and S.canli(q) and (q.hrp.Position - e.p).Magnitude < 260 then
			table.insert(l, q)
		end
	end
	for _, q in l do
		S.xp(q, e.xp * (if #l > 1 then 0.75 else 1))
		q.c.kills[e.tur] = (q.c.kills[e.tur] or 0) + 1
		S.gorevIlerlet(q, "kill", e.tur, 1)
		if e.d.coin > 0 then
			local n = math.max(1, math.floor(e.d.coin * (1 + 0.1 * (e.lv - 1)) * rnd:NextNumber(0.7, 1.4) + 0.5))
			q.c.coin += n
			S.yolla(q, "aldi", "coin", n)
			q.kirli = true
		end
	end
	S.ganimet(e.p + V(0, 1, 0), e.d.drops, l)
	if e.bitti then
		e.bitti(e, l)
	end
	S.sonra(1.3, function()
		Y.sil(e)
	end)
end

-- ── hareket ──
local function yuru(e: E, dx: number, dz: number, hiz: number, dt: number): boolean
	if e.uc then
		local n = e.p + V(dx, 0, dz) * hiz * dt
		local y = Arazi.zemin(n.X, e.p.Y + 6, n.Z) + 3 + math.sin(os.clock() * 1.7 + e.id) * 1.2
		e.p = V(n.X, e.p.Y + math.clamp(y - e.p.Y, -14 * dt, 14 * dt), n.Z)
		return true
	end
	for _, a in { 0, 0.8, -0.8, 1.5, -1.5 } do
		local c, s = math.cos(a), math.sin(a)
		local x, z = dx * c - dz * s, dx * s + dz * c
		local n = e.p + V(x, 0, z) * hiz * dt
		local o = e.p + V(x, 0, z) * (hiz * dt + e.r)
		local yo = Arazi.zemin(o.X, e.p.Y, o.Z)
		if yo - e.p.Y < 4.4 and yo > -3 then
			local y = Arazi.zemin(n.X, e.p.Y, n.Z)
			if y - e.p.Y < 4.6 then
				e.p = V(n.X, e.p.Y, n.Z)
				e.yer = y
				return true
			end
		end
	end
	return false
end
local function don(e: E, hedef: number, dt: number, hiz: number)
	e.yaw += math.clamp(O.acifark(hedef, e.yaw), -hiz * dt, hiz * dt)
end

local function isir(e: E, oy: any, carp: number, o: any?)
	local q = o or {}
	q.src = e
	q.kb = q.kb or 3
	local etk = ({ agci = "poison", kumagci = "poison", buzagci = "slow", ayazcuruk = "slow", ifrit = "burn" })[e.tur]
	if etk and rnd:NextNumber() < 0.45 then
		q[etk] = if etk == "poison" then 0.6 else 2
	end
	S.oyVur(oy, e.dmg * carp, q)
end

local function saldir(e: E, oy: any, uz: number)
	local d = e.d
	local g = os.clock()
	if e.cd > g then
		return
	end
	local hiz = 1 + math.min(0.35, e.lv * 0.015)
	e.cd = g + d.cd / hiz
	local ai = d.ai
	if ai == "melee" or ai == "neutral" or ai == "slam" then
		local T = if ai == "slam" then 0.95 else 0.42
		Y.eylem(e, "vur", T + 0.35)
		e.dur = g + T + 0.3
		if ai == "slam" then
			local c = e.p + O.yon(e.yaw) * 5
			S.fx(c, "tele", 9.5, T, "#ff3b30")
			S.sonra(T, function()
				if not e.oldu then
					S.fx(c, "sarsinti", 9.5, "#c8a878")
					S.daire(c, 9.5, e.dmg, { src = e, kb = 11, up = 7 })
				end
			end)
		else
			S.sonra(T, function()
				if not e.oldu and S.canli(oy) and (oy.hrp.Position - e.p).Magnitude < d.rng * 3 + e.r + 2.6 and not (e.sersem and e.sersem > os.clock()) then
					isir(e, oy, 1)
				end
			end)
		end
	elseif ai == "leap" then
		Y.eylem(e, "zipla", 0.8)
		local h = oy.hrp.Position
		local yn = V(h.X - e.p.X, 0, h.Z - e.p.Z)
		e.dur = g + 0.25
		S.sonra(0.25, function()
			if e.oldu then
				return
			end
			e.v = (if yn.Magnitude > 0.5 then yn.Unit else V(0, 0, 0)) * math.min(52, uz * 2.4) + V(0, 30, 0)
			S.sonra(0.4, function()
				if not e.oldu and S.canli(oy) and (oy.hrp.Position - e.p).Magnitude < 8.5 then
					isir(e, oy, 1)
				end
			end)
		end)
	elseif ai == "bomb" then
		Y.eylem(e, "fitil", 1.15)
		e.dur = g + 2
		S.fx(e.p, "tele", 13, 1.15, "#ff7a1c")
		S.fxh(e.p, "ses", "hiss", 1, 1)
		S.sonra(1.15, function()
			if not e.oldu then
				S.fx(e.p + V(0, 2, 0), "patlama", 13, "#ff7a1c")
				S.daire(e.p, 13, e.dmg, { src = e, kb = 12, up = 8, burn = 1.5 })
				S.canliVur(e, e.hp + 1, { sessiz = true })
			end
		end)
	else -- ranged, ghost, caster
		Y.eylem(e, "at", 0.95)
		e.dur = g + 0.7
		S.sonra(0.45, function()
			if e.oldu or not S.canli(oy) then
				return
			end
			local tip, hz, renk = "arrow", 96, nil
			if ai == "ghost" then
				tip, hz, renk = "orb", 46, "#6affd8"
			elseif ai == "caster" then
				tip, hz, renk = "ates", 58, "#ff8a2a"
			end
			local p = e.p + V(0, e.h * 0.7, 0) + O.yon(e.yaw) * (e.r + 1)
			local h = oy.hrp.Position
			local t = (h - p).Magnitude / hz
			local yn = h + oy.hrp.AssemblyLinearVelocity * V(1, 0, 1) * t * 0.55 - p
			S.mermi({
				tip = tip, e = e, p = p, v = yn.Unit * hz + V(0, if tip == "arrow" then t * 14 else 0, 0), g = if tip == "arrow" then 28 else 0, r = 0.9, omur = 2.6, renk = renk, ev = if ai == "ghost" then oy else nil, don = 1.5,
				vur = function(q)
					isir(e, q, 1, if ai == "caster" then { burn = 2 } elseif ai == "ghost" then { slow = 1.5 } else { kb = 2 })
				end,
			})
		end)
	end
end

function Y.dusun(e: E, dt: number)
	local g = os.clock()
	local d = e.d
	-- süreli yaralar
	for _, k in { "yan", "zehir" } do
		local y = e[k]
		if y then
			if y.t < g then
				e[k] = nil
			elseif (y.s or 0) < g then
				y.s = g + 0.5
				S.canliVur(e, y.d, { oy = y.oy, sessiz = true, renk = if k == "yan" then "#ff9a4a" else "#a8ff4a" })
				if e.oldu then
					return
				end
			end
		end
	end
	-- savrulma ve düşme
	if e.v.Magnitude > 1 or (not e.uc and e.yer and e.p.Y > e.yer + 0.3) then
		local n = e.p + e.v * dt
		local y = Arazi.zemin(n.X, e.p.Y, n.Z)
		if y - e.p.Y > 5 then
			n = V(e.p.X, n.Y, e.p.Z)
			y = Arazi.zemin(n.X, e.p.Y, n.Z)
			e.v = V(0, e.v.Y, 0)
		end
		e.yer = y
		local ny = math.max(n.Y, y)
		e.v = V(e.v.X * (1 - 4 * dt), if ny <= y + 0.05 then math.max(0, e.v.Y - 90 * dt) else e.v.Y - 90 * dt, e.v.Z * (1 - 4 * dt))
		if ny <= y + 0.05 and e.v.Y < 1 then
			e.v = V(e.v.X, 0, e.v.Z)
		end
		e.p = V(n.X, ny, n.Z)
	elseif not e.uc then
		local y = e.yer or Arazi.zemin(e.p.X, e.p.Y, e.p.Z)
		e.yer = y
		e.p = V(e.p.X, e.p.Y + math.clamp(y - e.p.Y, -40 * dt, 30 * dt), e.p.Z)
	end
	if (e.sersem or 0) > g or (e.dur or 0) > g then
		return
	end
	local hiz = d.spd * 3 * (if (e.yavas or 0) > g then 0.45 else 1) * (1 + math.min(0.25, e.lv * 0.01))
	-- barışçıl
	if d.ai == "passive" or (d.ai == "neutral" and not e.vurT) then
		local kac = e.vurT and g - e.vurT < 6
		if kac and e.hedef and S.canli(e.hedef) then
			local yn = e.p - e.hedef.hrp.Position
			local u = V(yn.X, 0, yn.Z).Unit
			don(e, O.yaw(u.X, u.Z), dt, 7)
			yuru(e, u.X, u.Z, hiz * 3.4, dt)
			return
		end
		if (e.gezT or 0) < g then
			e.gezT = g + rnd:NextNumber(2.5, 7)
			e.gez = rnd:NextNumber() < 0.55 and rnd:NextNumber(0, 6.28) or nil
			if O.duzUzak(e.p, e.ev) > 46 then
				e.gez = O.yaw(e.ev.X - e.p.X, e.ev.Z - e.p.Z)
			end
		end
		if e.gez then
			don(e, e.gez, dt, 2.4)
			local u = O.yon(e.yaw)
			if not yuru(e, u.X, u.Z, hiz, dt) then
				e.gezT = 0
			end
		end
		return
	end
	-- düşman
	local gor = if e.akin then 400 else 62 + e.lv
	if (e.araT or 0) < g then
		e.araT = g + 0.5
		local h, u = S.enYakin(e.p, gor)
		if h and not e.akin and D.koyde(h.hrp.Position.X, h.hrp.Position.Z, -4) and not D.koyde(e.ev.X, e.ev.Z) then
			h = nil
		end
		if e.hedef and S.canli(e.hedef) and not S.etkin(e.hedef, "hide") and (e.hedef.hrp.Position - e.p).Magnitude < gor * 1.7 and h and u > (e.hedef.hrp.Position - e.p).Magnitude * 0.6 then
			h = e.hedef
		end
		e.hedef = h
	end
	local oy = e.hedef
	if oy and not S.canli(oy) then
		e.hedef = nil
		oy = nil
	end
	if not oy then
		local bx, bz = e.ev.X - e.p.X, e.ev.Z - e.p.Z
		if e.akin then -- akıncı: köy kapısına yürür
			bx, bz = e.akin.x - e.p.X, e.akin.z - e.p.Z
		end
		local u = math.sqrt(bx * bx + bz * bz)
		if u > (if e.akin then e.akin.r else 24) then
			don(e, O.yaw(bx, bz), dt, 4)
			yuru(e, bx / u, bz / u, hiz * (if e.akin then 0.8 else 0.5), dt)
		elseif (e.gezT or 0) < g then
			e.gezT = g + rnd:NextNumber(2, 5)
			e.gez = rnd:NextNumber(0, 6.28)
		elseif e.gez and e.gezT - g < 1.6 then
			don(e, e.gez, dt, 2)
			local q = O.yon(e.yaw)
			yuru(e, q.X, q.Z, hiz * 0.4, dt)
		end
		return
	end
	local h = oy.hrp.Position
	local dx, dz = h.X - e.p.X, h.Z - e.p.Z
	local u = math.max(0.01, math.sqrt(dx * dx + dz * dz))
	dx, dz = dx / u, dz / u
	don(e, O.yaw(dx, dz), dt, 7)
	local rng = d.rng * 3 + (if d.ai == "melee" or d.ai == "neutral" or d.ai == "slam" then e.r else 0)
	if d.ai == "ranged" or d.ai == "ghost" or d.ai == "caster" then
		if u < rng * 0.45 then
			yuru(e, -dx, -dz, hiz * 0.8, dt)
		elseif u > rng * 0.85 then
			yuru(e, dx, dz, hiz, dt)
		else -- yan yan dolan
			local s = if (e.id + math.floor(g / 3)) % 2 == 0 then 1 else -1
			yuru(e, -dz * s, dx * s, hiz * 0.5, dt)
		end
		if u < rng then
			saldir(e, oy, u)
		end
	elseif d.ai == "leap" then
		if u < 19 and e.cd < g and math.abs(h.Y - e.p.Y) < 12 then
			saldir(e, oy, u)
		elseif u > 5 then
			yuru(e, dx, dz, hiz, dt)
		end
	else
		if u < rng and math.abs(h.Y - e.p.Y) < e.h + 5 then
			saldir(e, oy, u)
		else
			yuru(e, dx, dz, hiz, dt)
		end
	end
end

-- ── doğurma düzeni ──
local HAYVAN: { [number]: { string } } = { [0] = { "yunak", "geyik", "tombul", "domuz", "yunak" }, { "geyik", "domuz", "tombul" }, { "geyik", "tombul", "yunak" }, {}, { "geyik", "yunak" }, { "tombul" }, { "domuz" }, { "domuz", "tombul" }, { "tombul" }, {}, { "yunak", "tombul" }, {} }
local DUSMAN: { [number]: { string } } = {
	[0] = { "curuk", "curuk", "agci", "kemikokcu", "fitil" }, { "curuk", "agci", "agci", "kemikokcu", "fitil" }, { "curuk", "kemikokcu", "agci", "kandil" }, { "ayazcuruk", "ayazcuruk", "buzagci", "bekci" }, { "ayazcuruk", "buzagci", "kemikokcu", "curuk" }, { "kumsarik", "kumagci", "kumsarik" },
	{ "kumsarik", "kumagci", "fitil", "bekci" }, { "agci", "curuk", "fitil", "kandil" }, { "kandil", "agci", "fitil", "kandil" }, { "ifrit", "ifrit", "kemikokcu", "fitil", "bekci" }, { "kandil" }, {},
}
Y.DUSMAN = DUSMAN
local magaraTur = { "curuk", "kemikokcu", "agci", "fitil", "kandil", "bekci" }

local function yakinSay(p: Vector3, r: number): (number, number)
	local a, b = 0, 0
	for _, e in S.canlilar do
		if not e.boss and not e.oldu and (e.p - p).Magnitude < r then
			if e.d.ai == "passive" then
				a += 1
			else
				b += 1
			end
		end
	end
	return a, b
end
local dogT = 0
function Y.dogurDuzeni(dt: number)
	dogT += dt
	if dogT < 1.1 then
		return
	end
	dogT = 0
	local _, f = H.gun(S.zaman())
	local gece = H.geceMi(f)
	local top = 0
	for _ in S.canlilar do
		top += 1
	end
	for _, oy in S.oyuncular do
		if S.canli(oy) and top < 190 and not oy.ucus then
			local p = oy.hrp.Position
			local hay, dus = yakinSay(p, 230)
			local yer = D.yukseklik(p.X, p.Z)
			if p.Y < yer - 16 then -- mağara
				if dus < 9 then
					local b, bd = nil, 1e9
					for _, m in D.magaralar do
						if p.X > m.x0 - 40 and p.X < m.x1 + 40 and p.Z > m.z0 - 40 and p.Z < m.z1 + 40 then
							for i = 3, #m.d do
								local n = m.d[i]
								local u = (V(n.x, n.y, n.z) - p).Magnitude
								if u > 44 and u < 130 and rnd:NextNumber() < 0.4 and u < bd then
									b, bd = n, u
								end
							end
						end
					end
					if b then
						local q = V(b.x, b.y, b.z)
						Y.dogur(magaraTur[rnd:NextInteger(1, #magaraTur)], V(q.X, Arazi.zemin(q.X, q.Y, q.Z), q.Z))
						top += 1
					end
				end
			else
				local a, u = rnd:NextNumber(0, 6.28), rnd:NextNumber(90, 185)
				local x, z = p.X + math.cos(a) * u, p.Z + math.sin(a) * u
				if Arazi.hazirMi(x, z) then
					local h, b, _, ky = D.kolon(x, z)
					local ada = p.Y > 190 and b == 10
					if h > 1 and h < 230 and ky < 0.5 and not D.koyde(x, z, 26) and not ada then
						local y = Arazi.zemin(x, h + 14, z)
						if gece then
							if dus < 13 then
								local l = DUSMAN[b]
								if #l > 0 then
									Y.dogur(l[rnd:NextInteger(1, #l)], V(x, y, z))
								end
							end
						elseif hay < 6 and rnd:NextNumber() < 0.6 and #HAYVAN[b] > 0 then
							local l = HAYVAN[b]
							local tur = l[rnd:NextInteger(1, #l)]
							for i = 1, rnd:NextInteger(1, 3) do
								local xx, zz = x + i * 5, z + (i % 2) * 6
								Y.dogur(tur, V(xx, Arazi.zemin(xx, y + 8, zz), zz))
							end
						elseif dus < (if b == 0 then 2 else 5) and #DUSMAN[b] > 0 then
							local l = DUSMAN[b]
							Y.dogur(l[rnd:NextInteger(1, #l)], V(x, y, z))
						end
					end
				end
			end
		end
	end
	-- uzak kalanları sil, gündüz ovada çürükler yanar
	for _, e in S.canlilar do
		if not e.boss and not e.oldu and not e.akin then
			local _, u = S.enYakin(e.p, 330, true)
			if u >= 330 then
				Y.sil(e)
			elseif not gece and e.tur == "curuk" and e.p.Y > D.yukseklik(e.p.X, e.p.Z) - 8 and not e.bekci then
				S.canliVur(e, e.max * 0.08, { sessiz = true, renk = "#ff9a4a" })
				S.fxh(e.p + V(0, 3, 0), "tutus")
			end
		end
	end
end

--- kule ve kamp bekçileri
local bekci: { [string]: { l: { any }, t: number } } = {}
function Y.bekciler()
	for _, s in D.yerler do
		if s.tip == "kule" or s.tip == "kemik" then
			local oy = S.enYakin(V(s.x, s.y, s.z), 170, true)
			local q = bekci[s.key]
			if oy and (not q or q.t < os.clock()) and Arazi.hazirMi(s.x, s.z) then
				bekci[s.key] = { l = {}, t = os.clock() + 420 }
				local tl = if s.tip == "kule" then { "kemikokcu", "kemikokcu", "curuk", "bekci" } else { "kandil", "kandil", "kemikokcu", "kemikokcu", "bekci" }
				for i, t in tl do
					local a = i / #tl * 6.28
					local x, z = s.x + math.cos(a) * 17, s.z + math.sin(a) * 17
					local e = Y.dogur(t, V(x, Arazi.zemin(x, s.y + 8, z), z), Y.seviye(V(s.x, s.y, s.z)) + 1)
					e.bekci = true
				end
			end
		end
	end
end

local pl, cl = {}, {}
local gonder = 0
function Y.adim(dt: number)
	gonder += dt
	local g = os.clock()
	for _, e in S.canlilar do
		if e.oldu then
			continue
		end
		if e.boss then
			S.Dev.dusun(e, dt)
		else
			local ok, h = pcall(Y.dusun, e, dt)
			if not ok then
				warn("[yaratık] " .. e.tur .. ": " .. tostring(h))
			end
			if e.p.Y < -60 and not e.oldu and e.p.Y < D.yukseklik(e.p.X, e.p.Z) - 160 then
				Y.sil(e)
			end
		end
	end
	if gonder >= 0.065 then
		gonder = 0
		table.clear(pl)
		table.clear(cl)
		for _, e in S.canlilar do
			local cf = C(e.p + V(0, e.part.Size.Y / 2, 0)) * CFrame.Angles(0, e.yaw, 0)
			if e.sonCf ~= cf then
				e.sonCf = cf
				table.insert(pl, e.part)
				table.insert(cl, cf)
			end
			local ss = (e.sersem or 0) > g
			if ss ~= (e.ssY or false) then
				e.ssY = ss
				e.part:SetAttribute("Sersem", ss)
			end
		end
		if #pl > 0 then
			workspace:BulkMoveTo(pl, cl, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	Y.dogurDuzeni(dt)
end
return Y
