--!strict
-- Sunucunun çekirdeği: oyuncular, canlılar, hasar, mermi, efekt ve haberleşme
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Ortak = RS:WaitForChild("Ortak")
local Ag = RS:WaitForChild("Ag")
local O = require(Ortak:WaitForChild("Ortak") :: ModuleScript) :: any
local K = require(Ortak:WaitForChild("Karakter") :: ModuleScript) :: any
local D = require(Ortak:WaitForChild("Dunya") :: ModuleScript) :: any
local H = require(Ortak:WaitForChild("Hava") :: ModuleScript) :: any
local Arazi = require(script.Parent:WaitForChild("Arazi") :: ModuleScript) :: any
local Esyalar = require(Ortak:WaitForChild("Veri"):WaitForChild("Esyalar") :: ModuleScript) :: { [string]: any }
local Olay, Hizli = Ag:WaitForChild("Olay") :: RemoteEvent, Ag:WaitForChild("Hizli") :: UnreliableRemoteEvent

export type Oy = any
export type Canli = any
local S = {}
S.oyuncular = {} :: { [Player]: Oy }
S.canlilar = {} :: { [number]: Canli }
S.eglence = false
S.mermiler = {} :: { [number]: any }
S.isler = {} :: { { any } } -- { zaman, işlev }
S.kareler = {} :: { (number) -> boolean? } -- her karede çalışan süreli işler
S.dinle = {} :: { [string]: { (...any) -> () } }
S.rnd = Random.new()
local rnd = S.rnd

function S.uzerine(ad: string, f: (...any) -> ())
	local l = S.dinle[ad] or {}
	S.dinle[ad] = l
	table.insert(l, f)
end
function S.oldu(ad: string, ...: any)
	for _, f in S.dinle[ad] or {} do
		task.spawn(f, ...)
	end
end

-- ── haberleşme ──
function S.yolla(oy: Oy, tip: string, ...: any)
	Olay:FireClient(oy.p, tip, ...)
end
--- kaybı önemsiz, sık gönderilen
function S.yollaH(oy: Oy, tip: string, ...: any)
	Hizli:FireClient(oy.p, tip, ...)
end
function S.herkese(tip: string, ...: any)
	Olay:FireAllClients(tip, ...)
end
--- yakındakilere kesin ulaşan görsel
function S.fx(p: Vector3, tip: string, ...: any)
	for _, oy in S.oyuncular do
		if oy.hrp and (oy.hrp.Position - p).Magnitude < 620 then
			Olay:FireClient(oy.p, "fx", tip, p, ...)
		end
	end
end
--- yakındakilere hızlı, kaybı önemsiz görsel
function S.fxh(p: Vector3, tip: string, ...: any)
	for _, oy in S.oyuncular do
		if oy.hrp and (oy.hrp.Position - p).Magnitude < 380 then
			Hizli:FireClient(oy.p, "fx", tip, p, ...)
		end
	end
end
function S.soyle(oy: Oy, yazi: string, renk: string?)
	Olay:FireClient(oy.p, "soyle", yazi, renk)
end
function S.bayrak(oy: Oy?, baslik: string, alt: string?, renk: string?)
	if oy then
		Olay:FireClient(oy.p, "bayrak", baslik, alt, renk)
	else
		Olay:FireAllClients("bayrak", baslik, alt, renk)
	end
end
function S.ses(p: Vector3, ad: string, guc: number?, hiz: number?)
	S.fxh(p, "ses", ad, guc or 1, hiz or 1)
end

-- ── zamanlama ──
function S.sonra(t: number, f: () -> ())
	table.insert(S.isler, { os.clock() + t, f })
end
function S.kare(f: (number) -> boolean?)
	table.insert(S.kareler, f)
end
function S.zaman(): number
	return H.zaman()
end
function S.zamanAyarla(gun: number, f: number)
	workspace:SetAttribute("T0", workspace:GetServerTimeNow() - (gun + f) * H.GUN)
end

-- ── oyuncu yardımcıları ──
function S.canli(oy: Oy): boolean
	return oy.hrp ~= nil and oy.hum ~= nil and oy.hum.Health > 0 and not oy.oldu
