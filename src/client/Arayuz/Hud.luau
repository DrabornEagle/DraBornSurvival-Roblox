--!strict
-- Oyun ekranı: canlar, kısayollar, dokunmatik düğmeler, dev çubuğu, görev izleyici, bildirimler, ölüm ekranı
local I = require(script.Parent.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local K = require(script.Parent:WaitForChild("Kit") :: ModuleScript) :: any
local Ktr = require(script.Parent.Parent:WaitForChild("Kontrol") :: ModuleScript) :: any
local Ses = require(script.Parent.Parent:WaitForChild("Ses") :: ModuleScript) :: any
local TS = game:GetService("TweenService")
local Run = game:GetService("RunService")
local GS = game:GetService("GuiService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local y, C, R = K.y, K.renk, K.R
local U2, V2 = UDim2.new, Vector2.new
local FS = UDim2.fromScale
local TA, TV = Enum.TextXAlignment, Enum.TextYAlignment
local H = {}
local ekran, kok = K.ekran("Oyun", 5)
ekran.Enabled = false
H.ekran, H.kok = ekran, kok
local function tw(o: Instance, s: number, t: { [string]: any }, st: Enum.EasingStyle?): Tween
	local q = TS:Create(o, TweenInfo.new(s, st or Enum.EasingStyle.Quad), t)
	q:Play()
	return q
end

-- ══ sol üst: canlar ══
local sol = y("Frame", { Name = "Canlar", Size = U2(0, 236, 0, 64), Position = U2(0, 8, 0, 6), Parent = kok })
local yuz = y("TextButton", { Text = "", AutoButtonColor = false, Size = U2(0, 56, 0, 56), Position = U2(0, 2, 0, 2), BackgroundColor3 = C.zemin2, BackgroundTransparency = 0.1, Parent = sol })
y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = yuz })
K.cizgi(yuz, C.cizgi, 2)
local resim = y("ImageLabel", { Size = FS(1, 1), Parent = yuz })
y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = resim })
task.spawn(function()
	local ok, u = pcall(function()
		return Players:GetUserThumbnailAsync(math.max(1, I.oyuncu.UserId), Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok then
		resim.Image = u
	end
end)
local svK = y("Frame", { AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, 6), Size = U2(0, 34, 0, 18), BackgroundColor3 = C.kor, BackgroundTransparency = 0, Parent = yuz })
K.kose(svK, 8)
local sv = K.yaz({ Size = FS(1, 1), Font = K.f.kalin, TextSize = 13, TextXAlignment = TA.Center, Text = "1", Parent = svK })
local canF, canA = K.cubuk({ Size = U2(0, 164, 0, 17), Position = U2(0, 66, 0, 3), Parent = sol }, C.can, true)
local _, ozA = K.cubuk({ Size = U2(0, 144, 0, 13), Position = U2(0, 66, 0, 23), Parent = sol }, C.oz, true)
local nefesF, nefesA = K.cubuk({ Size = U2(0, 124, 0, 9), Position = U2(0, 66, 0, 39), Parent = sol }, C.nefes)
local xpF, xpA = K.cubuk({ Size = U2(0, 124, 0, 5), Position = U2(0, 66, 0, 52), Parent = sol }, C.altin)
xpF.BackgroundTransparency = 0.45
-- tokluk ve sıcaklık
local function minik(x: number, emoji: string): (Frame, Frame, TextLabel)
	local f = y("Frame", { Size = U2(0, 20, 0, 20), Position = U2(0, x, 0, 38), BackgroundColor3 = C.koyu, BackgroundTransparency = 0.35, ClipsDescendants = true, Parent = sol })
	K.kose(f, 6)
	local d = y("Frame", { AnchorPoint = V2(0, 1), Position = FS(0, 1), Size = FS(1, 1), BackgroundColor3 = C.tok, BackgroundTransparency = 0.25, Parent = f })
	local l = K.yaz({ Size = FS(1, 1), Text = emoji, TextSize = 12, TextXAlignment = TA.Center, Parent = f })
	return f, d, l
end
local tokF, tokD = minik(196, "🍗")
local isiF, isiD, isiL = minik(220, "🔥")
-- etkiler
local etkiler = K.yatay({ Size = U2(0, 260, 0, 24), Position = U2(0, 8, 0, 74), Parent = kok }, 5)
local etkiO: { [string]: any } = {}

-- ══ üst orta: gün, yer, dev ══
local hap = y("Frame", { Name = "Hap", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 8), Size = U2(0, 196, 0, 38), BackgroundColor3 = C.zemin, BackgroundTransparency = 0.35, Parent = kok })
K.kose(hap, 12)
K.cizgi(hap, C.cizgi, 1.2, 0.55)
local gokS = K.yaz({ Size = U2(0, 32, 1, 0), Position = U2(0, 5, 0, 0), TextSize = 20, TextXAlignment = TA.Center, Text = "☀️", Parent = hap })
local yerY = K.yaz({ Size = U2(1, -46, 0, 18), Position = U2(0, 40, 0, 3), Font = K.f.orta, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, Parent = hap })
local gunY = K.yaz({ Size = U2(1, -46, 0, 14), Position = U2(0, 40, 0, 20), TextSize = 12, TextColor3 = C.soluk, Parent = hap })
local dev = y("Frame", { Name = "Dev", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 52), Size = U2(0, 340, 0, 46), Visible = false, Parent = kok })
local devAd = K.yaz({ Size = U2(1, 0, 0, 20), Font = K.f.kalin, TextSize = 17, TextXAlignment = TA.Center, RichText = true, Parent = dev })
K.golge(devAd, 1.8)
local devF, devA = K.cubuk({ Size = U2(1, 0, 0, 16), Position = U2(0, 0, 0, 22), Parent = dev }, R("#e8402f"), true)
K.cizgi(devF, C.altin, 1.4, 0.25)
local devP: BasePart? = nil

