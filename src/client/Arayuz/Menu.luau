--!strict
-- Ana menü: kahraman yuvaları, sınıf seçimi, eğlence modu
local I = require(script.Parent.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local K = require(script.Parent:WaitForChild("Kit") :: ModuleScript) :: any
local G = require(script.Parent.Parent:WaitForChild("Gokyuzu") :: ModuleScript) :: any
local Run = game:GetService("RunService")
local TS = game:GetService("TweenService")
local Players = game:GetService("Players")
local y, C, R = K.y, K.renk, K.R
local U2, V2 = UDim2.new, Vector2.new
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local FS = UDim2.fromScale
local TA, TV = Enum.TextXAlignment, Enum.TextYAlignment
local D = I.D
local M = {}
M.acik = false
local ekran, kok = K.ekran("Menu", 30)
ekran.Enabled = false
local tamE, tamK = K.ekran("MenuArka", 29, true)
tamE.Enabled = false
local golge = y("Frame", { Size = FS(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Parent = tamK })
y("UIGradient", {
	Color = ColorSequence.new(R("#0b0716"), R("#1b0d14")),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(0.42, 0.86), NumberSequenceKeypoint.new(1, 0.24) }),
	Parent = golge,
})
local kara = y("Frame", { Size = FS(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 9, Parent = tamK })

-- ── sahne: köy meydanında oyuncunun kendi karakteri ──
local h0 = D.yer.home
local ACI = 3.342 -- arkada ejder heykeli, önü açık
local yon = V(math.cos(ACI), 0, math.sin(ACI))
local orta = V(h0.x, h0.y, h0.z)
local durus = orta + yon * 43
local avatar: Model? = nil
local silah: Model? = nil
local avSinif = ""
local avKuruluyor = false
local function avatarKur()
	if avatar or avKuruluyor then
		return
	end
	avKuruluyor = true
	task.spawn(function()
		local ok, m = pcall(function()
			return (Players :: any):CreateHumanoidModelFromUserIdAsync(math.max(1, I.oyuncu.UserId))
		end)
		avKuruluyor = false
		if not ok or not m or not M.acik then
			return
		end
		local mm = m :: Model
		mm.Name = "MenuKahraman"
		local hrp = mm:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = mm:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then
			mm:Destroy()
			return
		end
		for _, q in mm:GetDescendants() do
			if q:IsA("BasePart") then
				q.CanCollide, q.CanQuery, q.CanTouch = false, false, false
			end
		end
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hrp.Anchored = true
		local alt = hum.HipHeight + hrp.Size.Y / 2
		if hum.RigType == Enum.HumanoidRigType.R6 then
			alt = 3
		end
		local yer = V(durus.X, D.yukseklik(durus.X, durus.Z) + alt + 0.1, durus.Z)
		mm.Parent = workspace
		mm:PivotTo(CFrame.lookAt(yer, yer + yon + V(-yon.Z, 0, yon.X) * 0.25))
		avatar = mm
		local isikP = Instance.new("Part")
		isikP.Anchored, isikP.CanCollide, isikP.CanQuery, isikP.CanTouch, isikP.Transparency = true, false, false, false, 1
		isikP.Size = V(0.2, 0.2, 0.2)
		isikP.Position = yer + yon * 6 + V(0, 3, 0)
		local pl = Instance.new("PointLight")
		pl.Color, pl.Range, pl.Brightness = Color3.fromRGB(255, 222, 184), 16, 1.6
		pl.Parent = isikP
		isikP.Parent = mm
		if hum.RigType == Enum.HumanoidRigType.R15 then -- Roblox'un kendi bekleme hareketi
			pcall(function()
				local an = Instance.new("Animation")
				an.AnimationId = "rbxassetid://507766388"
				local at = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
				local tr = (at :: Animator):LoadAnimation(an)
				tr.Looped = true
				tr:Play(0)
			end)
		end
		M.silah(avSinif)
	end)
end
--- karakterin eline sınıfın silahını ver
function M.silah(sinif: string)
	avSinif = sinif
	if silah then
		silah:Destroy()
		silah = nil
	end
	local s = I.Siniflar.Harita[sinif]
	local el = avatar and (avatar:FindFirstChild("RightHand") or avatar:FindFirstChild("Right Arm")) :: BasePart?
	if not s or not el then
		return
	end
	local k = s.kit[1][1]
	local ok, m = pcall(I.E.eldeki, k)
	if ok and m and m.PrimaryPart then
		m:PivotTo(el.CFrame * CF(0, -el.Size.Y * (if el.Name == "RightHand" then 0.1 else 0.45), 0) * A(math.rad(-90), 0, 0))
		for _, q in m:GetDescendants() do
			if q:IsA("BasePart") then
				q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch = false, false, false, false
			end
		end
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = el, m.PrimaryPart
		w.Parent = m.PrimaryPart
		m.Parent = avatar
		silah = m
	end
end
local kamY = 0 -- 0 köy turu, 1 karakter yakını
local kamH = 0
local acT = 0
Run:BindToRenderStep("MenuKamera", Enum.RenderPriority.Camera.Value + 5, function(dt)
	if not M.acik then
		return
	end
	local kam = workspace.CurrentCamera
	kam.CameraType = Enum.CameraType.Scriptable
	kamY += (kamH - kamY) * (1 - math.exp(-dt * 3.2))
	local t = os.clock() - acT
	-- köyün çevresinde ağır bir süzülüş
	local a = ACI + math.sin(t * 0.035) * 0.55
	local uz = 118 + math.sin(t * 0.05) * 10
	local tur = CFrame.lookAt(orta + V(math.cos(a) * uz, 44 + math.sin(t * 0.06) * 6, math.sin(a) * uz), orta + V(0, 20, 0))
	-- karakter: ekranın solunda kalsın diye hedefi sağa kaydır
	local yy = D.yukseklik(durus.X, durus.Z)
	local sag = V(yon.Z, 0, -yon.X)
	local p = durus + yon * 10.5 + V(0, 4.2 + math.sin(t * 0.7) * 0.08, 0)
	p = V(p.X, yy + 4.2, p.Z)
	local genis = kam.ViewportSize.X / math.max(1, kam.ViewportSize.Y)
	local yak = CFrame.lookAt(p, V(durus.X, yy + 3.1, durus.Z) + sag * math.clamp(genis * 1.75, 2.2, 4.4))
	kam.CFrame = tur:Lerp(yak, kamY * kamY * (3 - 2 * kamY))
	kam.FieldOfView = 62 - kamY * 12
end)

-- ══ açılış sayfası ══
local ana = y("Frame", { Name = "Ana", Size = FS(1, 1), Parent = kok })
local logoF = y("Frame", { Position = U2(0, 26, 0.5, -112), Size = U2(0.46, -30, 0, 132), Parent = ana })
if I.Varlik.logo ~= "" then
	y("ImageLabel", { Size = FS(1, 1), Image = I.Varlik.logo, ScaleType = Enum.ScaleType.Fit, Parent = logoF })
else
	local l = K.yaz({ Size = U2(1, 0, 0, 74), Font = Enum.Font.Fondamento, TextScaled = true, Text = "DraBornSurvival", TextColor3 = Color3.new(1, 1, 1), Parent = logoF })
	y("UITextSizeConstraint", { MaxTextSize = 62, MinTextSize = 24, Parent = l })
	K.gecis(l, R("#ffe9a8"), R("#ff8a2e"))
	y("UIStroke", { Color = R("#3a0f0a"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = l })
	local a = K.yaz({ Position = U2(0, 2, 0, 76), Size = U2(1, 0, 0, 40), TextSize = 15, Font = K.f.orta, TextWrapped = true, TextYAlignment = TV.Top, TextColor3 = R("#ffdcb8"), Text = "Topla, kur, hayatta kal. Gece olunca aya bak.", Parent = logoF })
	K.golge(a, 1.6)
end
local altD = K.yatay({ Position = U2(0, 26, 0.5, 34), Size = U2(0.46, -30, 0, 46), Parent = ana }, 8)
local modD: TextButton
modD = K.dugme("Eğlence modu", { Size = U2(0, 158, 0, 46), Parent = altD }, function()
	I.iste("mod", if I.eglence then "macera" else "eglence")
	K.dugmeYazi(modD, "Geçiliyor…")
	task.delay(9, function()
		K.dugmeYazi(modD, if I.eglence then "Maceraya dön" else "Eğlence modu")
	end)
end, "yan")
local altY = K.yaz({ Position = U2(0, 26, 0.5, 86), Size = U2(0.42, -20, 0, 40), TextSize = 13, TextWrapped = true, TextYAlignment = TV.Top, TextColor3 = C.soluk, Parent = ana })
K.golge(altY, 1.4)
local yuvaP = K.panel({ AnchorPoint = V2(1, 0.5), Position = U2(1, -18, 0.5, 0), Size = U2(0.5, 0, 0, 318), Parent = ana })
y("UISizeConstraint", { MaxSize = V2(440, 318), Parent = yuvaP })
K.yaz({ Position = U2(0, 18, 0, 10), Size = U2(1, -36, 0, 30), Font = Enum.Font.Fondamento, TextSize = 25, TextColor3 = C.altin, Text = "Kahramanların", Parent = yuvaP })
local yuvaL = y("Frame", { Position = U2(0, 12, 0, 46), Size = U2(1, -24, 1, -58), Parent = yuvaP })
y("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = yuvaL })
local bekle = K.yaz({ Size = U2(1, 0, 0, 60), TextXAlignment = TA.Center, TextColor3 = C.soluk, Text = "Kayıtların açılıyor…", Parent = yuvaL })

-- ══ sınıf seçimi ══
local sinP = y("Frame", { Name = "Sinif", Size = FS(1, 1), Visible = false, Parent = kok })
local pan = K.panel({ AnchorPoint = V2(1, 0.5), Position = U2(1, -12, 0.5, 0), Size = U2(0.64, 0, 1, -16), Parent = sinP })
y("UISizeConstraint", { MaxSize = V2(620, 420), Parent = pan })
K.yaz({ Position = U2(0, 18, 0, 8), Size = U2(0, 220, 0, 32), Font = Enum.Font.Fondamento, TextSize = 25, TextColor3 = C.altin, Text = "Sınıfını seç", Parent = pan })
local sinL = y("Frame", { Position = U2(0, 12, 0, 46), Size = U2(1, -24, 0, 56), Parent = pan })
y("UIGridLayout", { CellSize = U2(1 / 6, -6, 1, 0), CellPadding = U2(0, 6, 0, 0), SortOrder = Enum.SortOrder.LayoutOrder, Parent = sinL })
local sinD = y("Frame", { Position = U2(0, 14, 0, 110), Size = U2(1, -28, 1, -170), Parent = pan })
local secili = "sovalye"
local yuvaNo = 1
local kart: { [string]: UIStroke } = {}
local function detay()
	local s = I.Siniflar.Harita[secili]
	for k, c in kart do
		c.Color = if k == secili then C.altin else C.cizgi
		c.Thickness = if k == secili then 3 else 1.4
		c.Transparency = if k == secili then 0 else 0.55
	end
	K.temizle(sinD)
	K.yaz({ Size = U2(0.5, 0, 0, 24), Font = K.f.kalin, TextSize = 19, TextColor3 = R(s.col), Text = s.name, Parent = sinD })
	K.yaz({ Position = U2(0, 0, 0, 24), Size = U2(0.42, 0, 0, 16), TextSize = 12, Font = K.f.orta, TextColor3 = C.soluk, Text = s.role, Parent = sinD })
	K.yaz({ Position = U2(0, 0, 0, 44), Size = U2(0.42, -6, 0, 50), TextSize = 13, TextWrapped = true, TextYAlignment = TV.Top, Text = s.desc, Parent = sinD })
	for i, q in { { "Can", s.hp / 1.3, C.can }, { "Öz", s.mp / 1.5, C.oz }, { "Saldırı", s.atk / 1.25, C.kor }, { "Hız", s.spd / 1.18, C.nefes } } do
		local f = y("Frame", { Position = U2(0, 0, 0, 96 + (i - 1) * 19), Size = U2(0.42, -10, 0, 16), Parent = sinD })
		K.yaz({ Size = U2(0, 56, 1, 0), TextSize = 12, TextColor3 = C.soluk, Text = q[1], Parent = f })
		local z = y("Frame", { Position = U2(0, 58, 0.5, -4), Size = U2(1, -58, 0, 8), BackgroundTransparency = 0, BackgroundColor3 = C.koyu, Parent = f })
		K.kose(z, 4)
		local d = y("Frame", { Size = FS(math.clamp(q[2] :: number, 0.1, 1), 1), BackgroundTransparency = 0, BackgroundColor3 = q[3], Parent = z })
		K.kose(d, 4)
	end
	local yl = y("Frame", { Position = FS(0.42, 0), Size = FS(0.58, 1), Parent = sinD })
	y("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = yl })
	for i, sk in s.skills do
		local f = K.kutu({ Size = U2(1, 0, 0.25, -4), LayoutOrder = i, Parent = yl }, 0.45)
		y("UISizeConstraint", { MaxSize = V2(9999, 54), Parent = f })
		local g = K.yetenek(sk, { AnchorPoint = V2(0, 0.5), Position = U2(0, 5, 0.5, 0), Size = U2(0, 36, 0, 36), Parent = f })
		K.kose(g, 8)
		K.yaz({ Position = U2(0, 48, 0, 3), Size = U2(1, -110, 0, 16), Font = K.f.orta, TextSize = 13, TextColor3 = R(sk.col), Text = sk.name, Parent = f })
		K.yaz({ Position = U2(0, 48, 0, 19), Size = U2(1, -54, 1, -20), TextSize = 12, TextWrapped = true, TextYAlignment = TV.Top, TextColor3 = C.soluk, Text = sk.desc, Parent = f })
		K.yaz({ AnchorPoint = V2(1, 0), Position = U2(1, -8, 0, 3), Size = U2(0, 50, 0, 16), TextSize = 12, TextXAlignment = TA.Right, Text = `Sv {sk.lv}`, Parent = f })
	end
	M.silah(secili)
end
for i, s in I.Siniflar.Liste do
	local b = y("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.zemin3, BackgroundTransparency = 0.2, LayoutOrder = i, Parent = sinL })
	K.kose(b, 10)
	K.gecis(b, R(s.col):Lerp(Color3.new(1, 1, 1), 0.25), R(s.col):Lerp(Color3.new(0, 0, 0), 0.6))
	b.BackgroundColor3 = Color3.new(1, 1, 1)
	kart[s.key] = K.cizgi(b, C.cizgi, 1.4, 0.5)
	K.esya(s.kit[1][1], { AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = U2(0, 46, 0, 46), Parent = b })
	K.basili(b, function()
		secili = s.key
		detay()
	end)
end
local function gecis(f: () -> ())
	TS:Create(kara, TweenInfo.new(0.28), { BackgroundTransparency = 0 }):Play()
	task.delay(0.3, function()
		f()
		TS:Create(kara, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	end)
end
local basliyor = false
local function basla(no: number, sinif: string?)
	if basliyor then
		return
	end
	basliyor = true
	I.iste("basla", no, sinif)
	I.yay("ses", "level")
	TS:Create(kara, TweenInfo.new(0.5), { BackgroundTransparency = 0 }):Play()
	task.delay(12, function()
		if M.acik then -- sunucu başlatamadıysa menüye dön
			basliyor = false
			kara.BackgroundTransparency = 1
		end
	end)
end
local dug = y("Frame", { AnchorPoint = V2(0, 1), Position = U2(0, 14, 1, -10), Size = U2(1, -28, 0, 46), Parent = pan })
local geriD = K.dugme("Geri", { Size = U2(0, 110, 1, 0), Parent = dug }, function()
	kamH = 0
	sinP.Visible, ana.Visible = false, true
end, "yan")
K.dugme("Maceraya başla", { AnchorPoint = V2(1, 0), Position = FS(1, 0), Size = U2(1, -122, 1, 0), Parent = dug }, function()
	basla(yuvaNo, secili)
end)
local function sinifAc(no: number)
	yuvaNo = no
	ana.Visible, sinP.Visible = false, true
	kamH = 1
	avatarKur()
	detay()
end

local silSor: Frame? = nil
local function silOnay(no: number, q: any)
	if silSor then
		silSor:Destroy()
	end
	local f = y("TextButton", { Text = "", AutoButtonColor = false, Size = FS(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 20, Parent = kok })
	silSor = f
	local p = K.panel({ AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = U2(0, 400, 0, 176), ZIndex = 21, Parent = f })
	K.yaz({ Position = U2(0, 20, 0, 16), Size = U2(1, -40, 0, 84), TextWrapped = true, TextYAlignment = TV.Top, TextSize = 16, Text = `{I.Siniflar.Harita[q.cls].name} (seviye {q.lv}) silinsin mi? Eşyaları, görevleri ve kurdukları geri gelmez.`, Parent = p })
	K.dugme("Vazgeç", { Position = U2(0, 20, 1, -62), Size = U2(0.5, -26, 0, 46), Parent = p }, function()
		f:Destroy()
	end, "yan")
	K.dugme("Sil", { Position = U2(0.5, 6, 1, -62), Size = U2(0.5, -26, 0, 46), Parent = p }, function()
		I.iste("sil", no)
		f:Destroy()
	end, "kirmizi")
end
local function ciz()
	local h = I.hesap
	if not h then
		return
	end
	K.temizle(yuvaL)
	K.dugmeYazi(modD, if h.eglence then "Maceraya dön" else "Eğlence modu")
	if h.eglence then
		altY.Text = "Eğlence modu: ölümsüzlük, uçuş, her eşya, her dev, istediğin hava ve ay. Burada oynadıkların kaydedilmez."
		sinifAc(1)
		geriD.Visible = false
		return
	end
	altY.Text = if h.kayit then "Eğlence modu: her şeyin serbest olduğu, kaydedilmeyen deneme alanı." else "Kayıt sunucusuna şu an ulaşılamıyor. Oynayabilirsin ama ilerlemen saklanmayacak."
	altY.TextColor3 = if h.kayit then C.soluk else R("#ffb09a")
	for i = 1, 3 do
		local q = h.yuva[i]
		local f = K.kutu({ Size = U2(1, 0, 0, 80), LayoutOrder = i, Parent = yuvaL }, 0.4)
		if q then
			local s = I.Siniflar.Harita[q.cls] or I.Siniflar.Liste[1]
			K.cizgi(f, R(s.col), if h.son == i then 2.2 else 1.3, if h.son == i then 0 else 0.45)
			K.esya(s.kit[1][1], { AnchorPoint = V2(0, 0.5), Position = U2(0, 8, 0.5, 0), Size = U2(0, 54, 0, 54), Parent = f })
			K.yaz({ Position = U2(0, 70, 0, 11), Size = U2(1, -240, 0, 20), Font = K.f.orta, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = R(s.col), Text = s.name, Parent = f })
			K.yaz({ Position = U2(0, 70, 0, 32), Size = U2(1, -230, 0, 17), Font = K.f.orta, TextSize = 13, Text = `Seviye {q.lv}`, Parent = f })
			K.yaz({ Position = U2(0, 70, 0, 50), Size = U2(1, -230, 0, 16), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = C.soluk, Text = `{q.dev or 0} dev · {q.gece or 0} gece`, Parent = f })
			K.dugme("Sil", { AnchorPoint = V2(1, 0.5), Position = U2(1, -118, 0.5, 0), Size = U2(0, 50, 0, 44), Parent = f }, function()
				silOnay(i, q)
			end, "yan")
			K.dugme("Oyna", { AnchorPoint = V2(1, 0.5), Position = U2(1, -8, 0.5, 0), Size = U2(0, 104, 0, 54), Parent = f }, function()
				basla(i, nil)
			end)
		else
			K.cizgi(f, C.soluk, 1.2, 0.75)
			K.yaz({ Position = U2(0, 18, 0, 0), Size = U2(1, -200, 1, 0), Font = K.f.orta, TextSize = 14, TextColor3 = C.soluk, Text = "Boş yuva", Parent = f })
			K.dugme("Yeni kahraman", { AnchorPoint = V2(1, 0.5), Position = U2(1, -8, 0.5, 0), Size = U2(0, 160, 0, 50), Parent = f }, function()
				sinifAc(i)
			end, "yesil")
		end
	end
end
bekle = bekle
I.uzerine("hesap", ciz)

function M.ac()
	M.acik = true
	G.menu = true
	acT = os.clock()
	ekran.Enabled, tamE.Enabled = true, true
	pcall(function()
		game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)
end
--- karakter doğunca menüyü kapat
function M.kapat()
	if not M.acik then
		return
	end
	gecis(function()
		M.acik = false
		G.menu = false
		ekran.Enabled = false
		if avatar then
			avatar:Destroy()
			avatar = nil
		end
		local kam = workspace.CurrentCamera
		kam.CameraType = Enum.CameraType.Custom
		local hm = I.hum()
		if hm then
			kam.CameraSubject = hm
		end
		pcall(function()
			game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
		end)
		task.delay(0.6, function()
			tamE.Enabled = false
		end)
	end)
end
return M