end
function S.hedefler(p: Vector3, r: number): { Oy }
	local o = {}
	for _, oy in S.oyuncular do
		if S.canli(oy) and (oy.hrp.Position - p).Magnitude < r then
			table.insert(o, oy)
		end
	end
	return o
end
function S.enYakin(p: Vector3, r: number, gorunmezDahil: boolean?): (Oy?, number)
	local b, bd = nil, r
	for _, oy in S.oyuncular do
		if S.canli(oy) and (gorunmezDahil or not S.etkin(oy, "hide")) then
			local d = (oy.hrp.Position - p).Magnitude
			if d < bd then
				b, bd = oy, d
			end
		end
	end
	return b, bd
end

function S.etkin(oy: Oy, k: string): any
	local b = oy.bf[k]
	return b and b.t > os.clock() and b or nil
end
--- süreli etki (kaynaktaki buff/debuff)
function S.etki(oy: Oy, k: string, sure: number, v: number?, ad: string?, renk: string?, ikon: string?)
	local e = oy.bf[k]
	if e and e.t > os.clock() + sure then
		return
	end
	oy.bf[k] = { t = os.clock() + sure, v = v or 1, ad = ad or k, renk = renk or "#ffffff", ikon = ikon, s = sure }
	oy.etkiDeg = true
end
function S.iyilestir(oy: Oy, n: number)
	if S.canli(oy) and n > 0 then
		oy.hum.Health = math.min(oy.d.hp, oy.hum.Health + n)
		S.fx(oy.hrp.Position, "sayi", "+" .. math.floor(n + 0.5), "#7dff9a")
	end
end
function S.degisti(oy: Oy)
	oy.kirli = true
end
--- eşya ver, sığmazsa yere bırak
function S.ver(oy: Oy, k: string, n: number, u: number?, sessiz: boolean?)
	if n <= 0 then
		return
	end
	local kal = K.ver(oy.c, k, n, u)
	if kal > 0 and oy.hrp then
		S.dusur(oy.hrp.Position + Vector3.new(0, 2, 0), k, kal, u)
		S.soyle(oy, "Çantan dolu!", "#ff9a7a")
	end
	if not sessiz and n > kal then
		S.yolla(oy, "aldi", k, n - kal)
	end
	oy.kirli = true
	S.gorevTazele(oy)
end
S.gorevTazele = function(_: Oy) end
S.gorevIlerlet = function(_: Oy, _: string, _: string?, _: number?) end

function S.xp(oy: Oy, n: number)
	if n <= 0 then
		return
	end
	local up = K.xpVer(oy.c, math.floor(n + 0.5))
	oy.kirli = true
	if up > 0 then
		oy.d = K.turet(oy.c)
		oy.hum.MaxHealth = oy.d.hp
		oy.hum.Health = oy.d.hp
		oy.c.mp = oy.d.mp
		S.fx(oy.hrp.Position, "seviye", oy.c.lv)
		S.bayrak(oy, `Seviye {oy.c.lv}`, `{up * 2} yetenek puanı kazandın`, "#ffe14d")
		S.oldu("seviye", oy)
	end
end

-- ── yerdeki eşyalar ──
local ESYA = workspace:WaitForChild("Esyalar")
S.yerde = {} :: { [number]: any }
local esyaNo = 0
function S.dusur(p: Vector3, k: string, n: number, u: number?, sahip: Oy?)
	esyaNo += 1
	local no = esyaNo
	local b = Instance.new("Part")
	b.Name = "Esya"
	b.Shape = Enum.PartType.Ball
	b.Size = Vector3.new(1.2, 1.2, 1.2)
	b.Transparency = 1
	b.CanCollide, b.CanTouch, b.CanQuery, b.Anchored = false, false, false, true
	local a, r = rnd:NextNumber(0, 6.28), rnd:NextNumber(1.5, 5)
	local x, z = p.X + math.cos(a) * r, p.Z + math.sin(a) * r
	local y = Arazi.zemin(x, p.Y + 2, z)
	b.Position = Vector3.new(x, math.max(y, -1) + 1.4, z)
	b:SetAttribute("K", k)
	b:SetAttribute("N", n)
	b.Parent = ESYA
	S.yerde[no] = { b = b, k = k, n = n, u = u, t = os.clock(), sahip = sahip }