-- ══ sağ üst: düğmeler (harita yeri Harita modülünde) ══
local ust = K.yatay({ Name = "Dugmeler", AnchorPoint = V2(1, 0), Size = U2(0, 250, 0, 46), Position = U2(1, -116, 0, 6), Parent = kok }, 6, Enum.HorizontalAlignment.Right)
local UST = { { "canta", "canta", "B" }, { "uretim", "uretim", "U" }, { "gorev", "gorev", "J" }, { "karakter", "karakter", "K" }, { "menu", "menu", "P" } }
local rozet: { [string]: Frame } = {}
for i, q in UST do
	local d = K.yuvarlak(q[2], 44, { LayoutOrder = i, Parent = ust }, function()
		I.yay("panelac", q[1])
	end)
	local n = y("Frame", { AnchorPoint = V2(1, 0), Position = U2(1, 1, 0, -1), Size = U2(0, 13, 0, 13), BackgroundColor3 = C.kirmizi, BackgroundTransparency = 0, Visible = false, Parent = d })
	y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = n })
	K.cizgi(n, Color3.new(1, 1, 1), 1.4)
	rozet[q[1]] = n
end

-- ══ görev izleyici ══
local gorev = y("TextButton", { Name = "Gorev", Text = "", AutoButtonColor = false, Size = U2(0, 226, 0, 58), AutomaticSize = Enum.AutomaticSize.Y, Position = U2(0, 8, 0, 102), BackgroundColor3 = C.koyu, BackgroundTransparency = 0.55, Visible = false, Parent = kok })
K.kose(gorev, 9)
y("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = gorev })
K.ic(gorev, 9, 6, 8, 7)
local gBas = K.yaz({ Size = U2(1, 0, 0, 18), LayoutOrder = 0, Font = K.f.orta, TextSize = 14, TextColor3 = C.altin, TextTruncate = Enum.TextTruncate.AtEnd, Parent = gorev })
gorev.Activated:Connect(function()
	I.yay("panelac", "gorev")
end)
local gSat: { TextLabel } = {}
local function izlenen(): any
	local c = I.c
	if not c then
		return nil
	end
	local ilk, ana = nil, nil
	for _, g in I.Gorevler do
		local s = c.quests[g.id]
		if s and s.s < 2 then
			if c.track == g.id then
				return g
			end
			if g.main and not ana then
				ana = g
			end
			ilk = ilk or g
		end
	end
	if ana or ilk then
		return ana or ilk
	end
	-- görev yoksa sıradaki ana görevin sahibine yönlendir
	for _, g in I.Gorevler do
		if g.main and not c.quests[g.id] and I.K.gorevAcik(c, g) then
			return g
		end
	end
	return nil
end
H.izlenen = izlenen
local function gorevYaz()
	local g = izlenen()
	gorev.Visible = g ~= nil and I.ayar("izle", true) ~= false
	if not g then
		return
	end
	gBas.Text = g.name
	local s = I.c.quests[g.id]
	local l = {}
	local ad = I.koylu[g.npc].name
	if not s then
		l = { { `{ad} ile konuş`, false } }
	elseif s.s == 1 then
		l = { { `Ödül için {ad} seni bekliyor`, true } }
	else
		for i, h in g.goal do
			table.insert(l, { `{h.label or ""}  {math.min(s.p[i], h.n)}/{h.n}`, s.p[i] >= h.n })
		end
	end
	for i = 1, math.max(#l, #gSat) do
		local t = gSat[i]
		if not t then
			t = K.yaz({ Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, TextSize = 13, TextWrapped = true, Parent = gorev })
			gSat[i] = t
		end
		t.Visible = l[i] ~= nil
		if l[i] then
			t.Text = (if l[i][2] then "✓ " else "• ") .. l[i][1]
			t.TextColor3 = if l[i][2] then C.yesil else C.yazi
		end
	end
end
I.uzerine("ayar", gorevYaz)

-- ══ kısayol çubuğu ══
local alt = y("Frame", { Name = "Alt", AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -8), Size = U2(0, 384, 0, 46), Parent = kok })
local goz: { any } = {}
for i = 1, 8 do
	local b = y("TextButton", { Text = "", AutoButtonColor = false, Size = U2(0, 45, 0, 45), Position = U2(0, (i - 1) * 48.4, 0, 0), BackgroundColor3 = C.zemin, BackgroundTransparency = 0.3, Parent = alt })
	K.kose(b, 9)
	local ci = K.cizgi(b, C.cizgi, 1.4, 0.6)
	local ic = y("Frame", { Name = "Ic", Size = U2(1, -8, 1, -8), Position = U2(0, 4, 0, 4), Parent = b })
	local n = K.yaz({ AnchorPoint = V2(1, 1), Position = U2(1, -3, 1, -1), Size = U2(1, 0, 0, 15), Font = K.f.kalin, TextSize = 13, TextXAlignment = TA.Right, ZIndex = 3, Parent = b })
	K.golge(n, 1.4)
	local no = K.yaz({ Position = U2(0, 4, 0, 1), Size = U2(0, 14, 0, 13), Font = K.f.orta, TextSize = 12, TextColor3 = C.soluk, Text = tostring(i), ZIndex = 3, Visible = false, Parent = b })
	b.Activated:Connect(function()
		if I.c and I.c.hot == i and Ktr.eylem() == "kullan" then
			Ktr.basla()
			Ktr.birak()
		else
			Ktr.sec(i)
		end
	end)
	goz[i] = { b = b, ci = ci, ic = ic, n = n, no = no, k = nil, s = y("UIScale", { Parent = b }) }
end
local elAd = K.yaz({ AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 0, -6), Size = U2(1, 0, 0, 20), Font = K.f.orta, TextSize = 15, TextXAlignment = TA.Center, TextTransparency = 1, Parent = alt })
local elCiz = y("UIStroke", { Thickness = 1.5, Transparency = 1, Parent = elAd })
local function adGoster()
	local s = I.eldeki()
	if s then
		elAd.Text = I.Esyalar[s.k].name .. (if s.u and s.u > 0 then " +" .. s.u else "")
		elAd.TextColor3 = K.nadir(s.k)
		elAd.TextTransparency, elCiz.Transparency = 0, 0.2
		task.delay(1.2, function()
			tw(elAd, 0.5, { TextTransparency = 1 })
			tw(elCiz, 0.5, { Transparency = 1 })
		end)
	end
