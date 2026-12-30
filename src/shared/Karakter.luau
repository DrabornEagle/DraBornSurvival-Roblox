--!strict
-- Karakter durumu: envanter, seviye, türetilmiş değerler, üretim ve görev mantığı (saf mantık, test edilir)
local Veri = script.Parent:FindFirstChild("Veri") :: Folder
local Esyalar = require(Veri:FindFirstChild("Esyalar") :: ModuleScript) :: { [string]: any }
local Tarifler = require(Veri:FindFirstChild("Tarifler") :: ModuleScript) :: any
local Siniflar = require(Veri:FindFirstChild("Siniflar") :: ModuleScript) :: any
local Gorevler = require(Veri:FindFirstChild("Gorevler") :: ModuleScript) :: { any }
local Koyluler = require(Veri:FindFirstChild("Koyluler") :: ModuleScript) :: { any }

local K = {}
K.MAXSV = 30
K.CANTA = 40
K.KISAYOL = 8
K.GIYIM = { "helm", "chest", "legs", "boots", "off" }

export type Yuva = { k: string, n: number, u: number? }
export type Kar = { [string]: any }

local gorevHarita: { [string]: any } = {}
for _, g in Gorevler do
	gorevHarita[g.id] = g
end
local koyu: { [string]: string } = {}
for _, n in Koyluler do
	if n.koy then
		koyu[n.key] = n.koy
	end
end
K.gorevHarita = gorevHarita
K.koyu = koyu

function K.xpGerek(l: number): number
	return math.floor(60 * l ^ 1.55 + 40 + 0.5)
end