end
function S.ganimet(p: Vector3, liste: { any }, oylar: { Oy })
	for _, oy in oylar do
		for _, l in liste do
			if rnd:NextNumber() < l[2] then
				S.dusur(p, l[1], rnd:NextInteger(l[3], l[4]), nil, oy)
			end
		end
	end
end

-- ── hasar: canlıya ──
function S.canliVur(e: Canli, h: number, o: any)
	if e.oldu or h <= 0 then
		return
	end
	local oy = o.oy
	if e.boss then
		h *= e.al and e.al(e, o) or 1
		if h <= 0 then
			if oy and not o.sessiz then
				S.fxh(o.p or e.p, "sayi", "korunuyor", "#9fb4c8")
			end
			return
		end
	end
	h = math.max(1, math.floor(h * (if e.sersem and e.sersem > os.clock() then 1.15 else 1) + 0.5))
	e.hp -= h
	e.vurT = os.clock()
	e.part:SetAttribute("Can", math.max(0, e.hp))
	if oy then
		e.katki[oy] = (e.katki[oy] or 0) + h
		e.hedef = e.hedef or oy
		if S.etkin(oy, "leech") or o.emme then
			S.iyilestir(oy, h * (o.emme or 0.06))
		end
	end
	local y = o.p or (e.p + Vector3.new(0, e.h * (if e.boss then 0.55 else 0.9), 0))
	S.fxh(y, "vurus", h, o.crit == true, e.id, o.renk)
	if o.burn and o.burn > 0 then
		e.yan = { t = os.clock() + 4, d = o.burn / 8, oy = oy }
	end
	if o.poison then
		e.zehir = { t = os.clock() + 5, d = o.poison / 10, oy = oy }
	end
	local g = os.clock()
	if o.slow then
		e.yavas = math.max(e.yavas or 0, g + o.slow)
	end
	if o.stun and not e.boss then
		e.sersem = math.max(e.sersem or 0, g + o.stun)
	end
	if not e.boss and (o.kb or o.up) and e.d.ai ~= "slam" then
		local yon = o.yon or (if oy and oy.hrp then O.duzUzak(e.p, oy.hrp.Position) > 0.1 and Vector3.new(e.p.X - oy.hrp.Position.X, 0, e.p.Z - oy.hrp.Position.Z).Unit or Vector3.zero else Vector3.zero)
		e.v += yon * (o.kb or 0) * 3 + Vector3.new(0, (o.up or 0) * 4, 0)
	end
	if e.vuruldu then
		e.vuruldu(e, h, o)
	end
	if e.hp <= 0 and not e.oldu then
		if e.olmez and e.olmez(e) then
			return
		end
		e.oldu = true
		e.olumT = g
		e.part:SetAttribute("Oldu", true)
		e.olum(e, oy)
	end
end

--- yarıçaptaki canlılar
function S.icinde(c: Vector3, r: number): { Canli }
	local o = {}
	for _, e in S.canlilar do
		if not e.oldu then
			local dx, dz = e.p.X - c.X, e.p.Z - c.Z
			local R = r + e.r
			if dx * dx + dz * dz < R * R and c.Y > e.p.Y - 8 - r * 0.4 and c.Y < e.p.Y + e.h + 7 then
				table.insert(o, e)
			end
		end
	end
	return o
end