end
local ana: any = nil
local function ciz()
	local c = I.c
	if not c then
		return
	end
	for i, q in goz do
		local s = c.inv[i]
		local k = s and s.k or nil
		if q.k ~= k then
			q.k = k
			K.temizle(q.ic)
			if k then
				K.esya(k, { Size = FS(1, 1), Parent = q.ic })
			end
		end
		q.n.Text = if s and s.n > 1 then tostring(s.n) elseif s and s.u and s.u > 0 then "+" .. s.u else ""
		local v = c.hot == i
		q.ci.Color, q.ci.Transparency, q.ci.Thickness = if v then C.altin elseif s then K.nadir(s.k) else C.cizgi, if v then 0 elseif s then 0.35 else 0.7, if v then 2.6 else 1.4
		q.b.BackgroundTransparency = if v then 0.1 else 0.35
		q.b.BackgroundColor3 = if v then C.zemin3 else C.zemin
		tw(q.s, 0.12, { Scale = if v then 1.08 else 1 })
	end
	if ana then
		ana()
	end
end
I.uzerine("sec", function()
	ciz()
	adGoster()
end)

-- ══ yetenekler ══
local yet: { any } = {}
local yetF = y("Frame", { Name = "Yetenekler", Size = FS(1, 1), Parent = kok })
for i = 1, 4 do
	local b = y("TextButton", { Text = "", AutoButtonColor = false, Size = U2(0, 48, 0, 48), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = C.koyu, BackgroundTransparency = 0.2, Parent = yetF })
	y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = b })
	local ci = K.cizgi(b, C.cizgi, 2, 0.1)
	local ic = y("Frame", { Name = "Ic", Size = FS(1, 1), Parent = b })
	local ko = y("Frame", { Name = "Koyu", Size = FS(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, Visible = false, ZIndex = 3, Parent = b })
	y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = ko })
	local sn = K.yaz({ Size = FS(1, 1), Font = K.f.kalin, TextSize = 17, TextXAlignment = TA.Center, ZIndex = 4, Parent = b })
	K.golge(sn, 1.6)
	local tus = K.yaz({ AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, 7), Size = U2(0, 20, 0, 15), Font = K.f.kalin, TextSize = 12, TextXAlignment = TA.Center, BackgroundColor3 = C.koyu, BackgroundTransparency = 0.15, Text = ({ "Z", "X", "C", "V" })[i], ZIndex = 5, Visible = false, Parent = b })
	K.kose(tus, 5)
	K.basili(b, function()
		Ktr.yetenek(i)
	end, true)
	yet[i] = { b = b, ci = ci, ic = ic, ko = ko, sn = sn, tus = tus, k = nil }
end
local function yetCiz()
	local c = I.c
	if not c then
		return
	end
	local sn = I.Siniflar.Harita[c.cls]
	for i, q in yet do
		local sk = sn.skills[i]
		if q.k ~= sk.key then
			q.k = sk.key
			K.temizle(q.ic)
			local g = K.yetenek(sk, { Size = FS(1, 1), Parent = q.ic })
			y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = g })
			q.ci.Color = R(sk.col)
		end
		q.kilitli = c.lv < sk.lv
		q.sk = sk
	end
end

-- ══ dokunmatik düğmeler ══
local dok = y("Frame", { Name = "Dokunma", Size = FS(1, 1), Visible = false, Parent = kok })
local function tut(simge: string, cap: number, bas: () -> (), bir: (() -> ())?): TextButton
	local b = K.yuvarlak(simge, cap, { AnchorPoint = V2(0.5, 0.5), Active = true, Parent = dok })
	local s = y("UIScale", { Parent = b })
	local g: InputObject? = nil
	b.InputBegan:Connect(function(q)
		if (q.UserInputType == Enum.UserInputType.Touch or q.UserInputType == Enum.UserInputType.MouseButton1) and not g then
			g = q
			tw(s, 0.06, { Scale = 0.9 })
			bas()
		end
	end)
	UIS.InputEnded:Connect(function(q)
		if g and q == (g :: any) then
			g = nil
			tw(s, 0.12, { Scale = 1 })
			if bir then
				bir()
			end
		end
	end)
	return b
