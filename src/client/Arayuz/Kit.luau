--!strict
-- Arayüz takımı: renkler, panel, düğme, eşya simgesi, çubuk, kaydırmalı liste
local I = require(script.Parent.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local Ikonlar = require(game:GetService("ReplicatedStorage"):WaitForChild("Ortak"):WaitForChild("Veri"):WaitForChild("Ikonlar") :: ModuleScript) :: any
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local K = {}
local U2, V2, UD = UDim2.new, Vector2.new, UDim.new
local function R(h: string): Color3
	return Color3.fromHex(h)
end
K.R = R
K.renk = {
	zemin = R("#17121f"), zemin2 = R("#221a2d"), zemin3 = R("#33273f"), cizgi = R("#e08a3a"), altin = R("#ffc95e"), yazi = R("#fff3e2"), soluk = R("#c9b8c4"), kor = R("#ff7a2e"), kirmizi = R("#ff5548"), yesil = R("#6fe07a"),
	mavi = R("#5fb4ff"), can = R("#f2483e"), oz = R("#4d8dff"), nefes = R("#7ddc5a"), tok = R("#ffb14a"), koyu = R("#0d0a13"),
}
local C = K.renk
K.f = { kalin = Enum.Font.GothamBlack, orta = Enum.Font.GothamBold, ince = Enum.Font.GothamMedium }
K.pg = I.oyuncu:WaitForChild("PlayerGui") :: PlayerGui

--- örnek kur
function K.y(sinif: string, oz: { [any]: any }): any
	local o: any = Instance.new(sinif :: any)
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
		o.BackgroundTransparency = 1
	end
	local ust = oz.Parent
	for k, v in oz do
		if type(k) == "number" then
			v.Parent = o
		elseif k ~= "Parent" then
			o[k] = v
		end
	end
	if ust then
		o.Parent = ust
	end
	return o
end
local y = K.y
function K.kose(o: Instance, r: number)
	y("UICorner", { CornerRadius = UD(0, r), Parent = o })
end
function K.cizgi(o: Instance, renk: Color3?, kal: number?, say: number?): UIStroke
	return y("UIStroke", { Color = renk or C.cizgi, Thickness = kal or 1.5, Transparency = say or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o })
end
function K.ic(o: Instance, a: number, b: number?, c: number?, d: number?)
	y("UIPadding", { PaddingLeft = UD(0, a), PaddingRight = UD(0, c or a), PaddingTop = UD(0, b or a), PaddingBottom = UD(0, d or b or a), Parent = o })
end
function K.gecis(o: Instance, a: Color3, b: Color3, aci: number?)
	y("UIGradient", { Color = ColorSequence.new(a, b), Rotation = aci or 90, Parent = o })
end
function K.yaz(o: { [any]: any }): TextLabel
	local t = {
		Font = K.f.ince, TextColor3 = C.yazi, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Text = "",
	}
	for k, v in o do
		(t :: any)[k] = v
	end
	return y("TextLabel", t)
end
--- yazının etrafına ince koyu çizgi (oyun dünyasının üstünde okunur kalsın)
function K.golge(o: Instance, kal: number?)
	y("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = kal or 1.6, Transparency = 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = o })
end

--- ekran: tasarım birimi telefonda 1, büyük ekranda ölçeklenir
local ekranlar: { any } = {}
function K.olcek(): number
	local k = workspace.CurrentCamera
	local v = if k then k.ViewportSize else V2(844, 390)
	return math.clamp(math.min(v.X / 800, v.Y / 385), 0.82, 1.55) * (I.ayar("olcek", 1) :: number)
end
local function olcekle(q: any)
	local s = K.olcek()
	q.o.Scale = s
	q.k.Size = UDim2.fromScale(1 / s, 1 / s)
end
function K.ekran(ad: string, sira: number, tam: boolean?): (ScreenGui, Frame)
	local g = y("ScreenGui", { Name = ad, ResetOnSpawn = false, DisplayOrder = sira, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = if tam then Enum.ScreenInsets.None else Enum.ScreenInsets.DeviceSafeInsets, Parent = K.pg })
	local k = y("Frame", { Name = "Kok", Size = UDim2.fromScale(1, 1), Parent = g })
	local o = y("UIScale", { Parent = k })
	local q = { g = g, k = k, o = o }
	table.insert(ekranlar, q)
	olcekle(q)
	return g, k
end
local function hepsi()
	for _, q in ekranlar do
		olcekle(q)
	end
	I.yay("boyut")
end
do
	local k = workspace.CurrentCamera
	if k then
		k:GetPropertyChangedSignal("ViewportSize"):Connect(hepsi)
	end
	I.uzerine("ayar", function(a)
		if a == "olcek" then
			hepsi()
		end
	end)
end
--- tasarım birimiyle ekran boyu
function K.boy(): Vector2
	local k = workspace.CurrentCamera
	local v = if k then k.ViewportSize else V2(844, 390)
	return v / K.olcek()
end

-- ── simgeler ──
local V = I.Varlik
local yerE: { [string]: number }, yerD: { [string]: number }, yerY: { [string]: number } = {}, {}, {}
for i, k in Ikonlar.esya do
	yerE[k] = i - 1
end
for i, k in Ikonlar.dugme do
	yerD[k] = i - 1
end
for i, k in Ikonlar.yetenek do
	yerY[k] = i - 1
end
local DEMOJI: { [string]: string } = {
	canta = "🎒", uretim = "🔨", gorev = "📜", karakter = "🪖", dost = "👥", eglence = "✨", sohbet = "💬", menu = "⚙️", harita = "🗺️", saldir = "⚔️", zipla = "👢", yuvarlan = "🌀", kullan = "✋", kalkan = "🛡️", iksir = "🧪", yemek = "🍗", koy = "🧱", bomba = "💣", yuksel = "⬆️", alcal = "⬇️",
	uc = "🕊️", kilit = "🎯", oyna = "▶️", bilgi = "📖", dev = "💀", dunya = "🏝️", ev = "🏠", ay = "🌕", para = "🪙", gunes = "☀️", kamera = "🎥", goz = "👁️", pusula = "🧭",
}
--- 3B eşya görüntüsü: görsel yüklenmemişse yedek
local function model3b(k: string, ust: GuiObject)
	local vf = y("ViewportFrame", { Size = UDim2.fromScale(1, 1), Ambient = Color3.fromRGB(170, 165, 180), LightColor = Color3.fromRGB(255, 244, 225), LightDirection = Vector3.new(-1, -1.4, -0.8), Parent = ust })
	local ok, m = pcall(function()
		return if I.N.kurucu[k] then I.N.kur(k, CFrame.new()) else I.E.eldeki(k)
	end)
	if ok and m then
		m.Parent = vf
		local cf, b = m:GetBoundingBox()
		local r = b.Magnitude / 2
		local kam = y("Camera", { FieldOfView = 30, Parent = vf })
		kam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.75, 0.55, 1).Unit * r * 3.9, cf.Position)
		vf.CurrentCamera = kam
	end