-- ── hasar: oyuncuya ──
--- o: { kb, up, yon, burn, poison, slow, src, kacilmaz, delici }
function S.oyVur(oy: Oy, h: number, o: any): boolean
	if not S.canli(oy) or oy.tanri then
		return false
	end
	local g = os.clock()
	if oy.iT > g and not o.kacilmaz then
		if g - (oy.kacT or 0) > 0.4 then
			oy.kacT = g
			S.fx(oy.hrp.Position + Vector3.new(0, 4, 0), "sayi", "kaçtın!", "#bfe8ff")
		end
		return false
	end
	if oy.guvenliT > g then
		return false
	end
	local p = oy.hrp.Position
	local red = oy.d.red
	if S.etkin(oy, "armor") then
		red = math.min(0.85, red + 0.35)
	end
	h *= if o.delici then 1 else (1 - red)
	if S.etkin(oy, "wall") then
		h *= 0.5
	end
	if S.etkin(oy, "warm") and (o.burn or o.ates) then
		h *= 0.3
	end
	-- kalkanla engelleme
	if oy.blok and not o.delici and o.src then
		local s: Vector3 = if typeof(o.src) == "Vector3" then o.src else o.src.p
		local bak = oy.hrp.CFrame.LookVector
		local yon = Vector3.new(s.X - p.X, 0, s.Z - p.Z)
		if yon.Magnitude < 0.1 or bak:Dot(yon.Unit) > 0.2 then
			local kalkan = oy.c.eq.off
			local tam = g - oy.blokT < 0.28
			local kor = if tam then 1 elseif kalkan then 0.72 + 0.04 * (Esyalar[kalkan.k].tier or 0) else 0.45
			local bedel = if tam then 4 else 8 + h * 0.28
			if oy.st >= bedel * 0.5 then
				oy.st = math.max(0, oy.st - bedel)
				h *= 1 - math.min(1, kor)
				o = { src = o.src, kb = (o.kb or 0) * 0.35 }
				S.fx(p + bak * 2.4 + Vector3.new(0, 1.4, 0), "blok", tam)
				if tam then
					local e = o.src
					if type(e) == "table" and e.id and not e.boss then
						e.sersem = g + 1.6
					end
					S.soyle(oy, "Kusursuz savunma!", "#ffe14d")
				end
			else
				oy.blok = false
				S.etki(oy, "yorgun", 2, 1, "Savunman kırıldı", "#ff8a7a")
			end
		end
	end
	h = math.floor(h + 0.5)
	if h > 0 then
		oy.hum.Health = math.max(0, oy.hum.Health - h)
		oy.hasarT = g
		S.yolla(oy, "hasar", h, if o.src and type(o.src) == "table" then o.src.p else o.src)
		S.fxh(p + Vector3.new(0, 3, 0), "yara", h)
		if S.etkin(oy, "armor") and type(o.src) == "table" and o.src.id then
			S.canliVur(o.src, h * 0.6 + 6, { oy = oy, burn = 12, sessiz = true })
		end
	end
	if o.kb or o.up then
		local s = if o.src then (if typeof(o.src) == "Vector3" then o.src else o.src.p) else p
		local yon = o.yon or Vector3.new(p.X - s.X, 0, p.Z - s.Z)
		yon = if yon.Magnitude > 0.1 then yon.Unit else Vector3.zero
		S.yolla(oy, "itme", yon * (o.kb or 0) * 2.6 + Vector3.new(0, (o.up or 0) * 4.2, 0))
	end
	if o.burn and not S.etkin(oy, "warm") then
		S.etki(oy, "yan", o.burn, 0.022 * oy.d.hp, "Yanıyorsun", "#ff8a3a")
	end
	if o.poison then
		S.etki(oy, "zehir", 4 * o.poison + 1, 0.016 * oy.d.hp, "Zehirlendin", "#a8ff4a")
	end
	if o.slow then
		S.etki(oy, "yavas", o.slow, 1, "Yavaşladın", "#8fd8ff")
	end
	if o.stun then
		S.etki(oy, "sersem", o.stun, 1, "Sersemledin", "#ffe08a")
	end
	if oy.hum.Health <= 0 then
		S.oyOldu(oy, o.src)
	end
	return h > 0
end
S.oyOldu = function(_: Oy, _: any) end

--- daire hasarı: y farkı ve zıplama gözetilir
function S.daire(c: Vector3, r: number, h: number, o: any): number
	local n = 0
	for _, oy in S.hedefler(c, r + 40) do
		local p = oy.hrp.Position
		if O.duzUzak(p, c) < r and p.Y - c.Y < (o.yuk or 13) and p.Y - c.Y > -9 then
			if S.oyVur(oy, h, o) then
				n += 1
			end
		end
	end
	return n