end
local dVur = tut("saldir", 74, Ktr.basla, Ktr.birak)
dVur.BackgroundColor3 = R("#7a2a1c")
local dKac = tut("yuvarlan", 50, Ktr.kac)
local dBlok = tut("kalkan", 50, function()
	Ktr.blok(true)
end, function()
	Ktr.blok(false)
end)
local dKilit = tut("kilit", 46, Ktr.kilitle)
local dKos = tut("zipla", 46, function()
	Ktr.kos()
end)
local dIks = tut("iksir", 46, Ktr.iksir)
local iksN = K.yaz({ AnchorPoint = V2(1, 1), Position = U2(1, 2, 1, 2), Size = U2(0, 26, 0, 16), Font = K.f.kalin, TextSize = 13, TextXAlignment = TA.Right, ZIndex = 4, Parent = dIks })
K.golge(iksN, 1.5)
local dDon = tut("kamera", 46, Ktr.dondur)
local dYuk = tut("yuksel", 50, function()
	Ktr.yuksel = true
end, function()
	Ktr.yuksel = false
end)
local dAlc = tut("alcal", 50, function()
	Ktr.alcal = true
end, function()
	Ktr.alcal = false
end)
local inB = K.dugme("Trenden in", { AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -66), Size = U2(0, 150, 0, 44), Visible = false, Parent = kok }, function()
	I.iste("in_")
end)
local SIMGE = { vur = "saldir", koy = "koy", kullan = "kullan", ger = "saldir" }
local sonS = "saldir"
ana = function()
	local a = Ktr.eylem()
	local _, e = I.eldeki()
	local s = SIMGE[a]
	if e then
		if e.type == "food" then
			s = "yemek"
		elseif e.type == "potion" then
			s = "iksir"
		elseif e.type == "throw" then
			s = "bomba"
		end
	end
	if s ~= sonS then
		sonS = s
		local o = dVur:FindFirstChild("Simge")
		if o then
			o:Destroy()
		end
		K.simge(s, { Name = "Simge", AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = FS(0.66, 0.66), Parent = dVur })
	end
	dDon.Visible = a == "koy"
	local n = 0
	for _, q in I.c.inv do
		if q and q.k == "p_heal" then
			n += q.n
		end
	end
	iksN.Text = tostring(n)
	dIks.BackgroundTransparency = if n > 0 then 0.28 else 0.6
end
I.uzerine("kosu", function(v)
	dKos.BackgroundColor3 = if v then R("#b8571c") else C.zemin
end)
I.uzerine("kilit", function(v)
	dKilit.BackgroundColor3 = if v then R("#a8322a") else C.zemin
end)

