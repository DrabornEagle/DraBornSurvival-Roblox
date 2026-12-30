--!strict
-- Paneller: çanta, sandık, üretim, güçlendirme, görevler, karakter, konuşma ve dükkân, ayarlar, eğlence
local I = require(script.Parent.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local K = require(script.Parent:WaitForChild("Kit") :: ModuleScript) :: any
local Ses = require(script.Parent.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local Harita = require(script.Parent:WaitForChild("Harita") :: ModuleScript) :: any
local UIS = game:GetService("UserInputService")
local CS = game:GetService("CollectionService")
local TS = game:GetService("TweenService")
local y, C, R = K.y, K.renk, K.R
local U2, V2 = UDim2.new, Vector2.new
local FS = UDim2.fromScale
local TA, TV = Enum.TextXAlignment, Enum.TextYAlignment
local OTO = Enum.AutomaticSize
local P: { [string]: any } = {}
local ekran, kok = K.ekran("Panel", 20)
ekran.Enabled = false
local perde = y("TextButton", { Text = "", AutoButtonColor = false, Size = U2(1, 400, 1, 400), Position = U2(0, -200, 0, -200), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, Modal = true, Parent = kok })
local cer = K.panel({ Name = "Cerceve", AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = U2(0, 760, 0, 366), Active = true, Parent = kok })
local cerO = y("UIScale", { Parent = cer })
local basS = y("Frame", { Size = U2(0, 34, 0, 34), Position = U2(0, 12, 0, 8), Parent = cer })
local basY = K.yaz({ Size = U2(0, 260, 0, 34), Position = U2(0, 52, 0, 8), Font = Enum.Font.Fondamento, TextSize = 27, TextColor3 = C.altin, Parent = cer })
local paraF = K.yatay({ AnchorPoint = V2(1, 0), Position = U2(1, -64, 0, 10), Size = U2(0, 130, 0, 30), Parent = cer }, 4, Enum.HorizontalAlignment.Right)
K.simge("para", { Size = U2(0, 26, 0, 26), LayoutOrder = 1, Parent = paraF })
local paraY = K.yaz({ AutomaticSize = OTO.X, Size = U2(0, 0, 1, 0), LayoutOrder = 2, Font = K.f.kalin, TextSize = 16, TextColor3 = C.altin, Parent = paraF })
local kapat = K.dugme("✕", { AnchorPoint = V2(1, 0), Position = U2(1, -8, 0, 6), Size = U2(0, 44, 0, 38), Parent = cer }, function()
	P.kapat()
end, "yan")
local ic = y("Frame", { Name = "Icerik", Position = U2(0, 12, 0, 50), Size = U2(1, -24, 1, -60), Parent = cer })
local acik: string? = nil
local yenile: (() -> ())? = nil
local PAN: { [string]: (any) -> () } = {}
local BAS: { [string]: { string } } = { canta = { "canta", "Çanta" }, sandik = { "canta", "Sandık" }, uretim = { "uretim", "Üretim" }, guclendir = { "uretim", "Rün Örsü" }, gorev = { "gorev", "Görevler" }, karakter = { "karakter", "Karakter" }, konus = { "sohbet", "" }, dukkan = { "para", "Dükkân" }, menu = { "menu", "Menü" }, harita = { "harita", "Harita" }, eglence = { "eglence", "Eğlence Modu" } }
local function boyut()
	local b = K.boy()
	cer.Size = U2(0, math.min(780, b.X - 28), 0, math.min(430, b.Y - 16))
end
I.uzerine("boyut", function()
	boyut()
	if acik and yenile then
		yenile()
	end
end)
function P.ac(ad: string, ek: any?)
	if not I.oyunda or I.oldu then
		return
	end
	if acik == ad and not ek then
		P.kapat()
		return
	end
	acik = ad
	I.panel = ad
	boyut()
	ekran.Enabled = true
	yenile = nil
	K.temizle(ic)
	K.temizle(basS)
	local b = BAS[ad]
	K.simge(b[1], { Size = FS(1, 1), Parent = basS })
	basY.Text = b[2]
	paraY.Text = tostring(I.c.coin)
	I.yay("panel", ad)
	I.yay("ses", "open")
	cerO.Scale = 0.92
	TS:Create(cerO, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	PAN[ad](ek)
end
function P.kapat()
	if not acik then
		return
	end
	if acik == "sandik" then
		I.iste("sandikAc", nil)
	end
	acik, yenile = nil, nil
	I.panel = nil
	ekran.Enabled = false
	K.temizle(ic)
	I.yay("panel", nil)
	I.yay("ses", "close")
end
perde.Activated:Connect(P.kapat)
I.uzerine("panelac", P.ac)
I.uzerine("oldun", P.kapat)
I.uzerine("kar", function()
	paraY.Text = tostring(I.c.coin)
	if yenile then
		yenile()
	end
end)
UIS.InputBegan:Connect(function(g)
	if acik and (g.KeyCode == Enum.KeyCode.ButtonB) then
		P.kapat()
	end
end)

local function bosluk(ust: Instance, h: number, s: number)
	y("Frame", { Size = U2(1, 0, 0, h), LayoutOrder = s, Parent = ust })
end
local function metin(ust: Instance, t: string, o: { [string]: any }?): TextLabel
	local p: any = { Size = U2(1, 0, 0, 0), AutomaticSize = OTO.Y, Text = t, TextWrapped = true, TextYAlignment = TV.Top, TextSize = 14, Parent = ust }
	for k, v in o or {} do
		p[k] = v
	end
	return K.yaz(p)
end

-- ══ eşya bilgisi ══
local TUR: { [string]: string } = { weapon = "Silah", tool = "Alet", armor = "Zırh", potion = "İksir", food = "Yemek", block = "Yapı", mat = "Malzeme", throw = "Fırlatılır", call = "Çağırma Taşı", misc = "Eşya" }
local function bilgi(s: any): { { any } }
	local e = I.Esyalar[s.k]
	local o = {}
	if e.dmg then
		table.insert(o, { "Hasar", string.format("%.0f", I.K.hasar(s) * (if I.d then I.d.atk else 1)) })
	end
	if e.spd and (e.type == "weapon" or e.type == "tool") then
		table.insert(o, { "Hız", string.format("%.2f sn", e.spd) })
	end
	if e.mine and e.type == "tool" then
		table.insert(o, { "Kazı gücü", tostring(e.mine) })
	end
	if e.def then
		table.insert(o, { "Zırh", "+" .. I.K.savunma(s) })
	end
	if e.warm then
		table.insert(o, { "Sıcaklık", "+" .. e.warm })
	end
	if e.food then
		table.insert(o, { "Tokluk", "+" .. e.food })
	end
	if e.hp and e.hp > 0 then
		table.insert(o, { "Can", "+" .. e.hp })
	end
	return o
end
local function bilgiCiz(ust: Instance, s: any, adet: number?)
	local e = I.Esyalar[s.k]
	local b = y("Frame", { Size = U2(1, 0, 0, 58), LayoutOrder = 1, Parent = ust })
	local kf = K.kutu({ Size = U2(0, 56, 0, 56), Parent = b })
	K.cizgi(kf, K.nadir(s.k), 2, 0.1)
	K.esya(s.k, { Size = U2(1, -8, 1, -8), Position = U2(0, 4, 0, 4), Parent = kf })
	K.yaz({ Position = U2(0, 66, 0, 2), Size = U2(1, -66, 0, 36), Font = K.f.kalin, TextSize = 16, TextWrapped = true, TextColor3 = K.nadir(s.k), Text = e.name .. (if s.u and s.u > 0 then " +" .. s.u else ""), Parent = b })
	K.yaz({ Position = U2(0, 66, 0, 38), Size = U2(1, -66, 0, 16), TextSize = 12, TextColor3 = C.soluk, Text = `{I.Tarifler.NadirAd[(e.rar or 0) + 1]} {TUR[e.type] or ""}` .. (if adet and adet > 1 then `  ·  {adet} adet` else ""), Parent = b })
	metin(ust, e.desc or "", { LayoutOrder = 2, TextSize = 13, TextColor3 = C.soluk })
	for i, q in bilgi(s) do
		local f = y("Frame", { Size = U2(1, 0, 0, 18), LayoutOrder = 2 + i, Parent = ust })
		K.yaz({ Size = FS(0.6, 1), TextSize = 13, TextColor3 = C.soluk, Text = q[1], Parent = f })
		K.yaz({ Size = FS(1, 1), Font = K.f.orta, TextSize = 14, TextXAlignment = TA.Right, Text = q[2], Parent = f })
	end
end

-- ══ yuvalar: dokun-seç, sürükle-bırak ══
type Yuva = { b: TextButton, id: any, c: UIStroke, i: Frame, n: TextLabel, k: any, u: any }
local yuvalar: { Yuva } = {}
local secili: any = nil
local function kap(id: any): any
	local c = I.c
	if type(id) == "number" then
		return c.inv[id]
	elseif id:match("^s%d+$") then
		return c.sandik and c.sandik[tonumber(id:sub(2)) :: number]
	end
	return c.eq[id]
end
local tasiMod = false
local detay: (() -> ())? = nil
local YER: { [string]: string } = { helm = "karakter", chest = "kalkan", legs = "zipla", boots = "zipla", off = "kalkan" }
local YAD: { [string]: string } = { helm = "Miğfer", chest = "Göğüs", legs = "Bacak", boots = "Çizme", off = "Kalkan" }
local function yuvaCiz(q: Yuva)
	local s = kap(q.id)
	local k = s and s.k or nil
	if q.k ~= k then
		q.k = k
		K.temizle(q.i)
		if k then
			K.esya(k, { Size = FS(1, 1), Parent = q.i })
		elseif type(q.id) == "string" and YER[q.id] then
			K.yaz({ Size = FS(1, 1), TextSize = 12, TextWrapped = true, TextXAlignment = TA.Center, TextColor3 = C.soluk, TextTransparency = 0.35, Text = YAD[q.id], Parent = q.i })
		end
	end
	q.n.Text = if s and s.n > 1 then tostring(s.n) elseif s and s.u and s.u > 0 then "+" .. s.u else ""
	local v = secili == q.id
	q.c.Color = if v then C.altin elseif s then K.nadir(s.k) else C.cizgi
	q.c.Transparency = if v then 0 elseif s then 0.3 else 0.75
	q.c.Thickness = if v then 2.6 else 1.4
end
local function hepsiCiz()
	for _, q in yuvalar do
		yuvaCiz(q)
	end
end
local hayal: GuiObject? = nil
local suruk: any = nil
local function altinda(p: Vector3): Yuva?
	for _, q in yuvalar do
		local a, b = q.b.AbsolutePosition, q.b.AbsoluteSize
		if p.X >= a.X and p.X <= a.X + b.X and p.Y >= a.Y and p.Y <= a.Y + b.Y then
			return q
		end
	end
	return nil
end
local function yuvaKur(ust: Instance, id: any, boy: number, o: { [string]: any }): Yuva
	local p: any = { Text = "", AutoButtonColor = false, Size = U2(0, boy, 0, boy), BackgroundColor3 = C.koyu, BackgroundTransparency = 0.35, Parent = ust }
	for k, v in o do
		p[k] = v
	end
	local b = y("TextButton", p)
	K.kose(b, 8)
	local c = K.cizgi(b, C.cizgi, 1.4, 0.7)
	local i = y("Frame", { Size = U2(1, -6, 1, -6), Position = U2(0, 3, 0, 3), Parent = b })
	local n = K.yaz({ AnchorPoint = V2(1, 1), Position = U2(1, -3, 1, 0), Size = U2(1, 0, 0, 15), Font = K.f.kalin, TextSize = 12, TextXAlignment = TA.Right, ZIndex = 3, Parent = b })
	K.golge(n, 1.4)
	local q: Yuva = { b = b, id = id, c = c, i = i, n = n, k = false, u = nil }
	table.insert(yuvalar, q)
	b.InputBegan:Connect(function(g)
		if g.UserInputType == Enum.UserInputType.MouseButton1 or g.UserInputType == Enum.UserInputType.Touch then
			suruk = { q = q, g = g, p = g.Position, ac = false }
		end
	end)
	return q
end
UIS.InputChanged:Connect(function(g)
	if suruk and (g == suruk.g or g.UserInputType == Enum.UserInputType.MouseMovement) then
		if not suruk.ac and (g.Position - suruk.p).Magnitude > 12 and kap(suruk.q.id) then
			suruk.ac = true
			hayal = K.esya(kap(suruk.q.id).k, { Size = U2(0, 46, 0, 46), AnchorPoint = V2(0.5, 0.5), ZIndex = 50, Parent = kok })
		end
		if suruk.ac and hayal then
			local s, a = K.olcek(), kok.AbsolutePosition
			hayal.Position = U2(0, (g.Position.X - a.X) / s, 0, (g.Position.Y - a.Y) / s)
		end
	end
end)
UIS.InputEnded:Connect(function(g)
	if suruk and (g == suruk.g or g.UserInputType == Enum.UserInputType.MouseButton1) then
		local d = suruk
		suruk = nil
		if hayal then
			hayal:Destroy()
			hayal = nil
		end
		if not acik or not d.q.b.Parent then
			return
		end
		if d.ac then
			local h = altinda(g.Position)
			if h and h.id ~= d.q.id then
				I.iste("tasi", d.q.id, h.id)
				secili = h.id
				I.yay("ses", "pickup")
			end
		elseif tasiMod and secili ~= nil and secili ~= d.q.id then
			I.iste("tasi", secili, d.q.id)
			secili = d.q.id
			tasiMod = false
			I.yay("ses", "pickup")
		else
			tasiMod = false
			secili = d.q.id
			I.yay("ses", "click")
		end
		hepsiCiz()
		if detay then
			detay()
		end
	end
end)

local function cantaKur(sandikli: boolean)
	yuvalar = {}
	secili, tasiMod = nil, false
	local w = cer.Size.X.Offset - 24
	local h = cer.Size.Y.Offset - 60
	local solG = if sandikli then 5 * 44 + 4 else 132
	local boy = math.clamp(math.floor(math.min((w - solG - 200) / 8, (h - 46) / 5)) - 4, 34, 52)
	-- sol: giyim ya da sandık
	local sol = y("Frame", { Size = U2(0, solG, 1, 0), Parent = ic })
	if sandikli then
		for i = 1, 20 do
			yuvaKur(sol, "s" .. i, 41, { Position = U2(0, ((i - 1) % 5) * 45, 0, ((i - 1) // 5) * 45) })
		end
		K.dugme("Hepsini al", { Position = U2(0, 0, 0, 190), Size = U2(0, 220, 0, 40), Parent = sol }, function()
			for i = 1, 20 do
				if kap("s" .. i) then
					for j = 1, 40 do
						if not kap(j) then
							I.iste("tasi", "s" .. i, j)
							I.c.inv[j] = I.c.sandik[i]
							I.c.sandik[i] = false
							break
						end
					end
				end
			end
			hepsiCiz()
		end, "yan")
	else
		for i, k in { "helm", "chest", "legs", "boots", "off" } do
			yuvaKur(sol, k, 46, { Position = U2(0, if i == 5 then 54 else 0, 0, if i == 5 then 0 else (i - 1) * 51) })
		end
		local d = I.d
		local t = K.yaz({ Position = U2(0, 54, 0, 54), Size = U2(0, 76, 0, 150), TextSize = 12, RichText = true, TextYAlignment = TV.Top, TextWrapped = true, Parent = sol })
		if d then
			t.Text = `<font color="#ff8a7a">❤</font> {d.hp}\n<font color="#7fb0ff">◆</font> {d.mp}\n🛡 {d.def}\n⚔ ×{string.format("%.2f", d.atk)}\n★ %{math.floor(d.crit * 100)}\n🔥 +{d.warm}`
			t.LineHeight = 1.35
		end
	end
	-- orta: 40 göz
	local orta = y("Frame", { Position = U2(0, solG + 8, 0, 0), Size = U2(0, 8 * (boy + 4), 1, 0), Parent = ic })
	for i = 1, 40 do
		local r = (i - 1) // 8
		yuvaKur(orta, i, boy, { Position = U2(0, ((i - 1) % 8) * (boy + 4), 0, r * (boy + 4) + (if r > 0 then 8 else 0)), BackgroundTransparency = if r == 0 then 0.1 else 0.4 })
	end
	local dz = K.dugme("Sırala", { Position = U2(0, 0, 0, 5 * (boy + 4) + 12), Size = U2(0, 96, 0, math.clamp(h - 5 * (boy + 4) - 12, 34, 40)), Parent = orta }, function()
		I.iste("diz")
	end, "yan")
	dz.Visible = h - 5 * (boy + 4) - 12 > 24
	K.yaz({ Position = U2(0, 106, 0, 5 * (boy + 4) + 12), Size = U2(1, -106, 0, 28), TextSize = 12, TextColor3 = C.soluk, TextWrapped = true, Visible = dz.Visible, Text = "Üst sıra kısayol. Sürükleyerek taşıyabilirsin.", Parent = orta })
	-- sağ: ayrıntı
	local xs = solG + 8 + 8 * (boy + 4) + 6
	local det = K.kutu({ Position = U2(0, xs, 0, 0), Size = U2(1, -xs, 1, 0), Parent = ic }, 0.55)
	local lis = K.liste({ Position = U2(0, 8, 0, 6), Size = U2(1, -12, 1, -12), Parent = det }, 5)
	detay = function()
		K.temizle(lis)
		local s = secili ~= nil and kap(secili)
		if not s then
			metin(lis, if sandikli then "Bir eşyaya dokun, sonra Taşı ile yerini seç." else "Bilgisini görmek için bir eşyaya dokun.", { TextColor3 = C.soluk })
			return
		end
		local e = I.Esyalar[s.k]
		bilgiCiz(lis, s, s.n)
		local n = 20
		local function dug(t: string, f: () -> (), tur: string?)
			n += 1
			K.dugme(t, { Size = U2(1, 0, 0, 40), LayoutOrder = n, Parent = lis }, f, tur)
		end
		local id = secili
		if type(id) == "number" then
			if sandikli then
				dug("Sandığa koy", function()
					for j = 1, 20 do
						if not kap("s" .. j) then
							I.iste("tasi", id, "s" .. j)
							return
						end
					end
				end)
			end
			if e.type == "armor" then
				dug("Giy", function()
					I.iste("giy", id)
				end)
			elseif e.type == "food" or e.type == "potion" or e.type == "call" or s.k == "egg" or s.k == "scroll" or e.type == "misc" then
				dug("Kullan", function()
					I.iste("kullan", id)
				end)
			end
			if id > 8 then
				dug("Kısayola al", function()
					local h2 = I.c.hot
					for j = 1, 8 do
						if not I.c.inv[j] then
							h2 = j
							break
						end
					end
					I.iste("tasi", id, h2)
					secili = h2
				end, "yan")
			end
		elseif id:sub(1, 1) == "s" and #id < 4 then
			dug("Çantaya al", function()
				for j = 1, 40 do
					if not kap(j) then
						I.iste("tasi", id, j)
						return
					end
				end
			end)
		else
			dug("Çıkar", function()
				I.iste("cikar", id)
			end)
		end
		dug(if tasiMod then "Yer seç…" else "Taşı", function()
			tasiMod = not tasiMod
			if detay then
				detay()
			end
		end, "yan")
		if type(id) == "number" then
			if s.n > 1 then
				dug("Yarıya böl", function()
					I.iste("bol", id)
				end, "yan")
			end
			dug("Yere at", function()
				I.iste("at", id)
				secili = nil
			end, "kirmizi")
		end
	end
	yenile = function()
		hepsiCiz()
		if detay then
			detay()
		end
	end
	;(yenile :: any)()
end
PAN.canta = function()
	cantaKur(false)
end
PAN.sandik = function()
	cantaKur(true)
end

-- ══ üretim ══
local function istasyonlar(): { [string]: boolean }
	local o: { [string]: boolean } = { el = true }
	local p = I.yer()
	for _, m in CS:GetTagged("Istasyon") do
		if m:IsA("Model") and m.PrimaryPart and m:IsDescendantOf(workspace) and (m.PrimaryPart.Position - p).Magnitude < 22 then
			o[m:GetAttribute("Istasyon") :: string] = true
		end
	end
	return o
end
local function girdiAd(k: string): string
	if k:sub(1, 1) == "#" then
		return ({ ["#log"] = "Kütük", ["#planks"] = "Tahta", ["#leaves"] = "Yaprak", ["#stone"] = "Taş", ["#flower"] = "Çiçek" })[k] or k:sub(2)
	end
	return I.Esyalar[k] and I.Esyalar[k].name or k
end
local function girdiSimge(k: string): string
	if k:sub(1, 1) == "#" then
		for a in I.Esyalar do
			if I.K.eslesir(k, a) then
				return a
			end
		end
	end
	return k
end
local kat, tarifNo, adet, yalniz = "temel", nil :: number?, 1, false
PAN.uretim = function(ist: any)
	if type(ist) == "string" and ist ~= "" then
		for _, r in I.Tarifler.Liste do
			if r.st == ist and I.c.lv >= r.lv then
				kat = r.cat
				break
			end
		end
		tarifNo = nil
	end
	K.sekmeler(ic, I.Tarifler.Kategori, kat, function(k)
		kat, tarifNo, adet = k, nil, 1
		if yenile then
			yenile()
		end
	end, { Size = U2(1, 0, 0, 40) })
	local sol = K.liste({ Position = U2(0, 0, 0, 46), Size = U2(1, -262, 1, -46), Parent = ic }, 0, { U2(0, 62, 0, 62), U2(0, 6, 0, 6) })
	local sag = K.kutu({ AnchorPoint = V2(1, 0), Position = U2(1, 0, 0, 46), Size = U2(0, 254, 1, -46), Parent = ic }, 0.55)
	local det = K.liste({ Position = U2(0, 8, 0, 6), Size = U2(1, -12, 1, -58), Parent = sag }, 5)
	local altF = y("Frame", { AnchorPoint = V2(0, 1), Position = U2(0, 8, 1, -6), Size = U2(1, -16, 0, 44), Parent = sag })
	local goz: { [number]: any } = {}
	local kurK: string? = nil

	local function detayCiz()
		K.temizle(det)
		K.temizle(altF)

		local r = tarifNo and I.Tarifler.Liste[tarifNo]
		if not r then
			metin(det, "Yapmak istediğin eşyayı seç.", { TextColor3 = C.soluk })
			return
		end
		bilgiCiz(det, { k = r.out, n = r.n, u = 0 }, r.n)
		metin(det, "Gerekenler", { LayoutOrder = 20, Font = K.f.orta, TextColor3 = C.altin, TextSize = 13 })
		local n = 20
		for k, v in r["in"] do
			n += 1
			local f = y("Frame", { Size = U2(1, 0, 0, 28), LayoutOrder = n, Parent = det })
			K.esya(girdiSimge(k), { Size = U2(0, 26, 0, 26), Parent = f })
			K.yaz({ Position = U2(0, 32, 0, 0), Size = U2(1, -90, 1, 0), TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Text = girdiAd(k), Parent = f })
			local var = I.K.say(I.c, k)
			K.yaz({ Size = FS(1, 1), Font = K.f.orta, TextSize = 14, TextXAlignment = TA.Right, Text = `{var}/{v * adet}`, TextColor3 = if var >= v * adet then C.yesil else C.kirmizi, Parent = f })
		end
		local ist2 = istasyonlar()
		local var = ist2[r.st] or I.eglence
		metin(det, (if var then "✓ " else "✕ ") .. I.Tarifler.Istasyon[r.st] .. (if r.st == "el" then " yapılır" elseif var then " yakında" else " yakınında olmalısın"), { LayoutOrder = 40, TextSize = 13, TextColor3 = if var then C.yesil else C.kirmizi })
		if I.c.lv < r.lv then
			metin(det, `✕ Seviye {r.lv} gerekli`, { LayoutOrder = 41, TextSize = 13, TextColor3 = C.kirmizi })
		end
		local ok = I.K.uretilir(I.c, r, ist2, I.eglence)
		K.dugme("−", { Size = U2(0, 40, 1, 0), Parent = altF }, function()
			adet = math.max(1, if adet > 5 then adet - 5 else adet - 1)
			detayCiz()
		end, "yan")
		K.yaz({ Position = U2(0, 40, 0, 0), Size = U2(0, 30, 1, 0), Font = K.f.kalin, TextSize = 16, TextXAlignment = TA.Center, Text = tostring(adet), Parent = altF })
		K.dugme("+", { Position = U2(0, 70, 0, 0), Size = U2(0, 40, 1, 0), Parent = altF }, function()
			adet = math.min(25, if adet >= 5 then adet + 5 else adet + 1)
			detayCiz()
		end, "yan")
		K.dugme("Üret", { Position = U2(0, 118, 0, 0), Size = U2(1, -118, 1, 0), Parent = altF }, function()
			I.iste("uret", tarifNo, adet)
		end, if ok then "ana" else "yan")
	end
	yenile = function()
		local ist2 = istasyonlar()
		if kurK ~= kat then
			kurK = kat
			K.temizle(sol)
			goz = {}
			for i, r in I.Tarifler.Liste do
				if r.cat == kat then
					local b = y("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.koyu, BackgroundTransparency = 0.3, LayoutOrder = i + r.lv * 1000, Parent = sol })
					K.kose(b, 9)
					local c = K.cizgi(b, K.nadir(r.out), 1.6, 0.3)
					local im = K.esya(r.out, { Size = U2(1, -12, 1, -12), Position = U2(0, 6, 0, 6), Parent = b })
					local kl = K.yaz({ AnchorPoint = V2(1, 1), Position = U2(1, -4, 1, -2), Size = U2(1, 0, 0, 15), Font = K.f.kalin, TextSize = 12, TextXAlignment = TA.Right, ZIndex = 3, Text = if r.n > 1 then "×" .. r.n else "", Parent = b })
					K.golge(kl, 1.4)
					local kr = y("Frame", { Size = FS(1, 1), BackgroundColor3 = C.koyu, BackgroundTransparency = 0.45, ZIndex = 2, Parent = b })
					K.kose(kr, 9)
					goz[i] = { c = c, kr = kr, r = r, im = im }
					K.basili(b, function()
						tarifNo, adet = i, 1
						if yenile then
							yenile()
						end
					end)
					if not tarifNo and I.K.uretilir(I.c, r, ist2, I.eglence) then
						tarifNo = i
					end
				end
			end
		end
		for i, q in goz do
			local ok = I.K.uretilir(I.c, q.r, ist2, I.eglence)
			q.kr.Visible = not ok
			q.c.Thickness = if tarifNo == i then 3 else 1.6
			q.c.Color = if tarifNo == i then C.altin else K.nadir(q.r.out)
			q.c.Transparency = if tarifNo == i then 0 elseif ok then 0.1 else 0.6
		end
		detayCiz()
	end
	;(yenile :: any)()
	yalniz = yalniz
end
I.uzerine("uretti", function(k, n)
	I.yay("ses", "craft")
	I.yay("soyle", `{I.Esyalar[k].name} üretildi` .. (if n > 1 then ` (×{n})` else ""), "#8df0a0")
end)

-- ══ güçlendirme ══
PAN.guclendir = function()
	local sec: any = nil
	local sol = K.liste({ Size = U2(1, -280, 1, 0), Parent = ic }, 0, { U2(0, 62, 0, 62), U2(0, 6, 0, 6) })
	local sag = K.kutu({ AnchorPoint = V2(1, 0), Position = U2(1, 0, 0, 0), Size = U2(0, 272, 1, 0), Parent = ic }, 0.55)
	local det = K.liste({ Position = U2(0, 8, 0, 6), Size = U2(1, -12, 1, -60), Parent = sag }, 5)
	local altF = y("Frame", { AnchorPoint = V2(0, 1), Position = U2(0, 8, 1, -6), Size = U2(1, -16, 0, 46), Parent = sag })
	yenile = function()
		K.temizle(sol)
		local function ekle(id: any, s: any, n: number)
			local e = I.Esyalar[s.k]
			if not (e.dmg or e.def) or e.type == "throw" then
				return
			end
			if sec == nil then
				sec = id
			end
			local b = y("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.koyu, BackgroundTransparency = 0.3, LayoutOrder = n, Parent = sol })
			K.kose(b, 9)
			K.cizgi(b, if sec == id then C.altin else K.nadir(s.k), if sec == id then 3 else 1.6, 0.1)
			K.esya(s.k, { Size = U2(1, -12, 1, -12), Position = U2(0, 6, 0, 6), Parent = b })
			local l = K.yaz({ AnchorPoint = V2(1, 1), Position = U2(1, -4, 1, -2), Size = U2(1, 0, 0, 15), Font = K.f.kalin, TextSize = 13, TextXAlignment = TA.Right, Text = "+" .. (s.u or 0), Parent = b })
			K.golge(l, 1.4)
			K.basili(b, function()
				sec = id
				if yenile then
					yenile()
				end
			end)
		end
		for i, k in I.K.GIYIM do
			if I.c.eq[k] then
				ekle(k, I.c.eq[k], i)
			end
		end
		for i, s in I.c.inv do
			if s then
				ekle(i, s, 100 + i)
			end
		end
		K.temizle(det)
		K.temizle(altF)
		local s = sec ~= nil and kap(sec)
		if not s then
			metin(det, "Güçlendirilecek silah ya da zırhın yok.", { TextColor3 = C.soluk })
			return
		end
		bilgiCiz(det, s)
		local u = s.u or 0
		if u >= 10 then
			metin(det, "En yüksek güçte!", { LayoutOrder = 30, Font = K.f.orta, TextColor3 = C.altin })
			return
		end
		metin(det, `+{u} → +{u + 1}   Başarı şansı %{math.floor(I.K.gucSans[u + 1] * 100)}`, { LayoutOrder = 20, Font = K.f.orta, TextColor3 = C.altin })
		local tam = true
		local n = 20
		for k, v in I.K.gucBedel(u, I.Esyalar[s.k].tier or 0) do
			n += 1
			local var = I.K.say(I.c, k)
			tam = tam and var >= v
			local f = y("Frame", { Size = U2(1, 0, 0, 28), LayoutOrder = n, Parent = det })
			if k == "coin" then
				K.simge("para", { Size = U2(0, 26, 0, 26), Parent = f })
			else
				K.esya(k, { Size = U2(0, 26, 0, 26), Parent = f })
			end
			K.yaz({ Position = U2(0, 32, 0, 0), Size = U2(1, -100, 1, 0), TextSize = 13, Text = if k == "coin" then "Altın" else girdiAd(k), Parent = f })
			K.yaz({ Size = FS(1, 1), Font = K.f.orta, TextSize = 14, TextXAlignment = TA.Right, Text = `{var}/{v}`, TextColor3 = if var >= v then C.yesil else C.kirmizi, Parent = f })
		end
		K.dugme("Döv", { Size = FS(1, 1), Parent = altF }, function()
			I.iste("guclendir", sec)
		end, if tam or I.eglence then "ana" else "yan")
	end
	;(yenile :: any)()
end
I.uzerine("guclendi", function(r, k, u)
	local ad = I.Esyalar[k].name
	if r == "ok" then
		I.yay("ses", "upgrade")
		I.yay("soyle", `Örs parladı! {ad} +{u}`, "#ffe08a")
	elseif r == "olmadi" then
		I.yay("ses", "error")
		I.yay("soyle", "Örs sustu. Bu kez olmadı", "#ff9a7a")
	elseif r == "bedel" then
		I.yay("ses", "error")
		I.yay("soyle", "Malzemen eksik", "#ff9a7a")
	end
end)

-- ══ görevler ══
local gSek = "aktif"
local gSec: string? = nil
local function odul(ust: Instance, g: any, n: number)
	local f = K.yatay({ Size = U2(1, 0, 0, 40), LayoutOrder = n, Parent = ust }, 6)
	for _, q in { { "goz", g.xp .. " TP" }, { "para", tostring(g.coin) } } do
		if q[2] ~= "0" then
			local b = K.yatay({ Size = U2(0, 0, 1, 0), AutomaticSize = OTO.X, Parent = f }, 3)
			if q[1] == "para" then
				K.simge("para", { Size = U2(0, 24, 0, 24), Parent = b })
			end
			K.yaz({ AutomaticSize = OTO.X, Size = U2(0, 0, 1, 0), Font = K.f.orta, TextSize = 14, TextColor3 = if q[1] == "para" then C.altin else C.mavi, Text = q[2], Parent = b })
		end
	end
	for _, e in g.items or {} do
		local b = K.kutu({ Size = U2(0, 38, 0, 38), Parent = f }, 0.4)
		K.esya(e[1], { Size = U2(1, -4, 1, -4), Position = U2(0, 2, 0, 2), Parent = b })
		local l = K.yaz({ AnchorPoint = V2(1, 1), Position = U2(1, -2, 1, 0), Size = U2(1, 0, 0, 14), Font = K.f.kalin, TextSize = 12, TextXAlignment = TA.Right, Text = tostring(e[2]), Parent = b })
		K.golge(l, 1.3)
	end
end
local function hedefler(ust: Instance, g: any, s: any, n: number)
	for i, h in g.goal do
		local p = if s then math.min(s.p[i], h.n) else 0
		local t = p >= h.n
		metin(ust, (if t then "✓ " else "• ") .. `{h.label}  ({p}/{h.n})`, { LayoutOrder = n + i, Font = K.f.orta, TextSize = 14, TextColor3 = if t then C.yesil else C.yazi })
	end
end
PAN.gorev = function()
	K.sekmeler(ic, { { "aktif", "Süren" }, { "yeni", "Alınabilir" }, { "biten", "Biten" } }, gSek, function(k)
		gSek, gSec = k, nil
		if yenile then
			yenile()
		end
	end)
	local sol = K.liste({ Position = U2(0, 0, 0, 46), Size = U2(0.42, -6, 1, -46), Parent = ic }, 6)
	local sag = K.kutu({ Position = U2(0.42, 0, 0, 46), Size = U2(0.58, 0, 1, -46), Parent = ic }, 0.55)
	local det = K.liste({ Position = U2(0, 12, 0, 8), Size = U2(1, -18, 1, -16), Parent = sag }, 6)
	yenile = function()
		local c = I.c
		local l = {}
		if gSek == "aktif" then
			l = I.K.gorevAktif(c)
		elseif gSek == "yeni" then
			l = I.K.gorevListe(c)
		else
			for _, g in I.Gorevler do
				if c.quests[g.id] and c.quests[g.id].s == 2 then
					table.insert(l, g)
				end
			end
		end
		K.temizle(sol)
		K.temizle(det)
		local sg = nil
		for _, g in l do
			if g.id == gSec then
				sg = g
			end
		end
		sg = sg or l[1]
		if #l == 0 then
			metin(sol, if gSek == "aktif" then "Süren görevin yok. Başında ! olan köylülerle konuş." elseif gSek == "yeni" then "Şimdilik yeni görev yok. Seviye atla ya da yeni köyler keşfet." else "Henüz görev bitirmedin.", { TextColor3 = C.soluk })
			return
		end
		for i, g in l do
			local s = c.quests[g.id]
			local b = y("TextButton", { Text = "", AutoButtonColor = false, Size = U2(1, 0, 0, 46), LayoutOrder = i, BackgroundColor3 = if g == sg then R("#6a3520") else C.zemin3, BackgroundTransparency = 0.25, Parent = sol })
			K.kose(b, 8)
			if g == sg then
				K.cizgi(b, C.altin, 1.6, 0.2)
			end
			K.yaz({ Position = U2(0, 10, 0, 5), Size = U2(1, -40, 0, 18), Font = K.f.orta, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, Text = g.name, TextColor3 = if g.main then C.altin else C.yazi, Parent = b })
			K.yaz({ Position = U2(0, 10, 0, 24), Size = U2(1, -40, 0, 15), TextSize = 12, TextColor3 = C.soluk, Text = (if g.main then "Ana görev · " else "") .. I.koylu[g.npc].name, Parent = b })
			if s and s.s == 1 then
				K.yaz({ AnchorPoint = V2(1, 0), Position = U2(1, -10, 0, 0), Size = U2(0, 24, 1, 0), Font = K.f.kalin, TextSize = 22, TextXAlignment = TA.Right, TextColor3 = C.yesil, Text = "✓", Parent = b })
			elseif c.track == g.id then
				K.simge("pusula", { AnchorPoint = V2(1, 0.5), Position = U2(1, -8, 0.5, 0), Size = U2(0, 24, 0, 24), Parent = b })
			end
			K.basili(b, function()
				gSec = g.id
				if yenile then
					yenile()
				end
			end)
		end
		local g = sg
		local s = c.quests[g.id]
		metin(det, g.name, { LayoutOrder = 1, Font = K.f.kalin, TextSize = 18, TextColor3 = C.altin })
		metin(det, if s and s.s == 2 then g.done else g.text, { LayoutOrder = 2, TextSize = 14 })
		if not (s and s.s == 2) then
			hedefler(det, g, s, 3)
		end
		metin(det, "Ödül", { LayoutOrder = 20, Font = K.f.orta, TextSize = 13, TextColor3 = C.soluk })
		odul(det, g, 21)
		local n = I.koylu[g.npc]
		local kr = n.koy and I.D.yer[n.koy] or I.D.yer.home
		if not s then
			metin(det, `{n.name} ({kr.ad}) ile konuşarak al.`, { LayoutOrder = 22, TextSize = 13, TextColor3 = C.soluk })
		elseif s.s == 1 then
			metin(det, `Ödülünü almak için {n.name} ({kr.ad}) ile konuş.`, { LayoutOrder = 22, TextSize = 13, TextColor3 = C.yesil })
		end
		if s and s.s < 2 then
			K.dugme(if c.track == g.id then "İzleniyor" else "Haritada izle", { Size = U2(0, 190, 0, 42), LayoutOrder = 23, Parent = det }, function()
				I.iste("iz", g.id)
				c.track = g.id
				if yenile then
					yenile()
				end
			end, if c.track == g.id then "yan" else "ana")
		end
	end
	;(yenile :: any)()
end
I.uzerine("gorevbitti", function(id)
	local g = I.K.gorevHarita[id]
	I.yay("ses", "quest")
	I.yay("bayrak", "Görev tamam: " .. g.name, `Ödülünü {I.koylu[g.npc].name} veriyor`, "#8df0a0", 2.6)
end)
I.uzerine("gorevalindi", function(id)
	I.yay("ses", "quest")
	I.yay("soyle", "Yeni görev: " .. I.K.gorevHarita[id].name, "#ffd58a")
end)
I.uzerine("gorevteslim", function()
	I.yay("ses", "level")
end)

-- ══ karakter ══
local kSek = "ozellik"
PAN.karakter = function()
	local sekF = y("Frame", { Size = U2(1, 0, 0, 40), Parent = ic })
	K.sekmeler(sekF, { { "ozellik", "Özellikler" }, { "yetenek", "Yetenekler" }, { "dev", "Devler" }, { "ay", "Aylar" }, { "ejder", "Ejder" } }, kSek, function(k)
		kSek = k
		if yenile then
			yenile()
		end
	end)
	local lis = K.liste({ Position = U2(0, 0, 0, 46), Size = U2(1, 0, 1, -46), Parent = ic }, 7)
	yenile = function()
		local kay = lis.CanvasPosition
		K.temizle(lis)
		local c, d = I.c, I.d
		local sn = I.Siniflar.Harita[c.cls]
		if kSek == "ozellik" then
			local b = K.kutu({ Size = U2(1, 0, 0, 52), LayoutOrder = 1, Parent = lis })
			K.yaz({ Position = U2(0, 12, 0, 3), Size = U2(0.6, 0, 0, 24), Font = K.f.kalin, TextSize = 18, TextColor3 = R(sn.col), Text = `{sn.name}  Sv {c.lv}`, Parent = b })
			K.yaz({ Position = U2(0, 12, 0, 28), Size = U2(0.6, 0, 0, 18), TextSize = 13, TextColor3 = C.soluk, Text = `{c.xp} / {I.K.xpGerek(c.lv)} tecrübe`, Parent = b })
			K.yaz({ AnchorPoint = V2(1, 0), Position = U2(1, -12, 0, 0), Size = U2(0.4, 0, 1, 0), Font = K.f.kalin, TextSize = 17, TextXAlignment = TA.Right, TextColor3 = if c.sp > 0 then C.altin else C.soluk, Text = `{c.sp} puan`, Parent = b })
			for i, q in I.Siniflar.Ozellik do
				local f = K.kutu({ Size = U2(1, 0, 0, 46), LayoutOrder = 1 + i, Parent = lis })
				K.yaz({ Position = U2(0, 12, 0, 4), Size = U2(0.6, 0, 0, 20), Font = K.f.orta, TextSize = 15, Text = q[2], Parent = f })
				K.yaz({ Position = U2(0, 12, 0, 24), Size = U2(0.7, 0, 0, 16), TextSize = 12, TextColor3 = C.soluk, Text = (q[3]:gsub("%%(%d)", "%%%1")), Parent = f })
				K.yaz({ AnchorPoint = V2(1, 0), Position = U2(1, -66, 0, 0), Size = U2(0, 60, 1, 0), Font = K.f.kalin, TextSize = 20, TextXAlignment = TA.Right, Text = tostring(c.stats[q[1]]), Parent = f })
				local a = K.dugme("+", { AnchorPoint = V2(1, 0.5), Position = U2(1, -6, 0.5, 0), Size = U2(0, 44, 0, 40), Parent = f }, function()
					I.iste("puan", q[1])
				end, if c.sp > 0 then "yesil" else "yan")
				a.Visible = c.sp > 0
			end
			metin(lis, `Can {d.hp}   ·   Öz {d.mp}   ·   Zırh {d.def} (%{math.floor(d.red * 100)} azaltma)   ·   Saldırı ×{string.format("%.2f", d.atk)}   ·   Kritik %{math.floor(d.crit * 100)}   ·   Yenilen canavar {c.kills or 0}   ·   Sağ çıkılan gece {c.nights or 0}`, { LayoutOrder = 9, TextSize = 13, TextColor3 = C.soluk })
		elseif kSek == "yetenek" then
			for i, sk in sn.skills do
				local ac = c.lv >= sk.lv
				local f = K.kutu({ Size = U2(1, 0, 0, 66), LayoutOrder = i, Parent = lis })
				local g = K.yetenek(sk, { Position = U2(0, 7, 0, 7), Size = U2(0, 52, 0, 52), Parent = f })
				K.kose(g, 10)
				K.yaz({ Position = U2(0, 70, 0, 6), Size = U2(1, -200, 0, 20), Font = K.f.orta, TextSize = 15, TextColor3 = if ac then R(sk.col) else C.soluk, Text = sk.name, Parent = f })
				K.yaz({ Position = U2(0, 70, 0, 26), Size = U2(1, -80, 0, 34), TextSize = 13, TextWrapped = true, TextYAlignment = TV.Top, Text = sk.desc, Parent = f })
				K.yaz({ AnchorPoint = V2(1, 0), Position = U2(1, -10, 0, 6), Size = U2(0, 160, 0, 18), TextSize = 12, TextXAlignment = TA.Right, TextColor3 = if ac then C.mavi else C.kirmizi, Text = if ac then `{sk.mp} öz · {sk.cd} sn` else `Seviye {sk.lv}`, Parent = f })
			end
		elseif kSek == "dev" then
			local l = {}
			for k, v in I.Devler do
				if type(v) == "table" and v.name then
					table.insert(l, { k, v })
				end
			end
			table.sort(l, function(a, b)
				return a[2].lv < b[2].lv
			end)
			for i, q in l do
				local v = q[2]
				local n = c.bosses[q[1]] or 0
				local f = K.kutu({ Size = U2(1, 0, 0, 62), LayoutOrder = i, Parent = lis })
				K.cizgi(f, R(v.col), 1.3, if n > 0 then 0.2 else 0.75)
				K.yaz({ Position = U2(0, 12, 0, 5), Size = U2(1, -150, 0, 20), Font = K.f.orta, TextSize = 15, TextColor3 = R(v.col), Text = `{v.name}, {v.title}`, Parent = f })
				K.yaz({ Position = U2(0, 12, 0, 26), Size = U2(1, -24, 0, 32), TextSize = 12, TextWrapped = true, TextYAlignment = TV.Top, TextColor3 = C.soluk, Text = v.tip, Parent = f })
				K.yaz({ AnchorPoint = V2(1, 0), Position = U2(1, -12, 0, 5), Size = U2(0, 130, 0, 20), Font = K.f.orta, TextSize = 13, TextXAlignment = TA.Right, TextColor3 = if n > 0 then C.yesil else C.soluk, Text = if n > 0 then `✓ {n} kez yenildi` else `Önerilen Sv {v.lv}`, Parent = f })
			end
		elseif kSek == "ay" then
			metin(lis, "Her gece başka bir ay doğar. Güçlenince biri üstüne inebilir. On bir yüzünü de yen!", { LayoutOrder = 0, TextColor3 = C.soluk, TextSize = 13 })
			for i, a in I.Aylar do
				local v = c.moons[if a.key == "" then "dis" else a.key]
				local f = K.kutu({ Size = U2(1, 0, 0, 56), LayoutOrder = i, Parent = lis })
				K.cizgi(f, R(a.col), 1.3, if v then 0.15 else 0.75)
				local t = y("Frame", { Position = U2(0, 9, 0, 9), Size = U2(0, 38, 0, 38), BackgroundColor3 = if v then R(a.col) else R("#3a3344"), BackgroundTransparency = 0, Parent = f })
				y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = t })
				K.yaz({ Size = FS(1, 1), TextSize = 18, TextXAlignment = TA.Center, Text = if v then "🌕" else "?", Font = K.f.kalin, Parent = t })
				K.yaz({ Position = U2(0, 58, 0, 6), Size = U2(1, -66, 0, 20), Font = K.f.orta, TextSize = 15, TextColor3 = R(a.col2), Text = `{a.ad}, {a.title}` .. (if v then "  ✓" else ""), Parent = f })
				K.yaz({ Position = U2(0, 58, 0, 26), Size = U2(1, -66, 0, 28), TextSize = 12, TextWrapped = true, TextYAlignment = TV.Top, TextColor3 = C.soluk, Text = a.tip, Parent = f })
			end
		else
			if (c.drake or 0) > 0 then
				metin(lis, "Ejder yoldaşın seninle uçuyor ve düşmanlarına saldırıyor.", { LayoutOrder = 1, Font = K.f.orta, TextSize = 16, TextColor3 = C.altin })
				metin(lis, "Bir yumurta daha kırarsan yoldaşın başka bir ejderle değişir.", { LayoutOrder = 2, TextColor3 = C.soluk })
				local vf = y("ViewportFrame", { Size = U2(0, 220, 0, 180), LayoutOrder = 3, Ambient = Color3.fromRGB(170, 170, 180), LightDirection = Vector3.new(-1, -1, -1), Parent = lis })
				local r = I.X.kur(I.X.ejder(c.drake), 1)
				for j, z in I.X.durus(r, CFrame.Angles(0, 0.5, 0)) do
					r.parca[j].CFrame = z
				end
				r.model.Parent = vf
				local kam = y("Camera", { FieldOfView = 40, CFrame = CFrame.lookAt(Vector3.new(0, 1.6, -8), Vector3.new(0, 0.3, 0)), Parent = vf })
				vf.CurrentCamera = kam
			else
				metin(lis, "Henüz ejder yoldaşın yok.", { LayoutOrder = 1, Font = K.f.orta, TextSize = 16 })
				metin(lis, "Ejder yumurtası bul: devler düşürür, hazine sandıklarından çıkar, Pırpır 260 altına satar. Yumurtayı çantandan Kullan.", { LayoutOrder = 2, TextColor3 = C.soluk })
			end
		end
		lis.CanvasPosition = kay
	end
	;(yenile :: any)()
end

-- ══ konuşma ve dükkân ══
local HIZ: { [string]: { string } } = { dukkan = { "Alışveriş yap", "ana" }, ors = { "Örste güçlendir", "yan" }, sifa = { "Beni iyileştir", "yesil" }, harita = { "Haritayı aç", "yan" }, kazan = { "Kazanı kullan", "yan" } }
PAN.konus = function(key: string)
	local n = I.koylu[key]
	basY.Text = n.name
	local say = n.say[math.random(1, #n.say)]
	local ust = y("Frame", { Size = U2(1, 0, 0, 52), Parent = ic })
	K.yaz({ Size = U2(1, 0, 0, 18), Font = K.f.orta, TextSize = 13, TextColor3 = C.cizgi, Text = n.title, Parent = ust })
	K.yaz({ Position = U2(0, 0, 0, 18), Size = U2(1, 0, 0, 34), TextSize = 15, TextWrapped = true, TextYAlignment = TV.Top, Text = `“{say}”`, Parent = ust })
	local sag = K.yatay({ AnchorPoint = V2(1, 0), Position = U2(1, 0, 0, 58), Size = U2(0, 178, 1, -58), Parent = ic }, 7, nil, true)
	for i, h in n.hizmet or {} do
		K.dugme(HIZ[h][1], { Size = U2(1, 0, 0, 46), LayoutOrder = i, Parent = sag }, function()
			if h == "dukkan" then
				P.ac("dukkan", key)
			elseif h == "ors" then
				P.ac("guclendir")
			elseif h == "sifa" then
				I.iste("sifa", key)
				P.kapat()
			elseif h == "harita" then
				P.ac("harita")
			else
				P.ac("uretim", "cauldron")
			end
		end, HIZ[h][2])
	end
	K.dugme("Hoşça kal", { Size = U2(1, 0, 0, 44), LayoutOrder = 9, Parent = sag }, P.kapat, "yan")
	local lis = K.liste({ Position = U2(0, 0, 0, 58), Size = U2(1, -188, 1, -58), Parent = ic }, 8)
	yenile = function()
		K.temizle(lis)
		local c = I.c
		local m = 0
		local function kart(g: any, s: any)
			m += 1
			local f = K.kutu({ Size = U2(1, 0, 0, 0), AutomaticSize = OTO.Y, LayoutOrder = if s and s.s == 1 then m else m + 100, Parent = lis }, 0.4)
			K.cizgi(f, if s and s.s == 1 then C.yesil elseif g.main then C.cizgi else C.altin, 1.4, 0.3)
			y("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = f })
			K.ic(f, 12, 9)
			metin(f, g.name, { LayoutOrder = 1, Font = K.f.kalin, TextSize = 16, TextColor3 = C.altin })
			metin(f, if s and s.s == 1 then g.done else g.text, { LayoutOrder = 2 })
			if not s or s.s == 0 then
				hedefler(f, g, s, 3)
			end
			odul(f, g, 20)
			if not s then
				K.dugme("Kabul et", { Size = U2(0, 170, 0, 42), LayoutOrder = 21, Parent = f }, function()
					I.iste("gorevAl", g.id)
				end)
			elseif s.s == 1 then
				K.dugme("Ödülü al", { Size = U2(0, 170, 0, 42), LayoutOrder = 21, Parent = f }, function()
					I.iste("gorevTeslim", g.id)
				end, "yesil")
			else
				local yr = nil
				for _, h in g.goal do
					if h.t == "savun" or h.t == "yaris" then
						yr = h
					end
				end
				if yr then
					K.dugme(if yr.t == "yaris" then "Yarışı başlat" else "Yeniden başlat", { Size = U2(0, 190, 0, 42), LayoutOrder = 21, Parent = f }, function()
						I.iste("yeniden", g.id)
						P.kapat()
					end)
				end
			end
		end
		for _, g in I.Gorevler do
			if g.npc == key then
				local s = c.quests[g.id]
				if s and s.s < 2 or not s and I.K.gorevAcik(c, g) then
					kart(g, s)
				end
			end
		end
		if m == 0 then
			local son: any = nil
			for _, g in I.Gorevler do
				if g.npc == key and not c.quests[g.id] and c.lv < (g.lv or 1) then
					son = son or g
				end
			end
			metin(lis, if son then `{n.name} seninle seviye {son.lv} olunca bir iş konuşmak istiyor.` else `{n.name} için şimdilik yapılacak bir iş yok.`, { TextColor3 = C.soluk })
		end
	end
	;(yenile :: any)()
end
I.uzerine("konus", function(k)
	P.ac("konus", k)
end)
PAN.dukkan = function(key: string)
	basY.Text = I.koylu[key].name .. " · Dükkân"
	local sek = "al"
	K.sekmeler(ic, { { "al", "Satın al" }, { "sat", "Sat" } }, sek, function(k)
		sek = k
		if yenile then
			yenile()
		end
	end)
	local lis = K.liste({ Position = U2(0, 0, 0, 46), Size = U2(1, 0, 1, -46), Parent = ic }, 0, { U2(0.5, -8, 0, 54), U2(0, 8, 0, 7) })
	yenile = function()
		local kay = lis.CanvasPosition
		K.temizle(lis)
		local function satir(k: string, ek: string, fiyat: number, n: number, dg: { { any } })
			local f = K.kutu({ LayoutOrder = n, Parent = lis }, 0.4)
			K.cizgi(f, K.nadir(k), 1.3, 0.5)
			K.esya(k, { Position = U2(0, 5, 0, 5), Size = U2(0, 44, 0, 44), Parent = f })
			K.yaz({ Position = U2(0, 54, 0, 6), Size = U2(1, -58 - #dg * 60, 0, 22), Font = K.f.orta, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = K.nadir(k), Text = I.Esyalar[k].name .. ek, Parent = f })
			K.simge("para", { Position = U2(0, 53, 0, 29), Size = U2(0, 19, 0, 19), Parent = f })
			K.yaz({ Position = U2(0, 75, 0, 28), Size = U2(0, 80, 0, 20), Font = K.f.kalin, TextSize = 14, TextColor3 = C.altin, Text = tostring(fiyat), Parent = f })
			for i, q in dg do
				K.dugme(q[1], { AnchorPoint = V2(1, 0.5), Position = U2(1, -6 - (#dg - i) * 58, 0.5, 0), Size = U2(0, 54, 0, 42), Parent = f }, q[2], q[3])
			end
		end
		if sek == "al" then
			for i, q in I.Tarifler.Dukkan[key] do
				local ok = I.c.coin >= q[2]
				satir(q[1], "", q[2], i, { { "Al", function()
					I.iste("al", key, i, 1)
				end, if ok then "ana" else "yan" }, { "×10", function()
					I.iste("al", key, i, 10)
				end, "yan" } })
			end
		else
			for i, s in I.c.inv do
				if s and s.k ~= "call_zeval" then
					local e = I.Esyalar[s.k]
					local fy = math.max(1, math.floor((e.price or 1) * 0.45 * (1 + 0.15 * (s.u or 0))))
					satir(s.k, if s.n > 1 then ` ×{s.n}` elseif s.u and s.u > 0 then ` +{s.u}` else "", fy, i, if s.n > 1 then { { "Sat", function()
						I.iste("sat", key, i, false)
					end, "ana" }, { "Hepsi", function()
						I.iste("sat", key, i, true)
					end, "yan" } } else { { "Sat", function()
						I.iste("sat", key, i, false)
					end, "ana" } })
				end
			end
		end
		lis.CanvasPosition = kay
	end
	;(yenile :: any)()
end

-- ══ harita ══
PAN.harita = function()
	Harita.panel(ic, V2(cer.Size.X.Offset - 24, cer.Size.Y.Offset - 60))
	yenile = nil
end

-- ══ menü: ayarlar, nasıl oynanır, en iyiler ══
local mSek = "ayar"
local YARDIM = {
	{ "Hayatta kal", "Ağaca, kayaya ve toprağa vurarak malzeme topla. Üretim panelinden önce Usta Tezgâhı kur; tezgâh, ocak, örs ve kazanın yanında yeni tarifler açılır." },
	{ "Vuruş", "Turuncu kılıç düğmesine (bilgisayarda sol tık) basılı tut. Üçüncü vuruş en güçlüsüdür. Yayda basılı tutup bırak, büyü asası kendiliğinden hedefe gider." },
	{ "Savunma", "Kızıl halkalar darbenin nereye ineceğini gösterir. Yuvarlanırken hasar almazsın. Kalkanı tam darbe anında kaldırırsan karşılık verirsin." },
	{ "Hedef kilidi", "Nişan düğmesi en yakın düşmana kilitler; vuruşların ve yeteneklerin ona gider." },
	{ "Yapı kurmak", "Kısayoldan bir blok seç, yere ya da başka bloğa bakarak yerleştir. Kendi bloğuna alet ile vurunca geri alırsın. Köylerin ve arenaların içinde yapı kurulamaz." },
	{ "Gece ve ay", "Güneş batınca Çürükler uyanır. Her gece başka yüzlü bir ay doğar; güçlendiğinde üstüne inebilir. Yatakta uyursan sabah olur." },
	{ "Devler", "Haritadaki arenalara git, sunağa çağırma taşını koy. Taşlar örste yapılır ya da görevle kazanılır." },
	{ "Yolculuk", "Ejder Ekspresi altı istasyonu dolaşır, durduğunda bin. Rüzgâr halkaları seni gökadalara taşır. Ev Tılsımı ocağa döndürür." },
}
PAN.menu = function()
	local sekL = { { "ayar", "Ayarlar" }, { "yardim", "Nasıl oynanır" }, { "eniyi", "En iyiler" } }
	if I.eglence then
		table.insert(sekL, 1, { "eglence", "Eğlence" })
	end
	K.sekmeler(ic, sekL, mSek, function(k)
		mSek = k
		K.temizle(ic:FindFirstChild("Alan") :: Instance)
		P.menuCiz()
	end)
	y("Frame", { Name = "Alan", Position = U2(0, 0, 0, 46), Size = U2(1, 0, 1, -46), Parent = ic })
	P.menuCiz()
	yenile = nil
end
local function surgu(ust: Instance, ad: string, k: string, v0: number, a: number, b: number, n: number)
	local f = K.kutu({ Size = U2(1, 0, 0, 46), LayoutOrder = n, Parent = ust })
	K.yaz({ Position = U2(0, 12, 0, 0), Size = U2(0.4, 0, 1, 0), Font = K.f.orta, TextSize = 14, Text = ad, Parent = f })
	local s = y("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = V2(1, 0.5), Position = U2(1, -64, 0.5, 0), Size = U2(0.5, -30, 0, 44), Parent = f })
	local yol = y("Frame", { AnchorPoint = V2(0, 0.5), Position = FS(0, 0.5), Size = U2(1, 0, 0, 8), BackgroundColor3 = C.koyu, BackgroundTransparency = 0, Parent = s })
	K.kose(yol, 4)
	local d = y("Frame", { Size = FS(0.5, 1), BackgroundColor3 = C.kor, BackgroundTransparency = 0, Parent = yol })
	K.kose(d, 4)
	local t = y("Frame", { AnchorPoint = V2(0.5, 0.5), Position = FS(1, 0.5), Size = U2(0, 22, 0, 22), BackgroundColor3 = C.altin, BackgroundTransparency = 0, Parent = d })
	y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = t })
	local l = K.yaz({ AnchorPoint = V2(1, 0), Position = U2(1, -10, 0, 0), Size = U2(0, 48, 1, 0), Font = K.f.orta, TextSize = 14, TextXAlignment = TA.Right, Parent = f })
	local function yaz(v: number)
		d.Size = FS((v - a) / (b - a), 1)
		l.Text = if b > 10 then tostring(math.floor(v)) else `%{math.floor(v * 100 + 0.5)}`
	end
	yaz(I.ayar(k, v0))
	local tutu = false
	local son = 0
	local function ayarla(px: number, bitti: boolean)
		local o = math.clamp((px - s.AbsolutePosition.X) / math.max(1, s.AbsoluteSize.X), 0, 1)
		local v = a + (b - a) * o
		v = if b > 10 then math.floor(v) else math.floor(v * 20 + 0.5) / 20
		yaz(v)
		if bitti then
			I.ayarla(k, v)
		elseif os.clock() - son > 0.1 and I.c then
			son = os.clock()
			I.c.ayar[k] = v
			I.yay("ayar", k, v)
		end
	end
	s.InputBegan:Connect(function(g)
		if g.UserInputType == Enum.UserInputType.MouseButton1 or g.UserInputType == Enum.UserInputType.Touch then
			tutu = true
			ayarla(g.Position.X, false)
			local c1, c2
			c1 = UIS.InputChanged:Connect(function(q)
				if tutu and (q == g or q.UserInputType == Enum.UserInputType.MouseMovement) then
					ayarla(q.Position.X, false)
				end
			end)
			c2 = UIS.InputEnded:Connect(function(q)
				if q == g or q.UserInputType == Enum.UserInputType.MouseButton1 then
					tutu = false
					ayarla(q.Position.X, true)
					c1:Disconnect()
					c2:Disconnect()
				end
			end)
		end
	end)
end
local function anahtar(ust: Instance, ad: string, k: string, v0: boolean, n: number)
	local f = K.kutu({ Size = U2(1, 0, 0, 46), LayoutOrder = n, Parent = ust })
	K.yaz({ Position = U2(0, 12, 0, 0), Size = U2(1, -100, 1, 0), Font = K.f.orta, TextSize = 14, TextWrapped = true, Text = ad, Parent = f })
	local d: TextButton
	d = K.dugme(if I.ayar(k, v0) then "Açık" else "Kapalı", { AnchorPoint = V2(1, 0.5), Position = U2(1, -8, 0.5, 0), Size = U2(0, 76, 0, 38), Parent = f }, function()
		I.ayarla(k, not I.ayar(k, v0))
		K.dugmeYazi(d, if I.ayar(k, v0) then "Açık" else "Kapalı")
	end, "yan")
end
local EGL: { any } = {
	{ "Zaman", "zaman", { { "Sabah", 0.05 }, { "Öğle", 0.3 }, { "Akşam", 0.6 }, { "Gece", 0.75 }, { "Şafak", 0.95 } } },
	{ "Hava", "hava", { { "Doğal", "" }, { "Açık", "clear" }, { "Yağmur", "rain" }, { "Kar", "snow" }, { "Kum", "sand" }, { "Fırtına", "storm" }, { "Spor", "spore" }, { "Kül", "ash" } } },
	{ "Afet", "afet", { { "Kapat", "" }, { "Hortum", "hortum" }, { "Kum Hortumu", "kumhortum" }, { "Deprem", "deprem" }, { "Göktaşı", "goktasi" }, { "Yıldırım", "simsek" }, { "Tipi", "tipi" }, { "Dolu", "dolu" } } },
}
function P.menuCiz()
	local alan = ic:FindFirstChild("Alan")
	if not alan then
		return
	end
	local lis = K.liste({ Size = FS(1, 1), Parent = alan }, 7)
	if mSek == "ayar" then
		surgu(lis, "Müzik", "muzik", 0.6, 0, 1, 1)
		surgu(lis, "Sesler", "ses", 0.9, 0, 1, 2)
		surgu(lis, "Efekt yoğunluğu", "efekt", 1, 0.2, 1, 3)
		surgu(lis, "Kamera açısı", "fov", 70, 60, 90, 4)
		surgu(lis, "Ekran sarsıntısı", "sarsinti", 1, 0, 1, 5)
		surgu(lis, "Yazı ve düğme boyu", "olcek", 1, 0.8, 1.2, 6)
		anahtar(lis, "Hasar sayıları", "sayilar", true, 7)
		anahtar(lis, "Görev izleyici ve yön işareti", "izle", true, 8)
		anahtar(lis, "Kilitliyken kamera hedefi izlesin", "kilitkamera", true, 9)
		anahtar(lis, "Zırhı gizle (kendi görünümüm)", "zirhGizle", false, 10)
		local f = K.yatay({ Size = U2(1, 0, 0, 46), LayoutOrder = 11, Parent = lis }, 8)
		K.dugme("Takıldım, ocağa dön", { Size = U2(0, 220, 0, 44), Parent = f }, function()
			I.iste("sikis")
			P.kapat()
		end, "kirmizi")
	elseif mSek == "yardim" then
		for i, q in YARDIM do
			local f = K.kutu({ Size = U2(1, 0, 0, 0), AutomaticSize = OTO.Y, LayoutOrder = i, Parent = lis })
			y("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = f })
			K.ic(f, 12, 8)
			metin(f, q[1], { LayoutOrder = 1, Font = K.f.orta, TextSize = 15, TextColor3 = C.altin })
			metin(f, q[2], { LayoutOrder = 2, TextSize = 14 })
		end
		if K.tuslu() then
			metin(lis, "Tuşlar: Sol tık vur · F kalkan · Q yuvarlan · Shift koş · T kilit · Z X C V yetenek · 1–8 kısayol · R bloğu çevir · H can iksiri · B çanta · U üretim · J görev · K karakter · M harita · P menü · E etkileşim", { LayoutOrder = 50, TextColor3 = C.soluk, TextSize = 13 })
		end
	elseif mSek == "eniyi" then
		local t = metin(lis, "Yükleniyor…", { TextColor3 = C.soluk })
		task.spawn(function()
			local v = I.sor("enIyiler")
			if not t.Parent then
				return
			end
			local bos = true
			for _, q in { { "seviye", "En yüksek seviye", "Sv " }, { "dev", "En çok dev avlayan", "" }, { "ay", "En çok ay deviren", "" } } do
				local l = type(v) == "table" and v[q[1]]
				if l and #l > 0 then
					bos = false
					local n = if q[1] == "seviye" then 100 elseif q[1] == "dev" then 200 else 300
					metin(lis, q[2], { LayoutOrder = n, Font = K.f.orta, TextSize = 15, TextColor3 = C.altin })
					for i, o in l do
						local f = K.kutu({ Size = U2(1, 0, 0, 34), LayoutOrder = n + i, Parent = lis })
						K.yaz({ Position = U2(0, 12, 0, 0), Size = U2(0, 34, 1, 0), Font = K.f.kalin, TextSize = 15, TextColor3 = if i < 4 then C.altin else C.soluk, Text = `{i}.`, Parent = f })
						K.yaz({ Position = U2(0, 48, 0, 0), Size = U2(1, -150, 1, 0), Font = K.f.orta, TextSize = 14, Text = o.ad, Parent = f })
						K.yaz({ Size = U2(1, -12, 1, 0), Font = K.f.kalin, TextSize = 14, TextXAlignment = TA.Right, Text = q[3] .. tostring(o.n), Parent = f })
					end
				end
			end
			if bos then
				t.Text = "Sıralama henüz boş. İlk sen ol!"
			else
				t:Destroy()
			end
		end)
	else
		local n = 0
		local function sat(ad: string, l: { { any } }, f: (any) -> ())
			n += 1
			metin(lis, ad, { LayoutOrder = n * 2, Font = K.f.orta, TextSize = 14, TextColor3 = C.altin })
			local g = y("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = OTO.Y, LayoutOrder = n * 2 + 1, Parent = lis })
			y("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = g })
			for i, q in l do
				K.dugme(q[1], { Size = U2(0, 104, 0, 42), LayoutOrder = i, Parent = g }, function()
					f(q[2])
				end, "yan")
			end
		end
		sat("Güçler", { { "Ölümsüzlük", "tanri" }, { "Uçuş", "ucus" } }, function(v)
			I.iste("eglence", v, nil)
		end)
		sat("Seviye", { { "1", 1 }, { "10", 10 }, { "20", 20 }, { "30", 30 } }, function(v)
			I.iste("eglence", "seviye", v)
		end)
		for _, e in EGL do
			sat(e[1], e[3], function(v)
				I.iste("eglence", e[2], v)
			end)
		end
		local a = { { "Doğal", 0 } }
		for i, q in I.Aylar do
			table.insert(a, { q.ad, i })
		end
		sat("Gecenin ayı", a, function(v)
			I.iste("eglence", "ay", v)
		end)
		local d = {}
		for k, v in I.Devler do
			if type(v) == "table" and v.name then
				table.insert(d, { v.name, k })
			end
		end
		sat("Dev çağır", d, function(v)
			I.iste("eglence", "dev", v)
			P.kapat()
		end)
		local s = { { "Gökadalar", "gokada" } }
		for _, q in I.D.yerler do
			table.insert(s, { q.ad, q.key })
		end
		sat("Işınlan", s, function(v)
			I.iste("eglence", "isinla", v)
			P.kapat()
		end)
		local es = {}
		for k, v in I.Esyalar do
			if v.type ~= "block" then
				table.insert(es, { v.name, k })
			end
		end
		table.sort(es, function(p, q)
			return p[1] < q[1]
		end)
		sat("Eşya al", es, function(v)
			I.iste("eglence", "esya", v)
		end)
	end
end

I.uzerine("sandik", function()
	P.ac("sandik")
end)
I.uzerine("panelsunucu", function(ad, ek)
	P.ac(ad, ek)
end)
bosluk, kapat, Ses = bosluk, kapat, Ses
return P