end
--- yay hasarı
function S.yay(c: Vector3, yaw: number, r: number, yarim: number, h: number, o: any)
	for _, oy in S.hedefler(c, r + 40) do
		local p = oy.hrp.Position
		local dx, dz = p.X - c.X, p.Z - c.Z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < r and d > (o.ic or 0) and math.abs(p.Y - c.Y) < (o.yuk or 14) and (d < 3 or math.abs(O.acifark(O.yaw(dx, dz), yaw)) < yarim) then
			S.oyVur(oy, h, o)
		end
	end
end
--- çizgi hasarı
function S.hat(c: Vector3, yaw: number, uz: number, en: number, h: number, o: any)
	local yn = O.yon(yaw)
	for _, oy in S.hedefler(c, uz + 40) do
		local p = oy.hrp.Position
		local dx, dz = p.X - c.X, p.Z - c.Z
		local il = dx * yn.X + dz * yn.Z
		local ya = math.abs(dx * yn.Z - dz * yn.X)
		if il > -2 and il < uz and ya < en / 2 + 1 and math.abs(p.Y - c.Y) < (o.yuk or 14) then
			S.oyVur(oy, h, o)
		end
	end
end
--- genişleyen şok dalgası: üstünden zıplanır
function S.dalga(c: Vector3, R: number, hiz: number, h: number, o: any)
	S.fx(c, "dalga", R, hiz, o.renk or "#ffb35a")
	local r, vur = 0, {}
	S.kare(function(dt)
		r += hiz * dt
		for _, oy in S.hedefler(c, R + 20) do
			local p = oy.hrp.Position
			local d = O.duzUzak(p, c)
			if not vur[oy] and math.abs(d - r) < 2.6 + hiz * dt then
				local yer = Arazi.zemin(p.X, p.Y, p.Z)
				if p.Y - yer < 4.6 and math.abs(p.Y - c.Y) < 22 then
					vur[oy] = true
					S.oyVur(oy, h, o)
				end
			end
		end
		return r > R
	end)
end
--- zeminde kalan tehlike
function S.havuz(c: Vector3, r: number, sure: number, h: number, tip: string, o: any?)
	S.fx(c, "havuz", r, sure, tip)
	local t, son = 0, {}
	S.kare(function(dt)
		t += dt
		for _, oy in S.hedefler(c, r + 12) do
			local p = oy.hrp.Position
			if O.duzUzak(p, c) < r and p.Y - c.Y < 6 and p.Y - c.Y > -4 and (son[oy] or 0) < t - 0.6 then
				son[oy] = t
				S.oyVur(oy, h, o or {})
			end
		end
		return t > sure
	end)
end

-- ── mermiler ──
local mermiNo = 0
local function clamp01(a: number, b: number): number
	return math.max(0, math.min(a, b))
end
local mIsin = RaycastParams.new()
mIsin.FilterType = Enum.RaycastFilterType.Exclude
mIsin.IgnoreWater = true
--- m: { tip, p, v, g, r, omur, del, ev, renk, olcek, oy|e, vur(hedef, p), son(p) }
function S.mermi(m: any): any
	mermiNo += 1
	m.id = mermiNo
	m.t = 0
	m.g = m.g or 0
	m.vurulan = {}
	S.mermiler[m.id] = m
	S.fx(m.p, "mermi", m.id, m.tip, m.v, m.g, m.omur or 3, m.renk, m.olcek or 1, if type(m.ev) == "table" then -m.ev.p.UserId else m.ev, m.don)
	return m
end
local function mermiBitir(m: any, p: Vector3)
	S.mermiler[m.id] = nil
	S.fx(p, "mermison", m.id)
	if m.son then
		m.son(p)
	end