-- ══ yerleşim ══
local function yerles()
	local s = K.olcek()
	local b = K.boy()
	local tb = GS.TopbarInset
	local tok_ = I.dokunmatik()
	-- Roblox'un sol üst düğmelerinin yanından başla
	local x0 = math.max(8, tb.Min.X / s + 6)
	sol.Position = U2(0, x0, 0, 6)
	local genis = b.X > x0 + 240 + 210 + 380
	hap.AnchorPoint = V2(if genis then 0.5 else 1, 0)
	hap.Position = if genis then U2(0, (x0 + 244 + b.X - 370) // 2, 0, 8) else U2(1, -116, 0, 56)
	hap.Visible = true
	dev.Position = U2(0.5, 0, 0, if genis then 56 else 98)
	etkiler.Position = U2(0, x0, 0, 72)
	gorev.Position = U2(0, 8, 0, 100)
	dok.Visible = tok_ and not I.panel
	for _, q in goz do
		q.no.Visible = not tok_
	end
	for _, q in yet do
		q.tus.Visible = K.tuslu()
	end
	if tok_ then
		-- zıplama düğmesinin çevresine yay biçiminde
		local v = workspace.CurrentCamera.ViewportSize
		local kucuk = math.min(v.X, v.Y) <= 500
		local jx, jy = if kucuk then 60 else 110, if kucuk then 55 else 150
		local o = if kucuk then 1 / s else 1.35 / s * 1.05
		local function koy(q: GuiObject, x: number, z: number)
			q.Position = U2(1, (-jx + x * (if kucuk then 1 else 1.35)) / s, 1, (-jy + z * (if kucuk then 1 else 1.35)) / s)
			local u = q:FindFirstChild("Olcek") :: UIScale? or y("UIScale", { Name = "Olcek", Parent = q })
			;(u :: any).Scale = 1
		end
		o = o
		koy(dVur, -92, -6)
		koy(dKac, 2, -74)
		koy(dBlok, -60, -78)
		koy(dKilit, 6, -130)
		koy(dKos, -204, -60)
		koy(dIks, -178, -112)
		koy(dDon, -92, -190)
		koy(dYuk, -230, -110)
		koy(dAlc, -230, -168)
		koy(yet[1].b, -158, -10)
		koy(yet[2].b, -148, -64)
		koy(yet[3].b, -114, -116)
		koy(yet[4].b, -54, -134)
		local bos = b.X - (jx + 204 * (if kucuk then 1 else 1.35)) / s - 26
		local g = 384
		local xm = b.X / 2
		if xm + g / 2 > bos then
			xm = bos - g / 2
		end
		alt.Position = U2(0, math.max(g / 2 + 6, xm), 1, -8)
	else
		alt.Position = U2(0.5, -110, 1, -8)
		for i, q in yet do
			q.b.Position = U2(0.5, 118 + (i - 1) * 56, 1, -32)
		end
	end
end
H.yerles = yerles
I.uzerine("boyut", function()
	task.defer(yerles)
end)
I.uzerine("ayar", yerles)
UIS:GetPropertyChangedSignal("PreferredInput"):Connect(yerles)
GS:GetPropertyChangedSignal("TopbarInset"):Connect(yerles)

-- ══ bildirimler ══
local soyF = y("Frame", { Name = "Soyle", AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -92), Size = U2(0, 460, 0, 110), Parent = kok })
y("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = soyF })
local soyN = 0
local sonSoy, sonSoyT = "", 0
function H.soyle(t: string, renk: string?)
	if t == sonSoy and os.clock() - sonSoyT < 1.4 then
		return
	end
	sonSoy, sonSoyT = t, os.clock()
	soyN += 1
	local f = y("Frame", { AutomaticSize = Enum.AutomaticSize.XY, Size = U2(0, 0, 0, 26), BackgroundColor3 = C.koyu, BackgroundTransparency = 0.3, LayoutOrder = soyN, Parent = soyF })
	K.kose(f, 9)
	K.ic(f, 13, 5)
	local uzun = (utf8.len(t) or #t) > 46 -- uzun yazı sabit ende satırlara bölünür, kısa yazı bölünmez
	local l = K.yaz({ AutomaticSize = if uzun then Enum.AutomaticSize.Y else Enum.AutomaticSize.XY, Size = U2(0, if uzun then 360 else 0, 0, 16), Font = K.f.orta, TextSize = 14, TextColor3 = if renk then R(renk) else C.yazi, Text = t, TextWrapped = uzun, TextTruncate = Enum.TextTruncate.None, TextXAlignment = TA.Center, Parent = f })
	local s = y("UIScale", { Scale = 0.7, Parent = f })
	tw(s, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
	local ch = {}
	for _, o in soyF:GetChildren() do
		if o:IsA("Frame") then
			table.insert(ch, o)
		end
	end
	if #ch > 3 then
		table.sort(ch, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		ch[1]:Destroy()
	end
	task.delay(2.6, function()
		if f.Parent then
			tw(f, 0.35, { BackgroundTransparency = 1 })
			tw(l, 0.35, { TextTransparency = 1 }).Completed:Once(function()
				f:Destroy()
			end)
		end
	end)
end
I.uzerine("soyle", H.soyle)

-- büyük bayrak
local bay = y("Frame", { Name = "Bayrak", AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.33), Size = U2(1, 0, 0, 92), Visible = false, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.35, Parent = kok })
y("UIGradient", { Color = ColorSequence.new(R("#0d0a13")), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.1), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 1) }), Parent = bay })
local bayB = K.yaz({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 10), Size = U2(0.94, 0, 0, 42), Font = Enum.Font.Fondamento, TextSize = 40, TextScaled = true, TextXAlignment = TA.Center, Parent = bay })
y("UITextSizeConstraint", { MaxTextSize = 40, MinTextSize = 20, Parent = bayB })
K.golge(bayB, 2)
local bayA = K.yaz({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 54), Size = U2(0.8, 0, 0, 32), Font = K.f.orta, TextSize = 15, TextXAlignment = TA.Center, TextYAlignment = TV.Top, TextWrapped = true, Parent = bay })
K.golge(bayA, 1.4)
local sira: { any } = {}
local calisiyor = false
local function bayrakSira()
	if calisiyor then
		return
	end
	calisiyor = true
	while #sira > 0 do
		local q = table.remove(sira, 1)
		bayB.Text, bayA.Text = q[1], q[2] or ""
		bayB.TextColor3 = if q[3] then R(q[3]) else C.altin
		bay.Visible = true
		bay.Size = U2(1, 0, 0, 8)
		bayB.TextTransparency, bayA.TextTransparency = 1, 1
		tw(bay, 0.25, { Size = U2(1, 0, 0, if q[2] and q[2] ~= "" then 92 else 62) }, Enum.EasingStyle.Back)
		tw(bayB, 0.3, { TextTransparency = 0 })
		tw(bayA, 0.45, { TextTransparency = 0 })
		task.wait(if #sira > 0 then 2.2 else q[4] or 3.4)
		tw(bayB, 0.3, { TextTransparency = 1 })
		tw(bayA, 0.3, { TextTransparency = 1 })
		tw(bay, 0.35, { Size = U2(1, 0, 0, 0) })
		task.wait(0.36)
		bay.Visible = false
	end
	calisiyor = false
end
function H.bayrak(b: string, a: string?, renk: string?, sure: number?)
	if #sira > 3 then
		table.remove(sira, 1)
	end
	table.insert(sira, { b, a, renk, sure })
	task.spawn(bayrakSira)
end
I.uzerine("bayrak", H.bayrak)

-- ipucu (dev saldırısı uyarısı)
local ipu = K.yaz({ Name = "Ipucu", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 150), Size = U2(0.62, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.Y, Font = K.f.kalin, TextSize = 17, TextXAlignment = TA.Center, TextYAlignment = TV.Top, TextTransparency = 1, TextWrapped = true, Parent = kok })
local ipuC = y("UIStroke", { Thickness = 2, Transparency = 1, Parent = ipu })
local ipuN = 0
I.uzerine("ipucu", function(t, renk)
	ipuN += 1
	local n = ipuN
	ipu.Text, ipu.TextColor3 = t, if renk then R(renk) else C.altin
	ipu.TextTransparency, ipuC.Transparency = 0, 0.1
	ipu.Position = U2(0.5, 0, 0, 138)
	tw(ipu, 0.2, { Position = U2(0.5, 0, 0, 150) }, Enum.EasingStyle.Back)
	task.delay(2.4 + math.max(0, #t - 40) * 0.05, function()
		if n == ipuN then
			tw(ipu, 0.4, { TextTransparency = 1 })
			tw(ipuC, 0.4, { Transparency = 1 })
		end
	end)
end)

-- toplananlar
local topF = y("Frame", { Name = "Alinan", AnchorPoint = V2(1, 0), Position = U2(1, -8, 0, 112), Size = U2(0, 190, 0, 150), Parent = kok })
y("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Top, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = topF })
local top: { [string]: any } = {}
local topN = 0
I.uzerine("aldi", function(k, n)
	local q = top[k]
	if q and q.f.Parent then
		q.n += n
		q.t = os.clock()
		q.l.Text = `+{q.n} {q.ad}`
		return
	end
	topN += 1
	local ad = if k == "coin" then "Altın" else (I.Esyalar[k] and I.Esyalar[k].name or k)
	local f = y("Frame", { Size = U2(0, 0, 0, 27), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.koyu, BackgroundTransparency = 0.35, LayoutOrder = topN, Parent = topF })
	K.kose(f, 8)
	y("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Center, Parent = f })
	K.ic(f, 6, 0, 9)
	if k == "coin" then
		K.simge("para", { Size = U2(0, 24, 0, 24), Parent = f })
	else
		K.esya(k, { Size = U2(0, 26, 0, 26), Parent = f })
	end
	local l = K.yaz({ AutomaticSize = Enum.AutomaticSize.X, Size = U2(0, 0, 1, 0), Font = K.f.orta, TextSize = 13, Text = `+{n} {ad}`, TextColor3 = if k == "coin" then C.altin else K.nadir(k), Parent = f })
	q = { f = f, l = l, n = n, t = os.clock(), ad = ad, no = topN }
	top[k] = q
	-- telefonda düğmelerin üstüne taşmasın: en eskisi gider
	local say, eski, ek = 0, nil :: any, ""
	for a, w in top do
		say += 1
		if not eski or w.no < eski.no then
			eski, ek = w, a
		end
	end
	if say > (if I.dokunmatik() then 2 else 7) and eski then
		top[ek] = nil
		eski.f:Destroy()
	end
	task.spawn(function()
		while os.clock() - q.t < 2.8 do
			task.wait(0.3)
		end
		if top[k] == q then
			top[k] = nil
		end
		tw(f, 0.3, { BackgroundTransparency = 1 })
		tw(l, 0.3, { TextTransparency = 1 }).Completed:Once(function()
			f:Destroy()
		end)
	end)
end)

-- ══ yara, düşük can, ölüm ══
local _, tamK = K.ekran("Kaplama", 4, true)
local kizil = y("Frame", { Size = FS(1, 1), Parent = tamK })
local kenar: { Frame } = {}
for i, q in { { 0, U2(0.22, 0, 1, 0), U2(0, 0, 0, 0) }, { 180, U2(0.22, 0, 1, 0), U2(0.78, 0, 0, 0) }, { 90, U2(1, 0, 0.26, 0), U2(0, 0, 0, 0) }, { 270, U2(1, 0, 0.26, 0), U2(0, 0, 0.74, 0) } } do
	local f = y("Frame", { Size = q[2], Position = q[3], BackgroundColor3 = R("#d8201c"), BackgroundTransparency = 1, Parent = kizil })
	y("UIGradient", { Rotation = q[1], Transparency = NumberSequence.new(0, 1), Parent = f })
	kenar[i] = f
end
local yaraG = 0
I.uzerine("hasar", function(h)
	yaraG = math.min(1, yaraG + 0.35 + h / 120)
	Ses.cal("hurt", 0.8)
end)
local kara = y("Frame", { Size = FS(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 20, Parent = tamK })
function H.karart(a: number, s: number)
	tw(kara, s, { BackgroundTransparency = a })
end
local olum = y("Frame", { Name = "Olum", Size = FS(1, 1), BackgroundColor3 = R("#1a0508"), BackgroundTransparency = 1, Visible = false, ZIndex = 10, Parent = tamK })
local olB = K.yaz({ AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.42), Size = U2(1, 0, 0, 70), Font = Enum.Font.Fondamento, TextSize = 62, TextXAlignment = TA.Center, TextColor3 = R("#ff6a5a"), Text = "Düştün", ZIndex = 11, Parent = olum })
K.golge(olB, 2.4)
local olA = K.yaz({ AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.57), Size = U2(0.8, 0, 0, 44), Font = K.f.orta, TextSize = 16, TextWrapped = true, TextXAlignment = TA.Center, ZIndex = 11, Parent = olum })
I.uzerine("oldun", function(kayip)
	olum.Visible = true
	olum.BackgroundTransparency = 1
	dok.Visible, yetF.Visible, alt.Visible = false, false, false
	tw(olum, 0.8, { BackgroundTransparency = 0.35 })
	Ses.cal("die", 1)
	for i = 5, 1, -1 do
		if not I.oldu then
			break
		end
		olA.Text = (if kayip and kayip > 0 then `{kayip} altın düşürdün. ` else "") .. `{i} saniye sonra uyanacaksın…`
		task.wait(1)
	end
end)
I.uzerine("dogdu", function()
	dok.Visible, yetF.Visible, alt.Visible = I.dokunmatik(), true, true
	if olum.Visible then
		tw(olum, 0.5, { BackgroundTransparency = 1 }).Completed:Once(function()
			olum.Visible = false
		end)
	end
end)
I.uzerine("uyku", function()
	I.uyu = true
	H.karart(0, 1.2)
	task.delay(3, function()
		H.karart(1, 1.4)
		I.uyu = false
	end)
end)
-- geri sayım (roket) ve yarış
local say = K.yaz({ Name = "Sayim", AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.3), Size = U2(1, 0, 0, 90), Font = K.f.kalin, TextSize = 76, TextXAlignment = TA.Center, TextColor3 = C.altin, TextTransparency = 1, Parent = kok })
local sayC = y("UIStroke", { Thickness = 3, Transparency = 1, Parent = say })
I.uzerine("gerisayim", function(n)
	say.Text = if n == 0 then "ATEŞ!" else tostring(n)
	say.TextTransparency, sayC.Transparency = 0, 0.1
	say.TextSize = 100
	tw(say, 0.3, { TextSize = 72 }, Enum.EasingStyle.Back)
	task.delay(if n == 0 then 1.4 else 0.72, function()
		tw(say, 0.2, { TextTransparency = 1 })
		tw(sayC, 0.2, { Transparency = 1 })
	end)
end)
local yarF = K.kutu({ Name = "Yaris", AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 100), Size = U2(0, 170, 0, 42), Visible = false, Parent = kok }, 0.25)
local yarY = K.yaz({ Size = FS(1, 1), Font = K.f.kalin, TextSize = 20, TextXAlignment = TA.Center, TextColor3 = C.altin, Parent = yarF })
I.uzerine("yaris", function(koy, n, i, kalan)
	if koy then
		if I.yaris and I.yaris.i ~= i then
			Ses.cal("coin", 1, 1.2)
		end
		I.yaris = { koy = koy, n = n, i = i, t = os.clock() + kalan }
	else
		I.yaris = nil
	end
	yarF.Visible = koy ~= nil
end)

-- ══ dünyadaki görev işareti ══
local isF = y("Frame", { Name = "Isaret", AnchorPoint = V2(0.5, 0.5), Size = U2(0, 26, 0, 26), Visible = false, Parent = kok })
local isE = y("Frame", { AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = U2(0, 17, 0, 17), Rotation = 45, BackgroundColor3 = C.altin, BackgroundTransparency = 0.05, Parent = isF })
K.kose(isE, 3)
K.cizgi(isE, R("#3a1c08"), 2)
local isU = K.yaz({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 1, 0), Size = U2(0, 90, 0, 15), Font = K.f.orta, TextSize = 12, TextXAlignment = TA.Center, Parent = isF })
K.golge(isU, 1.4)
local isYer: Vector3? = nil