function K.eslesir(anahtar: string, k: string): boolean
	if anahtar == k then
		return true
	end
	if k == "#log" then
		return anahtar:sub(1, 3) == "log"
	end
	if k:sub(1, 1) == "~" then
		return anahtar:sub(-(#k - 1)) == k:sub(2)
	end
	return false
end

--- ekler; sığmayan miktarı döndürür
function K.ver(c: Kar, k: string, n: number?, u: number?): number
	local kal, art = n or 1, u or 0
	if k == "coin" then
		c.coin += kal
		return 0
	end
	local e = Esyalar[k]
	if not e then
		return kal
	end
	if e.stack > 1 then
		for i = 1, K.CANTA do
			local s = c.inv[i]
			if s and s.k == k and (s.u or 0) == art and s.n < e.stack then
				local q = math.min(kal, e.stack - s.n)
				s.n += q
				kal -= q
				if kal <= 0 then
					return 0
				end
			end
		end
	end
	for i = 1, K.CANTA do
		if kal <= 0 then
			break
		end
		if not c.inv[i] then
			local q = math.min(kal, e.stack)
			c.inv[i] = { k = k, n = q, u = if art > 0 then art else nil }
			kal -= q
		end
	end
	return kal
end

function K.say(c: Kar, k: string): number
	if k == "coin" then
		return c.coin
	end
	local t = 0
	for i = 1, K.CANTA do
		local s = c.inv[i]
		if s and K.eslesir(s.k, k) then
			t += s.n
		end
	end
	return t
end

function K.al(c: Kar, k: string, n: number?): boolean
	local kal = n or 1
	if k == "coin" then
		if c.coin < kal then
			return false
		end
		c.coin -= kal
		return true
	end
	if K.say(c, k) < kal then
		return false
	end
	for i = K.CANTA, 1, -1 do
		local s = c.inv[i]
		if s and K.eslesir(s.k, k) then
			local q = math.min(kal, s.n)
			s.n -= q
			kal -= q
			if s.n <= 0 then
				c.inv[i] = false
			end
			if kal <= 0 then
				break
			end
		end
	end
	return true
end

function K.yeni(sinif: string, eglence: boolean?): Kar
	local s = Siniflar.Harita[sinif] or Siniflar.Liste[1]
	local c: Kar = {
		v = 1, cls = s.key, lv = if eglence then 20 else 1, xp = 0, sp = if eglence then 40 else 0,
		stats = { guc = 0, can = 0, cev = 0, bil = 0 },
		hp = 1, mp = 1, st = 100, food = 100, warm = 60, coin = if eglence then 9999 else 20,
		inv = {}, eq = { helm = false, chest = false, legs = false, boots = false, off = false },
		hot = 1, quests = {}, seen = { home = true }, kills = {}, bosses = {}, moons = {}, drake = 0, nights = 0, time = 0,
		track = "m1", done = 0, spawn = false, builds = "", chests = {}, ayar = {},
	}
	for i = 1, K.CANTA do
		c.inv[i] = false
	end
	for _, q in s.kit do
		if q[1]:sub(1, 6) == "shield" then
			c.eq.off = { k = q[1], n = 1 }
		else
			K.ver(c, q[1], q[2])
		end
	end
	K.ver(c, "axe_wood", 1)
	K.ver(c, "pickaxe_wood", 1)
	K.ver(c, "bread", 5)
	K.ver(c, "torch", 6)
	if eglence then
		local ef = { sword = "dunyayutan", dagger = "aypence", spear = "akrepkuyruk", hammer = "buzkiran", bow = "bow_dragon", staff = "staff_dragon" }
		c.inv[1] = { k = ef[s.weapon], n = 1, u = 5 }
		if s.weapon == "sword" then
			c.eq.off = { k = "shield_dragon", n = 1 }
		end
		for _, y in { "helm", "chest", "legs", "boots" } do
			c.eq[y] = { k = y .. "4", n = 1 }
		end
		for _, q in { { "arrow", 600 }, { "pickaxe_dragon", 1 }, { "p_heal", 20 }, { "planks", 99 }, { "stonebrick", 99 }, { "glass", 40 }, { "lantern", 20 } } do
			K.ver(c, q[1] :: string, q[2] :: number)
		end
	end
	local d = K.turet(c)
	c.hp, c.mp = d.hp, d.mp
	return c
end

function K.savunma(s: any): number
	if not s then
		return 0
	end
	local e = Esyalar[s.k]
	return if e and e.def then math.floor(e.def * (1 + 0.1 * (s.u or 0)) + 0.5) else 0
end

function K.hasar(s: any): number
	local e = s and Esyalar[s.k]
	return if e and e.dmg and e.type ~= "throw" then e.dmg * (1 + 0.1 * (s.u or 0)) else 3
end

export type Turev = { hp: number, mp: number, def: number, red: number, atk: number, crit: number, spd: number, sk: number, warm: number }
function K.turet(c: Kar): Turev
	local k, s, L = Siniflar.Harita[c.cls] or Siniflar.Liste[1], c.stats, c.lv - 1
	local def, warm = s.can, 0
	for _, e in K.GIYIM do
		local y = c.eq[e]
		def += K.savunma(y)
		if y then
			warm += Esyalar[y.k].warm or 0
		end
	end
	return {
		hp = math.floor((100 + 12 * L) * k.hp + 10 * s.can + 0.5),
		mp = math.floor((60 + 4 * L) * k.mp + 6 * s.bil + 0.5),
		def = def, red = def / (def + 60),
		atk = k.atk * (1 + 0.025 * s.guc),
		crit = 0.06 + 0.01 * s.cev,
		spd = k.spd * (1 + math.min(0.3, 0.01 * s.cev)),
		sk = (1 + 0.03 * s.bil) * k.atk,
		warm = warm,
	}
end

--- kaç seviye atlandığını döndürür
function K.xpVer(c: Kar, n: number): number
	local up = 0
	if c.lv >= K.MAXSV then
		return 0
	end
	c.xp += n
	while c.lv < K.MAXSV and c.xp >= K.xpGerek(c.lv) do
		c.xp -= K.xpGerek(c.lv)
		c.lv += 1
		c.sp += 2
		up += 1
	end
	return up
end

-- ── üretim ──
function K.uretilir(c: Kar, r: any, ist: { [string]: boolean }, bedava: boolean?): (boolean, string)
	if bedava then
		return true, ""
	end
	if c.lv < r.lv then
		return false, `Seviye {r.lv} gerekli`
	end
	if not ist[r.st] then
		return false, `{Tarifler.Istasyon[r.st]} gerekli`
	end
	for k, n in r["in"] do
		if K.say(c, k) < n then
			return false, "Malzeme eksik"
		end
	end
	return true, ""
end

function K.uret(c: Kar, r: any, ist: { [string]: boolean }, bedava: boolean?): (boolean, string)
	local ok, ne = K.uretilir(c, r, ist, bedava)
	if not ok then
		return false, ne
	end
	if not bedava then
		for k, n in r["in"] do
			K.al(c, k, n)
		end
	end
	local art = K.ver(c, r.out, r.n)
	if art > 0 then
		if r.n > art then
			K.al(c, r.out, r.n - art)
		end
		if not bedava then
			for k, n in r["in"] do
				K.ver(c, k, n)
			end
		end
		return false, "Çantan dolu"
	end
	return true, ""
end

function K.gucBedel(u: number, tier: number): { [string]: number }
	local b: { [string]: number } = { coin = (u + 1) * 20 * (tier + 1) }
	b[if u < 3 then "ironbar" elseif u < 6 then "skybar" else "dragonbar"] = 1 + (u % 3)
	if u >= 5 then
		b.gem = u - 3
	end
	if u >= 8 then
		b.scale = u - 7
	end
	return b
end
K.gucSans = { 1, 1, 0.95, 0.9, 0.8, 0.7, 0.6, 0.5, 0.42, 0.35 }

--- 'ok' | 'olmadi' | 'bedel' | 'son'
function K.guclendir(c: Kar, s: any, r: number, bedava: boolean?): string
	local u, e = s.u or 0, Esyalar[s.k]
	if u >= 10 or not e or not (e.dmg or e.def) or e.type == "throw" then
		return "son"
	end
	if not bedava then
		local b = K.gucBedel(u, e.tier or 0)
		for k, n in b do
			if K.say(c, k) < n then
				return "bedel"
			end
		end
		for k, n in b do
			K.al(c, k, n)
		end
	end
	if bedava or r < K.gucSans[u + 1] then
		s.u = u + 1
		return "ok"
	end
	return "olmadi"
end

-- ── görevler ──
function K.gorevAcik(c: Kar, g: any): boolean
	if c.quests[g.id] or c.lv < (g.lv or 1) then
		return false
	end
	return g.req == "" or (c.quests[g.req] ~= nil and c.quests[g.req].s == 2)
end

function K.gorevListe(c: Kar, npc: string?): { any }
	local o = {}
	for _, g in Gorevler do
		if K.gorevAcik(c, g) then
			if npc then
				if g.npc == npc then
					table.insert(o, g)
				end
			elseif not koyu[g.npc] or c.seen[koyu[g.npc]] then
				table.insert(o, g)
			end
		end
	end
	return o
end

function K.gorevAktif(c: Kar): { any }
	local o = {}
	for _, g in Gorevler do
		local s = c.quests[g.id]
		if s and s.s < 2 then
			table.insert(o, g)
		end
	end
	return o
end

--- 'have' hedeflerini yeniler; yeni biten görevleri döndürür
function K.gorevTazele(c: Kar): { any }
	local o = {}
	for _, g in K.gorevAktif(c) do
		local s, tam = c.quests[g.id], true
		for i, h in g.goal do
			if h.t == "have" then
				s.p[i] = math.min(h.n, K.say(c, h.k))
			end
			if s.p[i] < h.n then
				tam = false
			end
		end
		if tam and s.s == 0 then
			s.s = 1
			table.insert(o, g)
		elseif not tam and s.s == 1 then
			s.s = 0
		end
	end
	return o
end

local function ziyaretSay(c: Kar, k: string): number
	local n = 0
	for q in c.seen do
		if q == k or q:sub(1, #k) == k then
			n += 1
		end
	end
	return n
end

function K.gorevAl(c: Kar, g: any): boolean
	if not K.gorevAcik(c, g) then
		return false
	end
	local p = {}
	for i, h in g.goal do
		p[i] = 0
		if h.t == "visit" then
			p[i] = math.min(h.n, ziyaretSay(c, h.k))
		elseif h.t == "boss" and c.bosses[h.k] then
			p[i] = 1
		elseif h.t == "ay" then
			local n = 0
			for _ in c.moons do
				n += 1
			end
			p[i] = math.min(h.n, n)
		end
	end
	c.quests[g.id] = { p = p, s = 0 }
	c.track = g.id
	K.gorevTazele(c)
	return true
end

function K.gorevIlerlet(c: Kar, t: string, k: string?, n: number?): boolean
	local deg = false
	for _, g in K.gorevAktif(c) do
		local s = c.quests[g.id]
		for i, h in g.goal do
			if h.t == t and s.p[i] < h.n then
				local uy = not h.k or not k or K.eslesir(k, h.k)
				if not uy and h.k and k then
					if t == "visit" then
						uy = k:sub(1, #h.k) == h.k
					elseif t == "kill" then
						uy = (h.k == "curuk" and (k:find("curuk") ~= nil or k == "kumsarik")) or (h.k == "agci" and k:find("agci") ~= nil)
					end
				end
				if uy then
					s.p[i] = math.min(h.n, s.p[i] + (n or 1))
					deg = true
				end
			end
		end
	end
	return deg
end

function K.gorevTeslim(c: Kar, g: any): boolean
	K.gorevTazele(c)
	local s = c.quests[g.id]
	if not s or s.s ~= 1 then
		return false
	end
	for _, h in g.goal do
		if h.t == "have" then
			K.al(c, h.k, h.n)
		end
	end
	s.s = 2
	c.done += 1
	for _, e in g.items do
		K.ver(c, e[1], e[2])
	end
	c.coin += g.coin
	local a = K.gorevAktif(c)[1] or K.gorevListe(c)[1]
	c.track = if a then a.id else ""
	return true
end

--- yüklenen kaydı onarır
function K.onar(o: any): Kar
	local d = K.yeni(if type(o) == "table" and Siniflar.Harita[o.cls] then o.cls else "sovalye")
	if type(o) ~= "table" then
		return d
	end
	for k, v in d do
		if o[k] == nil or type(o[k]) ~= type(v) and k ~= "spawn" then
			o[k] = v
		end
	end
	for k, v in d.stats do
		if type(o.stats[k]) ~= "number" then
			o.stats[k] = v
		end
	end
	local function ok(s: any): any
		return if type(s) == "table" and Esyalar[s.k] and (s.n or 0) > 0 then s else false
	end
	local inv = {}
	for i = 1, K.CANTA do
		inv[i] = ok(o.inv[i] or o.inv[tostring(i)])
	end
	o.inv = inv
	for _, e in K.GIYIM do
		o.eq[e] = ok(o.eq[e])
	end
	for id in o.quests do
		if not gorevHarita[id] then
			o.quests[id] = nil
		end
	end
	o.lv = math.clamp(math.floor(o.lv), 1, K.MAXSV)
	return o
end

return K