end
function S.mermiKare(dt: number)
	if next(S.mermiler) == nil then
		return
	end
	local haric: { Instance } = { workspace:FindFirstChild("Canlilar") :: Instance, ESYA }
	for _, oy in S.oyuncular do
		if oy.kar then
			table.insert(haric, oy.kar)
		end
	end
	mIsin.FilterDescendantsInstances = haric
	for _, m in S.mermiler do
		m.t += dt
		if m.t > (m.omur or 3) then
			mermiBitir(m, m.p)
			continue
		end
		if m.ev then
			local e = if m.oy then S.canlilar[m.ev] else m.ev
			local hp = if m.oy then (e and not e.oldu and e.p + Vector3.new(0, e.h * 0.55, 0)) else (S.canli(e) and e.hrp.Position)
			if hp then
				local hz = m.v.Magnitude
				m.v = (m.v.Unit:Lerp((hp - m.p).Unit, math.min(1, dt * (m.don or 6)))).Unit * hz
			end
		end
		local eski = m.p
		m.v += Vector3.new(0, -m.g * dt, 0)
		local yeni = eski + m.v * dt
		local yol = yeni - eski
		local uz = yol.Magnitude
		local yon = if uz > 0 then yol / uz else Vector3.zero
		-- canlı ya da oyuncu çarpışması: doğru parçasına en yakın nokta
		local bitti = false
		local function dene(orta: Vector3, r: number, yuk: number, hedef: any)
			if bitti or m.vurulan[hedef] then
				return
			end
			local q = eski + yon * clamp01((orta - eski):Dot(yon), uz)
			local dy = math.max(0, math.abs(q.Y - orta.Y) - yuk)
			local dx, dz = q.X - orta.X, q.Z - orta.Z
			if dx * dx + dz * dz + dy * dy < (r + m.r) ^ 2 then
				m.vurulan[hedef] = true
				m.vur(hedef, q)
				if m.del and m.del > 0 then
					m.del -= 1
				else
					bitti = true
					yeni = q
				end
			end
		end
		if m.oy then
			for _, e in S.canlilar do
				if not e.oldu then
					dene(e.p + Vector3.new(0, e.h * 0.5, 0), e.r, e.h * 0.5, e)
				end
			end
		else
			for _, oy in S.oyuncular do
				if S.canli(oy) then
					dene(oy.hrp.Position, 1.6, 2, oy)
				end
			end
		end
		if not bitti and uz > 0 then
			local c = workspace:Raycast(eski, yol, mIsin)
			if c and not (c.Instance:FindFirstAncestorWhichIsA("Model") and c.Instance.Parent:FindFirstChildWhichIsA("Humanoid")) then
				bitti = true
				yeni = c.Position
				if m.yere then
					m.yere(c.Position)
				end
			end
		end
		m.p = yeni
		if bitti then
			mermiBitir(m, yeni)
		end
	end
end
function S.adim(dt: number)
	local g = os.clock()
	for i = #S.isler, 1, -1 do
		local q = S.isler[i]
		if g >= q[1] then
			table.remove(S.isler, i)
			local ok, h = pcall(q[2])
			if not ok then
				warn("[iş] " .. tostring(h))
			end
		end
	end
	for i = #S.kareler, 1, -1 do
		local ok, bit = pcall(S.kareler[i], dt)
		if not ok then
			warn("[kare] " .. tostring(bit))
		end
		if bit or not ok then
			table.remove(S.kareler, i)
		end
	end
	S.mermiKare(dt)
	for no, q in S.yerde do
		local yas = g - q.t
		if yas > 180 then
			q.b:Destroy()
			S.yerde[no] = nil
		elseif yas > 0.7 then
			for _, oy in S.oyuncular do
				if S.canli(oy) and (not q.sahip or q.sahip == oy or yas > 45) and (oy.hrp.Position - q.b.Position).Magnitude < 9 and (oy.doluT or 0) < g then
					local kal = K.ver(oy.c, q.k, q.n, q.u)
					if kal < q.n then
						S.yolla(oy, "aldi", q.k, q.n - kal, q.b.Position)
						oy.kirli = true
						S.gorevTazele(oy)
					end
					if kal <= 0 then
						q.b:Destroy()
						S.yerde[no] = nil
						break
					end
					q.n = kal
					oy.doluT = g + 3
					S.soyle(oy, "Çantan dolu!", "#ff9a7a")
				end
			end
		end
	end
end

function S.oyBul(p: Player): Oy?
	return S.oyuncular[p]
end
S.D, S.H, S.O, S.K, S.Arazi, S.Esyalar, S.Players = D, H, O, K, Arazi, Esyalar, Players
return S