-- ══ yenileme ══
I.uzerine("kar", function()
	local c = I.c
	sv.Text = tostring(c.lv)
	xpA(c.xp / I.K.xpGerek(c.lv))
	ciz()
	yetCiz()
	gorevYaz()
	rozet.karakter.Visible = (c.sp or 0) > 0
	local tes = false
	for _, s in c.quests do
		if s.s == 1 then
			tes = true
		end
	end
	rozet.gorev.Visible = tes
end)
I.uzerine("nefesyok", function()
	nefesF.BackgroundColor3 = C.kirmizi
	tw(nefesF, 0.5, { BackgroundColor3 = C.koyu })
	Ses.cal("error", 0.4)
end)
I.uzerine("devgeldi", function(ad, unvan, intro, tip, renk)
	H.bayrak(ad, `{unvan}. {intro}`, renk, 4)
	task.delay(5, function()
		I.yay("ipucu", tip, "#ffe0b0")
	end)
end)
I.uzerine("zafer", function(ad, unvan, renk)
	H.bayrak("ZAFER!", `{ad}, {unvan} yenildi`, renk, 5)
	Ses.cal("level", 1, 0.8)
end)
I.uzerine("kesif", function(ad, tip)
	H.bayrak(ad, if tip == "koy" then "Yeni bir köy keşfettin" elseif tip == "arena" then "Bir devin yuvası. Sunağa çağırma taşı koy" elseif tip == "durak" then "Ejder Ekspresi buradan geçer" else "Yeni bir yer keşfettin", "#ffd58a", 2.8)
end)
I.uzerine("bindin", function(v)
	I.tren = v
	inB.Visible = true
	Ses.cal("kapi", 0.8)
end)
I.uzerine("indin", function()
	I.tren = nil
	inB.Visible = false
	local h, hm = I.hrp(), I.hum()
	if hm then
		hm.Sit = false
	end
	if h then
		h.CFrame *= CFrame.new(9, 1, 0)
	end
end)
I.uzerine("ucus", function(v)
	I.ucus = v
	yerles()
end)

