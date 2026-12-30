--!strict
-- Açılış ekranı: dünya kurulana dek görünür
local RF = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local TW = game:GetService("TweenService")
RF:RemoveDefaultLoadingScreen()
local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
local g = Instance.new("ScreenGui")
g.Name = "Yukleme"
g.IgnoreGuiInset = true
g.DisplayOrder = 100
g.ResetOnSpawn = false
local z = Instance.new("Frame")
z.Size = UDim2.fromScale(1, 1)
z.BackgroundColor3 = Color3.new(1, 1, 1)
z.BorderSizePixel = 0
z.Parent = g
local gr = Instance.new("UIGradient")
gr.Rotation = 90
gr.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 8, 24)), ColorSequenceKeypoint.new(0.55, Color3.fromRGB(44, 20, 38)), ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 58, 24)) })
gr.Parent = z
-- dişli ay
local ay = Instance.new("Frame")
ay.AnchorPoint = Vector2.new(0.5, 0.5)
ay.Position = UDim2.fromScale(0.5, 0.34)
ay.Size = UDim2.fromScale(0.36, 0.36)
ay.SizeConstraint = Enum.SizeConstraint.RelativeYY
ay.BackgroundColor3 = Color3.fromRGB(232, 206, 196)
ay.BorderSizePixel = 0
ay.Parent = z
local function yuv(o: GuiObject)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = o
end
yuv(ay)
local function parca(x: number, y: number, w: number, h: number, r: number, renk: Color3, yuvarlak: boolean): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.Rotation = r
	f.BackgroundColor3 = renk
	f.BorderSizePixel = 0
	f.Parent = ay
	if yuvarlak then
		yuv(f)
	end
	return f
end
local koyu = Color3.fromRGB(34, 12, 20)
for _, s in { -1, 1 } do
	local e = parca(0.5 + s * 0.2, 0.36, 0.2, 0.12, s * 16, koyu, true)
	local i = Instance.new("Frame")
	i.AnchorPoint = Vector2.new(0.5, 0.5)
	i.Position = UDim2.fromScale(0.5, 0.55)
	i.Size = UDim2.fromScale(0.42, 0.72)
	i.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
	i.BorderSizePixel = 0
	i.Parent = e
	yuv(i)
end
parca(0.5, 0.68, 0.62, 0.22, 0, koyu, true)
for i = 0, 6 do
	parca(0.27 + i * 0.077, 0.61, 0.05, 0.05, 45, Color3.fromRGB(255, 246, 232), false)
	parca(0.27 + i * 0.077, 0.755, 0.05, 0.05, 45, Color3.fromRGB(255, 246, 232), false)
end
local function yazi(t: string, y: number, h: number, renk: Color3, enb: number, f: Enum.Font): TextLabel
	local l = Instance.new("TextLabel")
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, y)
	l.Size = UDim2.fromScale(0.9, h)
	l.BackgroundTransparency = 1
	l.Font = f
	l.Text = t
	l.TextColor3 = renk
	l.TextScaled = true
	l.Parent = z
	local c = Instance.new("UITextSizeConstraint")
	c.MinTextSize, c.MaxTextSize = 12, enb
	c.Parent = l
	return l
end
yazi("DraBornSurvival", 0.62, 0.12, Color3.fromRGB(255, 214, 140), 72, Enum.Font.Fondamento)
local IPUCU = {
	"Gece olmadan bir ateş yak: hem ısıtır hem yemek pişirir.",
	"Kızaran halka darbenin geleceği yerdir. Halkadan çık, sonra vur.",
	"Yer dalgasının üstünden zıplayarak kurtulabilirsin.",
	"Usta Tezgâhı yanında daha çok şey üretirsin.",
	"Köylerde yaratık doğmaz. Yorulunca bir köye sığın.",
	"Tren altı istasyonu dolaşır. Durunca vagona yaklaş ve bin.",
	"Tam zamanında savunursan darbe geri teper.",
	"Yatak koyarsan doğum yerin orası olur, geceyi de atlatırsın.",
}
local ip = yazi(IPUCU[math.random(1, #IPUCU)], 0.75, 0.05, Color3.fromRGB(236, 214, 200), 20, Enum.Font.GothamMedium)
local cb = Instance.new("Frame")
cb.AnchorPoint = Vector2.new(0.5, 0.5)
cb.Position = UDim2.fromScale(0.5, 0.86)
cb.Size = UDim2.new(0.5, 0, 0, 12)
cb.BackgroundColor3 = Color3.fromRGB(24, 12, 20)
cb.BorderSizePixel = 0
cb.Parent = z
yuv(cb)
local dl = Instance.new("Frame")
dl.Size = UDim2.fromScale(0.03, 1)
dl.BackgroundColor3 = Color3.fromRGB(255, 160, 60)
dl.BorderSizePixel = 0
dl.Parent = cb
yuv(dl)
local ds = yazi("Dünya uyanıyor…", 0.91, 0.04, Color3.fromRGB(255, 200, 150), 16, Enum.Font.GothamMedium)
g.Parent = pg

task.spawn(function()
	local n = 0
	while g.Parent do
		task.wait(5)
		n += 1
		ip.Text = IPUCU[(n + math.random(0, 1)) % #IPUCU + 1]
	end
end)
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local basla = os.clock()
while true do -- ana köyün çevresi hazır olunca menü açılır, kalanı arkada sürer
	local h = workspace:GetAttribute("Hazir")
	local o = if type(h) == "number" then math.min(1, h / 0.12) else 0
	dl.Size = UDim2.fromScale(math.max(0.03, o), 1)
	ds.Text = `Dünya uyanıyor… %{math.floor(o * 100)}`
	if (o >= 1 and pg:GetAttribute("Istemci")) or os.clock() - basla > 45 then
		break
	end
	task.wait(0.1)
end
TW:Create(z, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
for _, q in z:GetDescendants() do
	if q:IsA("TextLabel") then
		TW:Create(q, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
	elseif q:IsA("Frame") then
		TW:Create(q, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
	end
end
task.wait(0.7)
g:Destroy()