end
--- eşya simgesi
function K.esya(k: string, oz: { [any]: any }): GuiObject
	local i = yerE[k]
	local sayfa = i and V.esya[i // 64 + 1]
	if i and sayfa and sayfa ~= "" then
		local p = { Image = sayfa, ImageRectSize = V2(128, 128), ImageRectOffset = V2((i % 8) * 128, (i % 64 // 8) * 128), ScaleType = Enum.ScaleType.Fit }
		for a, b in oz do
			(p :: any)[a] = b
		end
		return y("ImageLabel", p)
	end
	local f = y("Frame", oz)
	model3b(k, f)
	return f
end
--- düğme simgesi
function K.simge(k: string, oz: { [any]: any }): GuiObject
	local i = yerD[k]
	if i and V.dugme ~= "" then
		local p = { Image = V.dugme, ImageRectSize = V2(128, 128), ImageRectOffset = V2((i % 8) * 128, (i // 8) * 128), ScaleType = Enum.ScaleType.Fit }
		for a, b in oz do
			(p :: any)[a] = b
		end
		return y("ImageLabel", p)
	end
	local p = { Text = DEMOJI[k] or "◆", TextScaled = true, Font = K.f.orta, TextColor3 = C.yazi }
	for a, b in oz do
		(p :: any)[a] = b
	end
	return y("TextLabel", p)
end
local YEMOJI: { [string]: string } = {
	kor = "🔥", hucum = "🛡️", duvar = "🏰", meteor = "☄️", adim = "🌀", yelpaze = "🔪", duman = "💨", binpence = "🐾", delici = "🏹", sicra = "🦘", yagmur = "🌧️", yildirim = "⚡", yildiz = "🌟", ayaz = "❄️", sifa = "💖", cokus = "🌠", ruhmizrak = "🔱", kapan = "🌿", nefes = "🍃", ata = "🐉",
	sarsinti = "💥", taret = "🗼", zirh = "♨️", dagkiran = "🌋",
}
--- yetenek simgesi
function K.yetenek(sk: any, oz: { [any]: any }): GuiObject
	local i = yerY[sk.icon]
	if i and V.yetenek ~= "" then
		local p = { Image = V.yetenek, ImageRectSize = V2(128, 128), ImageRectOffset = V2((i % 8) * 128, (i // 8) * 128), ScaleType = Enum.ScaleType.Crop }
		for a, b in oz do
			(p :: any)[a] = b
		end
		return y("ImageLabel", p)
	end
	local f = y("Frame", { BackgroundTransparency = 0, BackgroundColor3 = R(sk.col):Lerp(Color3.new(0, 0, 0), 0.55) })
	for a, b in oz do
		(f :: any)[a] = b
	end
	y("TextLabel", { Size = UDim2.fromScale(0.68, 0.68), Position = UDim2.fromScale(0.16, 0.16), Text = YEMOJI[sk.key] or "✦", TextScaled = true, Font = K.f.orta, TextColor3 = C.yazi, Parent = f })
	return f
end
function K.nadir(k: string): Color3
	local e = I.Esyalar[k]
	return R(I.Tarifler.NadirRenk[(e and e.rar or 0) + 1])
end

-- ── düğmeler ──
--- basma hissi: küçülür, ses çıkar
function K.basili(b: GuiButton, f: () -> (), sessiz: boolean?)
	local s = y("UIScale", { Parent = b })
	b.AutoButtonColor = false
	b.MouseButton1Down:Connect(function()
		TS:Create(s, TweenInfo.new(0.06), { Scale = 0.92 }):Play()
	end)
	local function birak()
		TS:Create(s, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	b.MouseButton1Up:Connect(birak)
	b.MouseLeave:Connect(birak)
	b.Activated:Connect(function()
		if not sessiz then
			I.yay("ses", "click")
		end
		f()
	end)
end
--- dolu düğme
function K.dugme(yazi: string, oz: { [any]: any }, f: () -> (), tur: string?): TextButton
	local ana = tur == nil or tur == "ana"
	local a, b = R("#ff9a3c"), R("#f2542a")
	if tur == "yan" then
		a, b = R("#4a3a5c"), R("#34283f")
	elseif tur == "yesil" then
		a, b = R("#58c46a"), R("#2f8f4a")
	elseif tur == "kirmizi" then
		a, b = R("#d9483e"), R("#9a2a30")
	end
	local p = { Text = "", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Size = U2(0, 140, 0, 44) }
	for k, v in oz do
		(p :: any)[k] = v
	end
	local d = y("TextButton", p)
	K.kose(d, 10)
	K.gecis(d, a, b)
	K.cizgi(d, if ana then R("#ffd79a") else R("#7a6488"), 1.2, 0.25)
	local l = K.yaz({ Name = "Yazi", Size = UDim2.fromScale(1, 1), Text = yazi, Font = K.f.kalin, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, Parent = d })
	K.golge(l, 1)
	K.basili(d, f)
	return d
end
function K.dugmeYazi(d: TextButton, t: string)
	(d :: any).Yazi.Text = t
end
--- simgeli yuvarlak düğme
function K.yuvarlak(simge: string, cap: number, oz: { [any]: any }, f: (() -> ())?): TextButton
	local p = { Text = "", Size = U2(0, cap, 0, cap), BackgroundColor3 = C.zemin, BackgroundTransparency = 0.28 }
	for k, v in oz do
		(p :: any)[k] = v
	end
	local d = y("TextButton", p)
	y("UICorner", { CornerRadius = UD(0.5, 0), Parent = d })
	K.cizgi(d, C.cizgi, 1.5, 0.35)
	K.simge(simge, { Name = "Simge", AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.66, 0.66), Parent = d })
	if f then
		K.basili(d, f)
	end
	return d
end

--- koyu panel zemini
function K.panel(oz: { [any]: any }): Frame
	local p = { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.04 }
	for k, v in oz do
		(p :: any)[k] = v
	end
	local f = y("Frame", p)
	K.kose(f, 14)
	K.gecis(f, R("#2a2036"), R("#120e1a"))
	K.cizgi(f, C.cizgi, 2, 0.1)
	return f
end
--- içerik kutusu
function K.kutu(oz: { [any]: any }, say: number?): Frame
	local p = { BackgroundColor3 = C.zemin3, BackgroundTransparency = say or 0.45 }
	for k, v in oz do
		(p :: any)[k] = v
	end
	local f = y("Frame", p)
	K.kose(f, 9)
	return f
end
--- dikey kaydırmalı liste
function K.liste(oz: { [any]: any }, ara: number?, izgara: { any }?): ScrollingFrame
	local p = {
		CanvasSize = U2(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = C.cizgi, ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, Active = true,
	}
	for k, v in oz do
		(p :: any)[k] = v
	end
	local s = y("ScrollingFrame", p)
	if izgara then
		y("UIGridLayout", { CellSize = izgara[1], CellPadding = izgara[2], SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Left, Parent = s })
	else
		y("UIListLayout", { Padding = UD(0, ara or 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = s })
	end
	y("UIPadding", { PaddingRight = UD(0, 8), PaddingLeft = UD(0, 2), PaddingTop = UD(0, 2), PaddingBottom = UD(0, 6), Parent = s })
	return s
end
function K.yatay(oz: { [any]: any }, ara: number, hiza: Enum.HorizontalAlignment?, dikey: boolean?): Frame
	local f = y("Frame", oz)
	y("UIListLayout", {
		FillDirection = if dikey then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal, Padding = UD(0, ara), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = hiza or Enum.HorizontalAlignment.Left,
		VerticalAlignment = if dikey then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Center, Parent = f,
	})
	return f
end
--- dolum çubuğu; dönen işlev 0..1 ayarlar
function K.cubuk(oz: { [any]: any }, renk: Color3, yazili: boolean?): (Frame, (number, string?) -> ())
	local p = { BackgroundColor3 = C.koyu, BackgroundTransparency = 0.25, ClipsDescendants = false }
	for k, v in oz do
		(p :: any)[k] = v
	end
	local f = y("Frame", p)
	K.kose(f, 6)
	K.cizgi(f, Color3.new(0, 0, 0), 1, 0.4)
	local iz = y("Frame", { Name = "Iz", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.45, Parent = f })
	K.kose(iz, 6)
	local d = y("Frame", { Name = "Dolu", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Parent = f })
	K.kose(d, 6)
	K.gecis(d, renk:Lerp(Color3.new(1, 1, 1), 0.22), renk:Lerp(Color3.new(0, 0, 0), 0.18))
	local l: TextLabel? = nil
	if yazili then
		l = K.yaz({ Name = "Yazi", Size = UDim2.fromScale(1, 1), Font = K.f.orta, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Parent = f })
		K.golge(l :: TextLabel, 1.2)
	end
	local son = -1
	return f, function(o: number, t: string?)
		o = math.clamp(o, 0, 1)
		if math.abs(o - son) > 0.002 then
			son = o
			d.Visible = o > 0.005
			TS:Create(d, TweenInfo.new(0.14), { Size = UDim2.fromScale(o, 1) }):Play()
			TS:Create(iz, TweenInfo.new(0.55), { Size = UDim2.fromScale(o, 1) }):Play()
		end
		if l and t then
			l.Text = t
		end
	end
end
--- sekme sırası
function K.sekmeler(ust: Instance, liste: { { string } }, sec: string, f: (string) -> (), oz: { [any]: any }?): ScrollingFrame
	local p: any = {
		Size = U2(1, 0, 0, 40), CanvasSize = U2(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, Active = true, Parent = ust,
	}
	for k, v in oz or {} do
		p[k] = v
	end
	local s = y("ScrollingFrame", p)
	y("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UD(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Parent = s })
	local dug: { [string]: TextButton } = {}
	local function boya(k: string)
		for a, d in dug do
			local v = a == k
			d.BackgroundColor3 = if v then C.kor else C.zemin3
			d.BackgroundTransparency = if v then 0 else 0.35
			d.TextColor3 = if v then Color3.new(1, 1, 1) else C.soluk
		end
	end
	for i, q in liste do
		local d = y("TextButton", { Text = q[2], Font = K.f.orta, TextSize = 14, AutomaticSize = Enum.AutomaticSize.X, Size = U2(0, 0, 0, 36), LayoutOrder = i, Parent = s })
		K.kose(d, 9)
		K.ic(d, 13, 0)
		dug[q[1]] = d
		K.basili(d, function()
			boya(q[1])
			f(q[1])
		end)
	end
	boya(sec)
	return s
end
function K.temizle(f: Instance)
	for _, o in f:GetChildren() do
		if o:IsA("GuiObject") then
			o:Destroy()
		end
	end
end
function K.sure(s: number): string
	s = math.max(0, math.floor(s + 0.5))
	return string.format("%d:%02d", s // 60, s % 60)
end
function K.uzak(m: number): string
	m /= 3
	return if m >= 1000 then string.format("%.1f km", m / 1000) else math.floor(m) .. " m"
end
function K.tuslu(): boolean
	return UIS.KeyboardEnabled and not I.dokunmatik()
end
return K
