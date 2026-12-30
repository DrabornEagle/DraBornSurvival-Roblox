--!strict
-- Küçük harita ve dünya haritası
local I = require(script.Parent.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local K = require(script.Parent:WaitForChild("Kit") :: ModuleScript) :: any
local Run = game:GetService("RunService")
local y, C, R = K.y, K.renk, K.R
local U2, V2 = UDim2.new, Vector2.new
local FS = UDim2.fromScale
local TA = Enum.TextXAlignment
local D = I.D
local M = {}
local BOY = 4096 -- dünya eni
local SIM: { [string]: string } = { koy = "ev", arena = "dev", kamp = "gunes", kule = "goz", kemik = "ejder", rampa = "yuksel", durak = "pusula" }
local YAZ: { [string]: string } = { koy = "Köy", arena = "Dev arenası", kamp = "Kamp", kule = "Kule", kemik = "Ejder kemikleri", rampa = "Roket rampası", durak = "İstasyon" }

--- bir noktanın harita rengi
local yolG: { [number]: boolean } = {}
do
	for _, r in D.yollar do
		local dx, dz = r[3] - r[1], r[4] - r[2]
		local uz = math.sqrt(dx * dx + dz * dz)
		for i = 0, uz // 20 do
			local x, z = r[1] + dx * i * 20 / uz, r[2] + dz * i * 20 / uz
			yolG[(x // 24 + 200) * 1000 + z // 24 + 200] = true
		end
	end
end
local function renk(x: number, z: number): Color3
	local h, b = D.kolon(x, z)
	if h < 0 then
		return Color3.fromRGB(42, 110, 172):Lerp(Color3.fromRGB(24, 62, 120), math.clamp(-h / 50, 0, 1))
	end
	local m = I.Biyomlar[b + 1].map
	local h2 = D.kolon(x - 12, z - 12)
	local g = math.clamp(1 + (h - h2) * 0.035, 0.68, 1.3)
	if yolG[(x // 24 + 200) * 1000 + z // 24 + 200] then
		m = { 214, 184, 132 }
	end
	return Color3.fromRGB(math.min(255, m[1] * g), math.min(255, m[2] * g), math.min(255, m[3] * g))
end
M.renk = renk

-- ── küçük harita: 17×17 göz, her kare bir satırı yeniler ──
local N, GOZ = 17, 20
local kucuk: any = nil
function M.kucukKur(kok: Frame)
	local b = y("TextButton", { Name = "KucukHarita", Text = "", AutoButtonColor = false, AnchorPoint = V2(1, 0), Position = U2(1, -8, 0, 6), Size = U2(0, 100, 0, 100), BackgroundColor3 = C.koyu, BackgroundTransparency = 0.1, ClipsDescendants = true, Parent = kok })
	K.kose(b, 14)
	K.cizgi(b, C.cizgi, 2, 0.1)
	local ic = y("Frame", { AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = U2(1, 12, 1, 12), Parent = b })
	local kare = {}
	for j = 0, N - 1 do
		for i = 0, N - 1 do
			table.insert(kare, y("Frame", { Position = FS(i / N, j / N), Size = U2(1 / N, 1, 1 / N, 1), BackgroundTransparency = 0, BackgroundColor3 = C.koyu, Parent = ic }))
		end
	end
	local nok = {}
	for i = 1, 14 do
		local n = y("Frame", { AnchorPoint = V2(0.5, 0.5), Size = U2(0, 8, 0, 8), BackgroundTransparency = 0, Visible = false, ZIndex = 4, Parent = b })
		y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = n })
		K.cizgi(n, Color3.new(0, 0, 0), 1, 0.3)
		nok[i] = n
	end
	local ok = K.yaz({ AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = U2(0, 20, 0, 20), Font = K.f.kalin, TextSize = 17, TextXAlignment = TA.Center, Text = "▲", TextColor3 = Color3.new(1, 1, 1), ZIndex = 6, Parent = b })
	K.golge(ok, 1.8)
	local ku = K.yaz({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 1), Size = U2(0, 20, 0, 14), Font = K.f.kalin, TextSize = 12, TextXAlignment = TA.Center, Text = "K", TextColor3 = C.altin, ZIndex = 6, Parent = b })
	K.golge(ku, 1.4)
	K.basili(b, function()
		I.yay("panelac", "harita")
	end)
	kucuk = { b = b, ic = ic, kare = kare, nok = nok, ok = ok, cx = 1e9, cz = 1e9, s = 0 }
	I.uzerine("panel", function(ad)
		b.Visible = ad == nil
	end)
end
local birik = 0
Run.Heartbeat:Connect(function(dt)
	local q = kucuk
	if not q or not I.oyunda or not q.b.Visible then
		return
	end
	local p = I.yer()
	local cx, cz = p.X // GOZ, p.Z // GOZ
	if q.s == 0 and (cx ~= q.cx or cz ~= q.cz) or q.s > 0 and math.abs(cx - q.gx) + math.abs(cz - q.gz) > 6 then
		q.hx, q.hz, q.gx, q.gz = cx, cz, cx, cz
		q.s = 1
	end
	if q.s > 0 then
		-- iki satır hesapla, bitince hepsini birden göster
		if q.s == 1 then
			q.gx, q.gz, q.yeni = q.hx, q.hz, {}
		end
		for _ = 1, 2 do
			if q.s <= N then
				for i = 0, N - 1 do
					table.insert(q.yeni, renk((q.gx + i - N // 2) * GOZ + GOZ / 2, (q.gz + q.s - 1 - N // 2) * GOZ + GOZ / 2))
				end
				q.s += 1
			end
		end
		if q.s > N then
			for i, r in q.yeni do
				q.kare[i].BackgroundColor3 = r
			end
			q.cx, q.cz, q.s = q.gx, q.gz, 0
		end
	end
	birik += dt
	if birik < 0.05 then
		return
	end
	birik = 0
	-- kaydırma (ölçekle: piksel altı, akıcı)
	local w = 112
	if q.cx < 1e8 then
		local ox, oz = (q.cx + 0.5) * GOZ - p.X, (q.cz + 0.5) * GOZ - p.Z
		q.ic.Position = FS(0.5 + ox / (N * GOZ) * w / 100, 0.5 + oz / (N * GOZ) * w / 100)
	end
	local kam = workspace.CurrentCamera
	local h = I.hrp()
	local bk = if h then h.CFrame.LookVector else kam.CFrame.LookVector
	q.ok.Rotation = math.deg(math.atan2(bk.X, -bk.Z))
	local n = 0
	local function nokta(x: number, z: number, r: Color3, boy: number, kenar: boolean?)
		if n >= #q.nok then
			return
		end
		local dx, dz = (x - p.X) / (N * GOZ) * w, (z - p.Z) / (N * GOZ) * w
		if math.abs(dx) > 46 or math.abs(dz) > 46 then
			if not kenar then
				return
			end
			local m = 45 / math.max(math.abs(dx), math.abs(dz))
			dx, dz = dx * m, dz * m
		end
		n += 1
		local f = q.nok[n]
		f.Visible = true
		f.BackgroundColor3 = r
		f.Size = U2(0, boy, 0, boy)
		f.Position = U2(0.5, dx, 0.5, dz)
	end
	if I.gorevNokta then
		nokta(I.gorevNokta.X, I.gorevNokta.Z, C.altin, 11, true)
	end
	for e, v in I.canlar do
		local c = I.Canavarlar[v.tur]
		if v.k ~= "ol" and not (c and c.ai == "passive") then
			nokta(v.poz.X, v.poz.Z, if v.dev then R("#ff2a2a") else R("#ff6a5a"), if v.dev then 12 else 6, v.dev)
		end
		e = e
	end
	for _, o in game:GetService("Players"):GetPlayers() do
		if o ~= I.oyuncu and o.Character and o.Character.PrimaryPart then
			nokta(o.Character.PrimaryPart.Position.X, o.Character.PrimaryPart.Position.Z, R("#6fd0ff"), 8)
		end
	end
	for i = n + 1, #q.nok do
		q.nok[i].Visible = false
	end
end)

-- ── büyük harita ──
local tuval: Frame? = nil -- bir kez çizilir, saklanır
local function tuvalKur(): Frame
	if tuval then
		return tuval
	end
	local f = y("Frame", { Name = "Tuval", Size = FS(1, 1), BackgroundColor3 = Color3.fromRGB(24, 62, 120), BackgroundTransparency = 0 })
	tuval = f
	if I.Varlik.harita ~= "" then
		y("ImageLabel", { Size = FS(1, 1), Image = I.Varlik.harita, Parent = f })
		return f
	end
	-- yedek: yatay renk şeritleri
	task.spawn(function()
		local G = 64
		for j = 0, G - 1 do
			local i = 0
			while i < G do
				local r = renk((i + 0.5) / G * BOY - BOY / 2, (j + 0.5) / G * BOY - BOY / 2)
				local k = i + 1
				while k < G do
					local r2 = renk((k + 0.5) / G * BOY - BOY / 2, (j + 0.5) / G * BOY - BOY / 2)
					if math.abs(r2.R - r.R) + math.abs(r2.G - r.G) + math.abs(r2.B - r.B) > 0.09 then
						break
					end
					k += 1
				end
				y("Frame", { Position = FS(i / G, j / G), Size = U2((k - i) / G, 1, 1 / G, 1), BackgroundColor3 = r, BackgroundTransparency = 0, Parent = f })
				i = k
			end
			if j % 3 == 0 then
				task.wait()
			end
		end
	end)
	return f
end
local ben: any = nil
function M.panel(ic: Frame, b: Vector2)
	local boy = math.max(200, b.Y)
	local yak = 1
	local kap = y("ScrollingFrame", { Size = U2(0, math.min(boy * 1.45, b.X - 200), 1, 0), CanvasSize = U2(0, boy * 1.5, 0, boy * 1.5), ScrollBarThickness = 0, BackgroundColor3 = Color3.fromRGB(24, 62, 120), BackgroundTransparency = 0, ScrollingDirection = Enum.ScrollingDirection.XY, Active = true, Parent = ic })
	K.cizgi(kap, C.cizgi, 1.6, 0.3)
	local t = tuvalKur()
	local al = y("Frame", { Size = U2(0, boy * 1.5, 0, boy * 1.5), Parent = kap })
	t.Parent = al
	local ust = y("Frame", { Name = "Ust", Size = FS(1, 1), ZIndex = 3, Parent = al })
	local sag = K.kutu({ AnchorPoint = V2(1, 0), Position = U2(1, 0, 0, 0), Size = U2(1, -math.min(boy * 1.45, b.X - 200) - 10, 1, 0), Parent = ic }, 0.55)
	local lis = K.liste({ Position = U2(0, 10, 0, 8), Size = U2(1, -14, 1, -108), Parent = sag }, 5)
	local function bilgi(s: any?)
		K.temizle(lis)
		if not s then
			K.yaz({ Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 13, TextColor3 = C.soluk, Text = "Bir işarete dokun. Gri yerleri henüz keşfetmedin; yanına gidince açılır.", Parent = lis })
			local n = 0
			for _, q in D.yerler do
				if I.c.seen[q.key] then
					n += 1
				end
			end
			K.yaz({ Size = U2(1, 0, 0, 22), LayoutOrder = 2, Font = K.f.orta, TextSize = 14, TextColor3 = C.altin, Text = `Keşif: {n}/{#D.yerler}`, Parent = lis })
			return
		end
		local g = I.c.seen[s.key]
		local p = I.yer()
		local uz = (Vector3.new(s.x, 0, s.z) - Vector3.new(p.X, 0, p.Z)).Magnitude
		local l = { { if g then s.ad else "Keşfedilmedi", C.altin, 17, K.f.kalin }, { `{YAZ[s.tip]} · {I.Biyomlar[D.iklim(s.x, s.z) + 1].name}`, C.soluk, 13, K.f.ince }, { K.uzak(uz) .. " uzakta", C.yazi, 14, K.f.orta } }
		if s.dev and g then
			local d = I.Devler[s.dev]
			table.insert(l, { `{d.name}, {d.title}\nÖnerilen seviye {d.lv}`, R(d.col), 13, K.f.orta })
		end
		for i, q in l do
			K.yaz({ Size = U2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i, TextWrapped = true, Text = q[1], TextColor3 = q[2], TextSize = q[3], Font = q[4], Parent = lis })
		end
	end
	bilgi(nil)
	local isler: { any } = {}
	local function yer(x: number, z: number): UDim2
		return FS(x / BOY + 0.5, z / BOY + 0.5)
	end
	-- demiryolu
	local H = D.hat
	for i = 1, H.n, 6 do
		y("Frame", { AnchorPoint = V2(0.5, 0.5), Position = yer(H.X[i], H.Z[i]), Size = U2(0, 3, 0, 3), BackgroundColor3 = R("#3a2a26"), BackgroundTransparency = 0.1, ZIndex = 3, Parent = ust })
	end
	for _, s in D.yerler do
		local g = I.c.seen[s.key]
		local cap = if s.tip == "koy" or s.tip == "arena" then 34 else 26
		local d = y("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = V2(0.5, 0.5), Position = yer(s.x, s.z), Size = U2(0, 40, 0, 40), ZIndex = if g then 5 else 4, Parent = ust })
		local c = y("Frame", { AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = U2(0, cap, 0, cap), BackgroundColor3 = if g then C.zemin else R("#4a4654"), BackgroundTransparency = 0.12, ZIndex = 4, Parent = d })
		y("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = c })
		K.cizgi(c, if g then (if s.tip == "arena" then C.kirmizi elseif s.tip == "koy" then C.altin else C.cizgi) else R("#8a8494"), 1.6, 0.1)
		if g then
			K.simge(SIM[s.tip] or "goz", { AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = FS(0.74, 0.74), ZIndex = 5, Parent = c })
		else
			K.yaz({ Size = FS(1, 1), Font = K.f.kalin, TextSize = 15, TextXAlignment = TA.Center, Text = "?", TextColor3 = C.soluk, ZIndex = 5, Parent = c })
		end
		if g and s.tip == "koy" then
			local l = K.yaz({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 1, -4), Size = U2(0, 120, 0, 14), Font = K.f.orta, TextSize = 12, TextXAlignment = TA.Center, Text = s.ad, ZIndex = 9, Parent = d })
			K.golge(l, 1.4)
		end
		d.Activated:Connect(function()
			I.yay("ses", "click")
			bilgi(s)
		end)
	end
	local gn = K.yaz({ AnchorPoint = V2(0.5, 1), Size = U2(0, 60, 0, 40), Font = K.f.kalin, TextSize = 30, TextXAlignment = TA.Center, Text = "▼", TextColor3 = C.altin, Visible = false, ZIndex = 7, Parent = ust })
	K.golge(gn, 2)
	local tr = K.yaz({ AnchorPoint = V2(0.5, 0.5), Size = U2(0, 26, 0, 26), TextSize = 19, TextXAlignment = TA.Center, Text = "🚂", ZIndex = 6, Parent = ust })
	local ok = K.yaz({ AnchorPoint = V2(0.5, 0.5), Size = U2(0, 28, 0, 28), Font = K.f.kalin, TextSize = 24, TextXAlignment = TA.Center, Text = "▲", TextColor3 = Color3.new(1, 1, 1), ZIndex = 8, Parent = ust })
	K.golge(ok, 2.4)
	ben = { ok = ok, tr = tr, gn = gn, yer = yer }
	local function ortala()
		local p = I.yer()
		local s = boy * 1.5 * yak
		al.Size, kap.CanvasSize = U2(0, s, 0, s), U2(0, s, 0, s)
		local ol = K.olcek()
		local gx, gz = kap.AbsoluteWindowSize.X, kap.AbsoluteWindowSize.Y
		kap.CanvasPosition = V2(math.clamp((p.X / BOY + 0.5) * s * ol - gx / 2, 0, math.max(0, s * ol - gx)), math.clamp((p.Z / BOY + 0.5) * s * ol - gz / 2, 0, math.max(0, s * ol - gz)))
	end
	K.dugme("Yakınlaş", { AnchorPoint = V2(0, 1), Position = U2(0, 10, 1, -54), Size = U2(1, -20, 0, 42), Parent = sag }, function()
		yak = if yak >= 2.4 then 0.7 else yak * 1.55
		ortala()
	end, "yan")
	K.dugme("Beni bul", { AnchorPoint = V2(0, 1), Position = U2(0, 10, 1, -8), Size = U2(1, -20, 0, 42), Parent = sag }, ortala)
	task.defer(ortala)
	isler = isler
end
I.uzerine("panel", function(ad)
	if ad ~= "harita" then
		if tuval then
			tuval.Parent = nil
		end
		ben = nil
	end
end)
Run.Heartbeat:Connect(function()
	if ben and ben.ok.Parent then
		local p = I.yer()
		local h = I.hrp()
		ben.ok.Position = ben.yer(p.X, p.Z)
		if h then
			ben.ok.Rotation = math.deg(math.atan2(h.CFrame.LookVector.X, -h.CFrame.LookVector.Z))
		end
		local t = D.hat.yer((D.hat.tren(I.zaman())))
		ben.tr.Position = ben.yer(t.X, t.Z)
		ben.gn.Visible = I.gorevNokta ~= nil
		if I.gorevNokta then
			ben.gn.Position = ben.yer(I.gorevNokta.X, I.gorevNokta.Z)
		end
	end
end)
return M