local function etkiCiz()
	for k, q in etkiO do
		if not I.bf[k] then
			q.f:Destroy()
			etkiO[k] = nil
		end
	end
	for k, b in I.bf do
		local q = etkiO[k]
		if not q then
			local f = y("Frame", { Size = U2(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.koyu, BackgroundTransparency = 0.35, Parent = etkiler })
			K.kose(f, 7)
			K.ic(f, 7, 0)
			K.cizgi(f, if b[3] then R(b[3]) else C.cizgi, 1.2, 0.3)
			local l = K.yaz({ AutomaticSize = Enum.AutomaticSize.X, Size = U2(0, 0, 1, 0), Font = K.f.orta, TextSize = 12, TextColor3 = if b[3] then R(b[3]) else C.yazi, Parent = f })
			q = { f = f, l = l }
			etkiO[k] = q
		end
		local s = math.ceil(b[1])
		q.l.Text = `{b[2] or k}` .. (if s < 600 then ` {s}` else "")
	end
end
I.uzerine("durum", function()
	etkiCiz()
	tokD.Size = FS(1, math.clamp(I.food / 100, 0, 1))
	tokD.BackgroundColor3 = if I.food < 20 then C.kirmizi else C.tok
	local w = I.warm
	isiF.Visible = w < 55 or w > 85
	isiL.Text = if w > 70 then "🔥" else "❄️"
	isiD.Size = FS(1, math.clamp(if w > 70 then w / 100 else 1 - w / 60, 0, 1))
	isiD.BackgroundColor3 = if w > 70 then C.kor else C.mavi
	tokF.Visible = true
end)

local birik, birik2 = 0, 0
Run.RenderStepped:Connect(function(dt)
	if not I.oyunda then
		return
	end
	birik += dt
	birik2 += dt
	yaraG = math.max(0, yaraG - dt * 1.5)
	local hm = I.hum()
	local o = if hm and hm.MaxHealth > 0 then hm.Health / hm.MaxHealth else 1
	local dus = if o < 0.3 and o > 0 then (0.3 - o) / 0.3 * (0.4 + 0.25 * math.sin(os.clock() * 6)) else 0
	local s = 1 - math.clamp(math.max(yaraG * 0.75, dus), 0, 0.8)
	for _, f in kenar do
		f.BackgroundTransparency = s
	end
	-- görev işareti
	if isYer and not I.panel then
		local kam = workspace.CurrentCamera
		local v, gor = kam:WorldToViewportPoint(isYer + Vector3.new(0, 7, 0))
		local ol = K.olcek()
		local b = kam.ViewportSize
		local x, yy = v.X, v.Y
		if v.Z < 0 then
			x, yy = b.X - x, b.Y * 0.86
			gor = false
		end
		local ofs = kok.AbsolutePosition
		x, yy = math.clamp(x, 70, b.X - 70), math.clamp(yy, 130, b.Y * 0.62)
		if gorev.Visible then -- görev kutusunun üstüne binmesin
			local alt = gorev.AbsolutePosition + gorev.AbsoluteSize
			if x < alt.X + 46 and yy < alt.Y + 44 then
				yy = alt.Y + 44
			end
		end
		isF.Position = U2(0, (x - ofs.X) / ol, 0, (yy - ofs.Y) / ol)
		isF.Visible = true
		isE.BackgroundTransparency = if gor then 0.05 else 0.35
		isU.Text = K.uzak((isYer - I.yer()).Magnitude)
	else
		isF.Visible = false
	end
	if birik > 0.1 then
		birik = 0
		if hm then
			canA(o, `{math.ceil(hm.Health)} / {math.floor(hm.MaxHealth)}`)
			canF.Visible = true
		end
		local d = I.d
		ozA(I.mp / (d and d.mp or 60), `{math.floor(I.mp)}`)
		nefesA(if Ktr.geriyor then Ktr.gerilme() else I.st / 100)
		-- bekleme süreleri
		local n = os.clock()
		for i, q in yet do
			local b = I.cd[i]
			local kal = if b then b[1] - n else 0
			if q.kilitli then
				q.ko.Visible, q.sn.Text = true, `Sv {q.sk.lv}`
				q.sn.TextSize = 13
			elseif kal > 0 then
				q.ko.Visible, q.sn.Text = true, if kal > 1 then tostring(math.ceil(kal)) else string.format("%.1f", kal)
				q.sn.TextSize = 17
			else
				q.ko.Visible, q.sn.Text = q.sk ~= nil and I.mp < q.sk.mp and not I.eglence, ""
			end
		end
		if devP and devP.Parent then
			local c, m = devP:GetAttribute("Can") or 0, devP:GetAttribute("CanMax") or 1
			devA(c / m, `%{math.ceil(c / m * 100)}`)
		end
		if I.yaris then
			yarY.Text = `{I.yaris.i}/{I.yaris.n}   {K.sure(I.yaris.t - n)}`
		end
	end
	if birik2 > 0.5 then
		birik2 = 0
		local p = I.yer()
		local t = I.zaman()
		local gun, f = I.H.gun(t)
		local gece = I.H.geceMi(f)
		local st = I.H.saat(f)
		local yr = I.D.yakinYer(p.X, p.Z, 20)
		yerY.Text = if yr then yr.ad elseif p.Y < I.D.yukseklik(p.X, p.Z) - 16 then "Yeraltı" elseif p.Y > 180 then "Gökadalar" else I.Biyomlar[I.D.iklim(p.X, p.Z) + 1].name
		gunY.Text = string.format("%d. gün  %02d:%02d", gun + 1, st // 1, st % 1 * 60)
		local ht = I.havaTip
		gokS.Text = if gece then "🌕" elseif ht == "rain" then "🌧️" elseif ht == "storm" then "⛈️" elseif ht == "snow" then "🌨️" elseif ht == "sand" or ht == "dust" then "🌪️" elseif f > 0.55 then "🌇" else "☀️"
		-- en yakın dev
		local en, b = 330, nil
		for q, e in I.canlar do
			if e.dev and e.k ~= "ol" then
				local u = (e.poz - p).Magnitude
				if u < en then
					en, b = u, q
				end
			end
		end
		devP = b
		dev.Visible = b ~= nil
		if b then
			devAd.Text = `{b:GetAttribute("Ad")}  <font size="12" color="#c9b8c4">{b:GetAttribute("Baslik") or ""}</font>`
			devAd.TextColor3 = R(b:GetAttribute("Renk") or "#ff9a7a")
		end
		I.yay("devyakin", b)
		local g = izlenen()
		isYer = if g and I.ayar("izle", true) ~= false then I.gorevYer(g) else nil
		if isYer and ((isYer :: Vector3) - p).Magnitude < 14 then
			isYer = nil
		end
		I.gorevNokta = isYer
		dYuk.Visible, dAlc.Visible = I.ucus, I.ucus
	end
end)
--- panel açıkken oyun düğmeleri gizlenir
I.uzerine("panel", function(ad)
	local v = ad == nil
	dok.Visible = v and I.dokunmatik()
	yetF.Visible, alt.Visible, gorev.Visible = v, v, v and izlenen() ~= nil
	ust.Visible, hap.Visible, etkiler.Visible, sol.Visible = v, v, v, v
end)
function H.ac(v: boolean)
	ekran.Enabled = v
	if v then
		yerles()
	end
end
I.uzerine("bekleme", function(no, cd)
	I.cd[no] = { os.clock() + cd, cd }
end)
return H
