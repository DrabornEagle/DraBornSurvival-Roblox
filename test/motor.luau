-- Roblox motorunun küçük bir taklidi: oyunun betiklerini Studio olmadan çalıştırıp hataları yakalar (Lune)
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbxHam = require("@lune/roblox")
-- Lune'un CFrame.lookAt hesabı Roblox'unkinden farklı (yanlış eksen); Roblox tanımıyla değiştir
local rbx: any = setmetatable({}, { __index = rbxHam, __iter = function()
	return next, rbxHam
end })
do
	local CF, V = rbxHam.CFrame, rbxHam.Vector3
	local function yone(p, yon, ust)
		local ar = -yon.Unit
		local sag = (ust or V.new(0, 1, 0)):Cross(ar)
		if sag.Magnitude < 1e-5 then
			sag = V.new(0, 0, 1):Cross(ar)
			if sag.Magnitude < 1e-5 then
				sag = V.new(1, 0, 0)
			end
		end
		sag = sag.Unit
		return CF.fromMatrix(p, sag, ar:Cross(sag), ar)
	end
	rbx.CFrame = setmetatable({
		lookAt = function(a, b, u)
			return yone(a, b - a, u)
		end,
		lookAlong = yone,
		new = function(...)
			if select("#", ...) == 2 then
				local a, b = ...
				return yone(a, b - a)
			end
			return CF.new(...)
		end,
	}, { __index = CF })
end
local process = require("@lune/process")
local M = {}
local gercek = os.clock
M.t = 1000
M.hatalar = {} :: { [string]: number }
M.uyarilar = {} :: { [string]: number }

-- ── olay ──
local function Olay()
	local s = { l = {}, b = {} }
	function s:Connect(f)
		local c = { Connected = true, f = f }
		function c:Disconnect()
			c.Connected = false
			local i = table.find(s.l, c)
			if i then
				table.remove(s.l, i)
			end
		end
		table.insert(s.l, c)
		return c
	end
	function s:Once(f)
		local c
		c = s:Connect(function(...)
			c:Disconnect()
			f(...)
		end)
		return c
	end
	function s:Wait()
		table.insert(s.b, coroutine.running())
		return coroutine.yield()
	end
	s.ConnectParallel = s.Connect
	return s
end
M.Olay = Olay
local uyuyan = {}
local kuyruk = {}
local function hata(co, e)
	local iz = debug.traceback(co, tostring(e))
	local k = tostring(e)
	M.hatalar[k] = (M.hatalar[k] or 0) + 1
	if M.hatalar[k] == 1 then
		print("✗ HATA: " .. iz)
	end
end
local function sur(co, ...)
	if coroutine.status(co) == "dead" then
		return
	end
	local r = table.pack(coroutine.resume(co, ...))
	if not r[1] then
		hata(co, r[2])
	end
end
M.sur = sur
local function at(s, ...)
	for _, c in table.clone(s.l) do
		if c.Connected then
			sur(coroutine.create(c.f), ...)
		end
	end
	local b = s.b
	s.b = {}
	for _, co in b do
		sur(co, ...)
	end
end
M.at = at
local task = {}
function task.wait(n)
	local co = coroutine.running()
	local t0 = M.t
	table.insert(uyuyan, { M.t + math.max(n or 0, 1 / 60), co })
	coroutine.yield()
	return M.t - t0
end
function task.spawn(f, ...)
	local co = if type(f) == "thread" then f else coroutine.create(f)
	sur(co, ...)
	return co
end
function task.defer(f, ...)
	local co = coroutine.create(f)
	table.insert(kuyruk, { co, ... })
	return co
end
function task.delay(n, f, ...)
	local a = table.pack(...)
	local co = coroutine.create(function()
		f(table.unpack(a, 1, a.n))
	end)
	table.insert(uyuyan, { M.t + math.max(n or 0, 1 / 60), co })
	return co
end
function task.cancel(co)
	for i, u in uyuyan do
		if u[2] == co then
			table.remove(uyuyan, i)
			break
		end
	end
	pcall(coroutine.close, co)
end
M.task = task

-- ── nesne taklidi: ağaç, olaylar ve öznitelikler burada; üye adları Lune'un Roblox veritabanıyla doğrulanır ──
M.args = process.args
local yol = process.args[1] or "/tmp/oyun.rbxl"
local V3, CF = rbx.Vector3, rbx.CFrame
local N = {} -- vekil → kayıt
local MT = {}
local METOT = {} -- ad → { {sınıf, işlev} }
local ILK = {} -- ad → { {sınıf, ilk değer} }
local OLAY = {} -- ad → { sınıf }
local isaOn = {}
local function isa(d, s)
	local k = d.s .. ">" .. s
	local v = isaOn[k]
	if v == nil then
		v = d.s == s or s == "Instance" or d.lu:IsA(s)
		isaOn[k] = v
	end
	return v
end
local YENI = { -- Lune veritabanından yeni olan sınıflar: yerine en yakını doğrulanır
	UIShadow = "UIStroke",
}
local function vekil(lu, sinif)
	local p = setmetatable({}, MT)
	N[p] = { lu = lu, s = sinif, ad = lu.Name, ch = {}, at = {}, tag = {}, pr = {}, ev = {} }
	return p
end
local Instance = {}
function Instance.new(s, ust)
	local p = vekil(rbx.Instance.new(YENI[s] or s), s)
	N[p].ad = s
	if ust then
		p.Parent = ust
	end
	return p
end
M.Instance = Instance
local function olayAl(p, ad)
	local e = N[p].ev
	if not e[ad] then
		e[ad] = Olay()
	end
	return e[ad]
end
M.olay = olayAl
local function olayVar(p, ad, ...)
	local e = N[p].ev[ad]
	if e then
		at(e, ...)
	end
end
local function altlar(p, o)
	for _, c in N[p].ch do
		table.insert(o, c)
		altlar(c, o)
	end
	return o
end
local game, CS
local function icinde(p)
	while p do
		if p == game then
			return true
		end
		p = N[p].ust
	end
	return false
end
local function etiketOlay(p, tur)
	if CS then
		for t in N[p].tag do
			olayVar(CS, tur .. t, p)
		end
	end
end
local function ustAta(p, u)
	local d = N[p]
	local e = d.ust
	if e == u then
		return
	end
	if d.yok and u then
		error(`{d.ad}: yok edilmiş nesnenin Parent'ı değiştirilemez`)
	end
	local vardi = e and icinde(p)
	if e then
		local l = N[e].ch
		table.remove(l, table.find(l, p))
		olayVar(e, "ChildRemoved", p)
		if vardi then
			local q = e
			while q do
				olayVar(q, "DescendantRemoving", p)
				q = N[q].ust
			end
		end
	end
	d.ust = u
	if u then
		if N[u] == nil then
			error("Parent bir nesne olmalı")
		end
		table.insert(N[u].ch, p)
		olayVar(u, "ChildAdded", p)
		local var = icinde(u)
		if var then
			local l = altlar(p, { p })
			local q = u
			while q do
				if N[q].ev.DescendantAdded then
					for _, c in l do
						olayVar(q, "DescendantAdded", c)
					end
				end
				q = N[q].ust
			end
			if not vardi then
				for _, c in l do
					if next(N[c].tag) then
						etiketOlay(c, "T+")
					end
				end
			end
		end
	elseif vardi then
		for _, c in altlar(p, { p }) do
			if next(N[c].tag) then
				etiketOlay(c, "T-")
			end
		end
	end
	olayVar(p, "AncestryChanged", p, u)
	olayVar(p, "P:Parent")
end
local TEMEL = {}
function TEMEL.GetChildren(p)
	return table.clone(N[p].ch)
end
function TEMEL.GetDescendants(p)
	return altlar(p, {})
end
function TEMEL.FindFirstChild(p, ad, alt)
	assert(type(ad) == "string", "FindFirstChild ad ister")
	for _, c in N[p].ch do
		if N[c].ad == ad then
			return c
		end
	end
	if alt then
		for _, c in N[p].ch do
			local r = TEMEL.FindFirstChild(c, ad, true)
			if r then
				return r
			end
		end
	end
	return nil
end
function TEMEL.FindFirstChildOfClass(p, s)
	for _, c in N[p].ch do
		if N[c].s == s then
			return c
		end
	end
	return nil
end
function TEMEL.FindFirstChildWhichIsA(p, s, alt)
	for _, c in N[p].ch do
		if isa(N[c], s) then
			return c
		end
		if alt then
			local r = TEMEL.FindFirstChildWhichIsA(c, s, true)
			if r then
				return r
			end
		end
	end
	return nil
end
function TEMEL.FindFirstAncestor(p, ad)
	local q = N[p].ust
	while q do
		if N[q].ad == ad then
			return q
		end
		q = N[q].ust
	end
	return nil
end
function TEMEL.FindFirstAncestorWhichIsA(p, s)
	local q = N[p].ust
	while q do
		if isa(N[q], s) then
			return q
		end
		q = N[q].ust
	end
	return nil
end
function TEMEL.FindFirstAncestorOfClass(p, s)
	local q = N[p].ust
	while q do
		if N[q].s == s then
			return q
		end
		q = N[q].ust
	end
	return nil
end
function TEMEL.IsA(p, s)
	return isa(N[p], s)
end
function TEMEL.IsDescendantOf(p, u)
	local q = N[p].ust
	while q do
		if q == u then
			return true
		end
		q = N[q].ust
	end
	return false
end
function TEMEL.IsAncestorOf(p, u)
	return TEMEL.IsDescendantOf(u, p)
end
function TEMEL.GetFullName(p)
	local s = N[p].ad
	local q = N[p].ust
	while q and q ~= game do
		s = N[q].ad .. "." .. s
		q = N[q].ust
	end
	return s
end
function TEMEL.Destroy(p)
	if N[p].yok then
		return
	end
	olayVar(p, "Destroying")
	for _, c in table.clone(N[p].ch) do
		TEMEL.Destroy(c)
	end
	ustAta(p, nil)
	N[p].yok = true
	N[p].ev = {}
end
function TEMEL.ClearAllChildren(p)
	for _, c in table.clone(N[p].ch) do
		TEMEL.Destroy(c)
	end
end
function TEMEL.GetAttribute(p, k)
	return N[p].at[k]
end
function TEMEL.GetAttributes(p)
	return table.clone(N[p].at)
end
function TEMEL.SetAttribute(p, k, v)
	assert(type(k) == "string" and k:match("^[%w_]+$"), "öznitelik adı geçersiz: " .. tostring(k))
	local t = typeof(v)
	if t == "table" or t == "function" then
		error("öznitelik bu türü taşıyamaz: " .. t .. " (" .. k .. ")")
	end
	if N[p].at[k] ~= v then
		N[p].at[k] = v
		olayVar(p, "A:" .. k)
		olayVar(p, "AttributeChanged", k)
	end
end
function TEMEL.AddTag(p, t)
	if not N[p].tag[t] then
		N[p].tag[t] = true
		if CS and icinde(p) then
			olayVar(CS, "T+" .. t, p)
		end
	end
end
function TEMEL.RemoveTag(p, t)
	if N[p].tag[t] then
		N[p].tag[t] = nil
		if CS and icinde(p) then
			olayVar(CS, "T-" .. t, p)
		end
	end
end
function TEMEL.HasTag(p, t)
	return N[p].tag[t] == true
end
function TEMEL.GetTags(p)
	local o = {}
	for t in N[p].tag do
		table.insert(o, t)
	end
	return o
end
function TEMEL.GetPropertyChangedSignal(p, ad)
	return olayAl(p, "P:" .. ad)
end
function TEMEL.GetAttributeChangedSignal(p, ad)
	return olayAl(p, "A:" .. ad)
end
function TEMEL.Clone(p)
	local es = {}
	local function kop(q)
		local d = N[q]
		local c = Instance.new(d.s)
		local e = N[c]
		e.ad = d.ad
		e.pr = table.clone(d.pr)
		e.at = table.clone(d.at)
		e.tag = table.clone(d.tag)
		es[q] = c
		for _, x in d.ch do
			local y = kop(x)
			N[y].ust = c
			table.insert(e.ch, y)
		end
		return c
	end
	local r = kop(p)
	for _, c in es do
		for k, v in N[c].pr do
			if es[v] then
				N[c].pr[k] = es[v]
			end
		end
	end
	return r
end
function TEMEL.WaitForChild(o, ad, sure)
	local c = TEMEL.FindFirstChild(o, ad)
	local t0 = M.t
	while not c do
		if M.t - t0 > (sure or 60) then
			if not sure then
				error(`WaitForChild sonsuz bekliyor: {TEMEL.GetFullName(o)}.{ad}`)
			end
			return nil
		end
		task.wait(0.05)
		c = TEMEL.FindFirstChild(o, ad)
	end
	return c
end
local function ara(l, d)
	if l then
		for _, q in l do
			if isa(d, q[1]) then
				return q
			end
		end
	end
	return nil
end
local varsay = {}
MT.__index = function(p, k)
	local d = N[p]
	if k == "Name" then
		return d.ad
	elseif k == "Parent" then
		return d.ust
	elseif k == "ClassName" then
		return d.s
	end
	local v = d.pr[k]
	if v ~= nil then
		if v == "\0nil" then
			return nil
		end
		return v
	end
	if k == "Position" and isa(d, "BasePart") then
		return p.CFrame.Position
	elseif k == "Orientation" and isa(d, "BasePart") then
		return V3.zero
	elseif k == "WorldPosition" or k == "WorldCFrame" then
		local c = d.ust.CFrame * (p.CFrame)
		return if k == "WorldCFrame" then c else c.Position
	end
	local m = TEMEL[k]
	if m then
		return m
	end
	local q = ara(METOT[k], d)
	if q then
		return q[2]
	end
	if ara(OLAY[k], d) then
		return olayAl(p, k)
	end
	q = ara(ILK[k], d)
	if q then
		return if type(q[2]) == "function" then q[2](p) else q[2]
	end
	local a = d.s .. "." .. k
	local on = varsay[a]
	if on == nil or d.lu ~= nil and d.yuklu then
		local ok, r = pcall(function()
			return d.lu[k]
		end)
		if ok and type(r) ~= "function" and typeof(r) ~= "Instance" then
			if r == nil then
				on = { nil }
			else
				on = { r }
			end
		elseif ok then
			on = false
		elseif tostring(r):find("missing default") then
			on = { nil }
		else
			on = false
		end
		if not d.yuklu then
			varsay[a] = on
		end
	end
	if on then
		return on[1]
	end
	local c = TEMEL.FindFirstChild(p, k)
	if c then
		return c
	end
	error(`{k} geçerli bir üye değil: {d.s} "{TEMEL.GetFullName(p)}"`, 2)
end
local dogru = {}
MT.__newindex = function(p, k, v)
	local d = N[p]
	if k == "Parent" then
		ustAta(p, v)
		return
	elseif k == "Name" then
		d.ad = v
		return
	end
	if isa(d, "BasePart") then
		if k == "Position" then
			k, v = "CFrame", p.CFrame.Rotation + v
		elseif k == "Orientation" then
			k, v = "CFrame", CF.new(p.CFrame.Position) * CF.Angles(math.rad(v.X), math.rad(v.Y), math.rad(v.Z))
		end
	end
	if k == "CFrame" then
		local q = v.Position
		if q ~= q then
			error(`{TEMEL.GetFullName(p)}: CFrame NaN`, 2)
		end
	end
	if typeof(v) == "number" and v ~= v then
		error(`{TEMEL.GetFullName(p)}.{k}: NaN`, 2)
	end
	local a = d.s .. "." .. k
	if not (N[v] or v == nil or ara(ILK[k], d)) then
		local t = typeof(v)
		if dogru[a] ~= t then -- her üye ve tür bir kez doğrulanır
			local ok, h = pcall(function()
				d.lu[k] = v
			end)
			if not ok and not M.serbest[a] then
				error(`{a} = {tostring(v)} ({t}): {h}`, 2)
			end
			dogru[a] = t
		end
	end
	local es = d.pr[k]
	d.pr[k] = if v == nil then "\0nil" else v
	if d.ev["P:" .. k] and es ~= v then
		olayVar(p, "P:" .. k)
	end
	if d.ev.Changed and es ~= v then
		olayVar(p, "Changed", k)
	end
end
MT.__tostring = function(p)
	return N[p].ad
end
M.serbest = {} -- Lune'un tanımadığı yeni özellikler
local typeofG = typeof
local function typeof(v)
	return if N[v] then "Instance" else typeofG(v)
end
local function yontem(s, ad, f)
	METOT[ad] = METOT[ad] or {}
	table.insert(METOT[ad], 1, { s, f })
end
M.yontem = yontem
local function ozellik(s, ad, ilk)
	ILK[ad] = ILK[ad] or {}
	table.insert(ILK[ad], 1, { s, ilk })
end
M.ozellik = ozellik
-- yeri yükle
do
	local function yukle(lu, ust)
		local p = vekil(lu, lu.ClassName)
		N[p].yuklu = true
		N[p].at = lu:GetAttributes()
		if ust then
			N[p].ust = ust
			table.insert(N[ust].ch, p)
		end
		for _, c in lu:GetChildren() do
			yukle(c, p)
		end
		return p
	end
	game = yukle(rbx.deserializePlace(fs.readFile(yol)), nil)
end
M.game = game
yontem("DataModel", "GetService", function(g, ad)
	for _, c in N[g].ch do
		if N[c].s == ad then
			return c
		end
	end
	local p = Instance.new(ad)
	N[p].ust = g
	table.insert(N[g].ch, p)
	return p
end)
yontem("DataModel", "FindService", function(g, ad)
	return g:GetService(ad)
end)
for _, s in { "ReplicatedFirst", "TweenService", "GuiService", "ContextActionService" } do
	pcall(function()
		game:GetService(s)
	end)
end
CS = game:GetService("CollectionService")
local workspace = game:GetService("Workspace")
M.workspace = workspace
if not workspace:FindFirstChildOfClass("Terrain") then
	local t = Instance.new("Terrain")
	t.Parent = workspace
end
if not workspace:FindFirstChildOfClass("Camera") then
	local c = Instance.new("Camera")
	c.Name = "Camera"
	c.Parent = workspace
end
local OLAYLAR = {
	Instance = { "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving", "Destroying", "AncestryChanged", "AttributeChanged", "Changed" },
	RemoteEvent = { "OnServerEvent", "OnClientEvent" }, UnreliableRemoteEvent = { "OnServerEvent", "OnClientEvent" },
	Players = { "PlayerAdded", "PlayerRemoving" }, Player = { "CharacterAdded", "CharacterRemoving", "Chatted", "Idled" },
	RunService = { "Heartbeat", "Stepped", "RenderStepped", "PreSimulation", "PreRender", "PreAnimation", "PostSimulation" },
	Humanoid = { "Died", "Jumping", "StateChanged", "Running", "FreeFalling", "HealthChanged", "Touched" },
	ProximityPromptService = { "PromptTriggered", "PromptShown", "PromptHidden", "PromptButtonHoldBegan", "PromptButtonHoldEnded" },
	ProximityPrompt = { "Triggered", "PromptShown", "PromptHidden" }, GuiButton = { "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up" },
	GuiObject = { "InputBegan", "InputEnded", "InputChanged", "MouseEnter", "MouseLeave", "TouchTap" }, TextBox = { "FocusLost", "Focused" },
	UserInputService = { "InputBegan", "InputEnded", "InputChanged", "JumpRequest", "LastInputTypeChanged", "TouchStarted", "TouchEnded", "TouchMoved", "TouchTapInWorld", "WindowFocused", "WindowFocusReleased" },
	BasePart = { "Touched", "TouchEnded" }, Sound = { "Ended", "Loaded" }, DataModel = { "Loaded" }, TeleportService = { "TeleportInitFailed" },
}
for sinif, l in OLAYLAR do
	for _, ad in l do
		OLAY[ad] = OLAY[ad] or {}
		table.insert(OLAY[ad], { sinif })
	end
end
local function pivot(m)
	if m:IsA("BasePart") then
		return m.CFrame
	end
	local pp = m.PrimaryPart
	if pp then
		return pp.CFrame
	end
	if N[m].piv then
		return N[m].piv
	end
	local b = m:FindFirstChildWhichIsA("BasePart", true)
	return if b then b.CFrame else CF.new()
end
yontem("PVInstance", "GetPivot", pivot)
yontem("PVInstance", "PivotTo", function(m, cf)
	if cf.Position ~= cf.Position then
		error("PivotTo NaN")
	end
	if m:IsA("BasePart") then
		m.CFrame = cf
		return
	end
	local r = cf * pivot(m):Inverse()
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame = r * p.CFrame
		end
	end
	if not m.PrimaryPart then
		N[m].piv = cf
	end
end)
yontem("Model", "GetExtentsSize", function(m)
	return rbx.Vector3.new(6, 6, 6)
end)
yontem("Model", "GetBoundingBox", function(m)
	return pivot(m), rbx.Vector3.new(6, 6, 6)
end)
yontem("Model", "ScaleTo", function() end)
yontem("Model", "GetScale", function()
	return 1
end)
yontem("BasePart", "GetMass", function()
	return 1
end)
yontem("BasePart", "SetNetworkOwner", function() end)
yontem("BasePart", "ApplyImpulse", function() end)
ozellik("BasePart", "AssemblyLinearVelocity", rbx.Vector3.zero)
ozellik("BasePart", "AssemblyAngularVelocity", rbx.Vector3.zero)
ozellik("Humanoid", "MoveDirection", rbx.Vector3.zero)
ozellik("Humanoid", "FloorMaterial", function()
	return rbx.Enum.Material.Grass
end)
ozellik("Humanoid", "Jump", false)
ozellik("Humanoid", "Sit", false)
ozellik("Player", "Character", function() return nil end)
ozellik("Player", "UserId", 77)
ozellik("Player", "AccountAge", 77)
ozellik("RemoteFunction", "OnServerInvoke", function() return nil end)
ozellik("Player", "DisplayName", "Kaşif")
ozellik("Players", "LocalPlayer", function()
	return M.oyuncu
end)
ozellik("Workspace", "CurrentCamera", function(o)
	return o:FindFirstChildOfClass("Camera")
end)
ozellik("Camera", "ViewportSize", rbx.Vector2.new(844, 390))
ozellik("GuiObject", "AbsoluteSize", rbx.Vector2.new(200, 100))
ozellik("GuiObject", "AbsolutePosition", rbx.Vector2.new(0, 0))
ozellik("GuiObject", "AbsoluteRotation", 0)
ozellik("UIListLayout", "AbsoluteContentSize", rbx.Vector2.new(200, 100))
ozellik("UIGridLayout", "AbsoluteContentSize", rbx.Vector2.new(200, 100))
ozellik("ScreenGui", "AbsoluteSize", rbx.Vector2.new(844, 390))
ozellik("Motor6D", "Transform", rbx.CFrame.new())
ozellik("DataModel", "PrivateServerId", "")
ozellik("DataModel", "PrivateServerOwnerId", 0)
ozellik("DataModel", "PlaceId", 1)
ozellik("DataModel", "GameId", 1)
ozellik("DataModel", "JobId", "x")
ozellik("ProximityPrompt", "Style", rbx.Enum.ProximityPromptStyle.Default)
ozellik("UserInputService", "TouchEnabled", true)
ozellik("UserInputService", "KeyboardEnabled", false)
ozellik("UserInputService", "GamepadEnabled", false)
ozellik("UserInputService", "PreferredInput", function() return nil end)
ozellik("Sound", "IsPlaying", false)
ozellik("Sound", "IsLoaded", true)
ozellik("Sound", "TimeLength", 3)
ozellik("RunService", "ClientGitHash", "")
-- can: ölüm olayı kare başında yoklanır
M.insan = {}
function M.canYokla()
	for i = #M.insan, 1, -1 do
		local h = M.insan[i]
		if not h.Parent then
			table.remove(M.insan, i)
		elseif h.Health <= 0 then
			table.remove(M.insan, i)
			at(olayAl(h, "Died"))
		end
	end
end
yontem("Humanoid", "SetStateEnabled", function() end)
yontem("Humanoid", "ChangeState", function() end)
yontem("Humanoid", "GetState", function()
	return rbx.Enum.HumanoidStateType.Running
end)
yontem("Humanoid", "Move", function() end)
yontem("Humanoid", "EquipTool", function() end)
yontem("Humanoid", "UnequipTools", function() end)
yontem("Animator", "LoadAnimation", function()
	local z = { Length = 0.6, IsPlaying = false, Priority = nil, Looped = false, Speed = 1, WeightCurrent = 1, TimePosition = 0, Stopped = Olay() }
	function z:Play() end
	function z:Stop() end
	function z:AdjustSpeed() end
	function z:AdjustWeight() end
	function z:Destroy() end
	return z
end)
yontem("Animator", "GetPlayingAnimationTracks", function()
	return {}
end)
yontem("DataModel", "IsLoaded", function()
	return true
end)
yontem("DataModel", "BindToClose", function(_, f)
	M.kapan = f
end)
yontem("RunService", "IsStudio", function()
	return false
end)
yontem("RunService", "IsClient", function()
	return M.taraf == "istemci"
end)
yontem("RunService", "IsServer", function()
	return M.taraf ~= "istemci"
end)
yontem("RunService", "BindToRenderStep", function(_, ad, _, f)
	M.kareF = M.kareF or {}
	M.kareF[ad] = f
end)
yontem("RunService", "UnbindFromRenderStep", function(_, ad)
	if M.kareF then
		M.kareF[ad] = nil
	end
end)
yontem("Workspace", "GetServerTimeNow", function()
	return 1.8e9 + M.t
end)
yontem("Workspace", "BulkMoveTo", function(_, p, c)
	for i, q in p do
		q.CFrame = c[i]
	end
end)
yontem("Workspace", "GetPartBoundsInRadius", function()
	return {}
end)
yontem("Workspace", "GetPartBoundsInBox", function()
	return {}
end)
yontem("Terrain", "WriteVoxels", function(_, _, _, a, b)
	M.voksel = (M.voksel or 0) + #a * #a[1] * #a[1][1]
	assert(#a == #b)
end)
yontem("Terrain", "WriteVoxelChannels", function(_, _, _, k)
	M.voksel = (M.voksel or 0) + #k.SolidOccupancy * #k.SolidOccupancy[1] * 64
	assert(#k.SolidMaterialIndex == #k.LiquidOccupancy)
end)
yontem("Terrain", "FillBall", function() end)
yontem("Terrain", "FillBlock", function() end)
yontem("Terrain", "SetMaterialSlot", function() end)
yontem("Terrain", "SetMaterialColor", function() end)
yontem("Terrain", "ReadVoxels", function()
	return {}, {}
end)
yontem("Terrain", "WorldToCell", function(_, p)
	return p / 4
end)
-- yere ışın: yalnız arazi yüksekliği
yontem("Workspace", "Raycast", function(_, o, d)
	local D = M.D
	if not D then
		return nil
	end
	local V3 = rbx.Vector3.new
	if d.Y < -0.5 * d.Magnitude then
		local h = D.yukseklik(o.X, o.Z)
		if o.Y >= h and o.Y + d.Y <= h then
			return { Position = V3(o.X, h, o.Z), Normal = V3(0, 1, 0), Instance = workspace.Terrain, Distance = o.Y - h, Material = rbx.Enum.Material.Grass }
		elseif o.Y < h then
			for _, m in D.magaralar do
				if o.X > m.x0 and o.X < m.x1 and o.Z > m.z0 and o.Z < m.z1 then
					for _, n in m.d do
						if (V3(n.x, n.y, n.z) - o).Magnitude < n.r then
							return { Position = V3(o.X, n.y - n.r * 0.8, o.Z), Normal = V3(0, 1, 0), Instance = workspace.Terrain, Distance = 1, Material = rbx.Enum.Material.Rock }
						end
					end
				end
			end
		end
	end
	return nil
end)
yontem("Workspace", "Spherecast", function()
	return nil
end)
-- etiketler
yontem("CollectionService", "GetInstanceAddedSignal", function(o, ad)
	return olayAl(o, "T+" .. ad)
end)
yontem("CollectionService", "GetInstanceRemovedSignal", function(o, ad)
	return olayAl(o, "T-" .. ad)
end)
yontem("CollectionService", "GetTagged", function(_, ad)
	local l = {}
	local function gez(p)
		if N[p].tag[ad] then
			table.insert(l, p)
		end
		for _, c in N[p].ch do
			gez(c)
		end
	end
	for _, c in N[workspace].ch do
		if N[c].ad ~= "Dunya" then
			gez(c)
		end
	end
	return l
end)
-- ağ
local function temiz(v, d)
	d = d or 0
	if d > 12 then
		error("ağ: çok derin tablo")
	end
	if type(v) == "function" or type(v) == "thread" then
		error("ağ: işlev gönderilemez")
	end
	if type(v) ~= "table" or N[v] then
		return v
	end
	if getmetatable(v) then
		error("ağ: üst tablo gönderilemez")
	end
	local o = {}
	local sayi, yazi = 0, 0
	for k, x in v do
		if type(k) == "number" then
			sayi += 1
		else
			yazi += 1
		end
		o[k] = temiz(x, d + 1)
	end
	if sayi > 0 and yazi > 0 then
		error("ağ: karışık anahtarlı tablo")
	end
	if sayi > 0 and sayi ~= #v then
		error("ağ: delikli dizi (" .. sayi .. "/" .. #v .. ")")
	end
	return o
end
local function paket(...)
	local a = table.pack(...)
	for i = 1, a.n do
		a[i] = temiz(a[i])
	end
	return a
end
M.sayac = {}
for _, s in { "RemoteEvent", "UnreliableRemoteEvent" } do
	yontem(s, "FireClient", function(o, p, ...)
		local a = paket(...)
		local k = tostring(a[1]) .. (if a[1] == "fx" then ":" .. tostring(a[2]) else "")
		M.sayac[k] = (M.sayac[k] or 0) + 1
		if p == M.oyuncu then
			table.insert(kuyruk, { coroutine.create(function()
				at(olayAl(o, "OnClientEvent"), table.unpack(a, 1, a.n))
			end) })
		end
	end)
	yontem(s, "FireAllClients", function(o, ...)
		local a = paket(...)
		M.sayac[tostring(a[1])] = (M.sayac[tostring(a[1])] or 0) + 1
		table.insert(kuyruk, { coroutine.create(function()
			at(olayAl(o, "OnClientEvent"), table.unpack(a, 1, a.n))
		end) })
	end)
	yontem(s, "FireServer", function(o, ...)
		local a = paket(...)
		table.insert(kuyruk, { coroutine.create(function()
			at(olayAl(o, "OnServerEvent"), M.oyuncu, table.unpack(a, 1, a.n))
		end) })
	end)
end
yontem("RemoteFunction", "InvokeServer", function(o, ...)
	local a = paket(...)
	task.wait(0.05)
	return o.OnServerInvoke(M.oyuncu, table.unpack(a, 1, a.n))
end)
-- oyuncular
yontem("Players", "GetPlayers", function()
	return if M.oyuncu then { M.oyuncu } else {}
end)
yontem("Players", "CreateHumanoidModelFromDescriptionAsync", function()
	error("ağ yok")
end)
yontem("Players", "GetNameFromUserIdAsync", function()
	return "Kaşif"
end)
yontem("Players", "GetPlayerFromCharacter", function(_, k)
	return if M.oyuncu and k == M.oyuncu.Character then M.oyuncu else nil
end)
yontem("Players", "GetUserThumbnailAsync", function()
	return "", true
end)
yontem("Player", "RequestStreamAroundAsync", function()
	task.wait(0.1)
end)
yontem("Player", "GetMouse", function()
	return { Hit = rbx.CFrame.new(), X = 0, Y = 0, Move = Olay(), Button1Down = Olay() }
end)
yontem("Player", "GetNetworkPing", function()
	return 0.05
end)
local UZUV = {
	{ "HumanoidRootPart", nil, 2, 2, 1, 0, 0 }, { "LowerTorso", "HumanoidRootPart", 2, 0.4, 1, 0, -0.8, "Root" }, { "UpperTorso", "LowerTorso", 2, 1.6, 1, 0, 0.2, "Waist" }, { "Head", "UpperTorso", 1.2, 1.2, 1.2, 0, 1.6, "Neck" },
	{ "LeftUpperArm", "UpperTorso", 1, 1.2, 1, -1.5, 0.4, "LeftShoulder" }, { "LeftLowerArm", "LeftUpperArm", 1, 1, 1, -1.5, -0.4, "LeftElbow" }, { "LeftHand", "LeftLowerArm", 1, 0.3, 1, -1.5, -1, "LeftWrist" },
	{ "RightUpperArm", "UpperTorso", 1, 1.2, 1, 1.5, 0.4, "RightShoulder" }, { "RightLowerArm", "RightUpperArm", 1, 1, 1, 1.5, -0.4, "RightElbow" }, { "RightHand", "RightLowerArm", 1, 0.3, 1, 1.5, -1, "RightWrist" },
	{ "LeftUpperLeg", "LowerTorso", 1, 1.2, 1, -0.5, -1.4, "LeftHip" }, { "LeftLowerLeg", "LeftUpperLeg", 1, 1.1, 1, -0.5, -2.2, "LeftKnee" }, { "LeftFoot", "LeftLowerLeg", 1, 0.3, 1, -0.5, -2.85, "LeftAnkle" },
	{ "RightUpperLeg", "LowerTorso", 1, 1.2, 1, 0.5, -1.4, "RightHip" }, { "RightLowerLeg", "RightUpperLeg", 1, 1.1, 1, 0.5, -2.2, "RightKnee" }, { "RightFoot", "RightLowerLeg", 1, 0.3, 1, 0.5, -2.85, "RightAnkle" },
}
function M.kukla(ad)
	local m = Instance.new("Model")
	m.Name = ad
	for _, u in UZUV do
		local p = Instance.new("Part")
		p.Name = u[1]
		p.Size = rbx.Vector3.new(u[3], u[4], u[5])
		p.CFrame = rbx.CFrame.new(u[6], u[7], 0)
		p.Parent = m
		if u[2] then
			local j = Instance.new("Motor6D")
			j.Name = u[8]
			j.Part0, j.Part1 = m:FindFirstChild(u[2]), p
			j.Parent = p
		end
	end
	m.PrimaryPart = m:FindFirstChild("HumanoidRootPart")
	local h = Instance.new("Humanoid")
	h.RigType = rbx.Enum.HumanoidRigType.R15
	h.Parent = m
	h.Health = 100
	table.insert(M.insan, h)
	local a = Instance.new("Animator")
	a.Parent = h
	return m
end
yontem("Player", "LoadCharacterAsync", function(p)
	task.wait(0.05)
	if p.Character then
		p.Character:Destroy()
	end
	local m = M.kukla(p.Name)
	m.Parent = workspace
	p.Character = m
	at(olayAl(p, "CharacterAdded"), m)
end)
function M.oyuncuEkle()
	local P = game:GetService("Players")
	local p = Instance.new("Player")
	p.Name = "Kasif"
	local g = Instance.new("PlayerGui")
	g.Name = "PlayerGui"
	g.Parent = p
	local s = Instance.new("PlayerScripts")
	s.Name = "PlayerScripts"
	s.Parent = p
	p.Parent = P
	M.oyuncu = p
	return p
end
-- kayıt
M.depo = {}
yontem("DataStoreService", "GetDataStore", function(_, ad)
	local d = M.depo[ad] or {}
	M.depo[ad] = d
	local s = {}
	function s:GetAsync(k)
		return d[k]
	end
	function s:SetAsync(k, v)
		temiz(v)
		d[k] = v
	end
	function s:UpdateAsync(k, f)
		local v = f(d[k])
		if v ~= nil then
			temiz(v)
			d[k] = v
		end
		return v
	end
	return s
end)
yontem("DataStoreService", "GetOrderedDataStore", function(_, ad)
	local s = {}
	function s:SetAsync() end
	function s:GetSortedAsync()
		return { GetCurrentPage = function()
			return { { key = "1", value = 5 } }
		end }
	end
	return s
end)
yontem("DataStoreService", "GetRequestBudgetForRequestType", function()
	return 100
end)
yontem("HttpService", "GenerateGUID", function()
	return "guid"
end)
yontem("HttpService", "JSONEncode", function(_, v)
	return require("@lune/serde").encode("json", v)
end)
yontem("HttpService", "JSONDecode", function(_, v)
	return require("@lune/serde").decode("json", v)
end)
yontem("TeleportService", "TeleportAsync", function()
	M.isinlandi = true
end)
-- istemci hizmetleri
local TWI = { new = function(s, st, y, n, g, d)
	assert(s == nil or type(s) == "number", "TweenInfo süresi sayı olmalı")
	return { Time = s or 1 }
end }
yontem("Players", "GetPlayerByUserId", function(_, id)
	return if M.oyuncu and M.oyuncu.UserId == id then M.oyuncu else nil
end)
yontem("Players", "CreateHumanoidModelFromUserIdAsync", function()
	return M.kukla("Menu")
end)
yontem("TweenService", "Create", function(_, o, bilgi, hedef)
	local t = { Completed = Olay(), PlaybackState = nil }
	function t:Play()
		task.delay(0.1, function()
			for k, v in hedef do
				pcall(function()
					o[k] = v
				end)
			end
			at(t.Completed, rbx.Enum.PlaybackState.Completed)
		end)
	end
	function t:Cancel() end
	function t:Pause() end
	function t:Destroy() end
	return t
end)
yontem("TweenService", "GetValue", function(_, a)
	return a
end)
yontem("Debris", "AddItem", function(_, o, s)
	task.delay(s or 10, function()
		o:Destroy()
	end)
end)
yontem("ReplicatedFirst", "RemoveDefaultLoadingScreen", function() end)
yontem("StarterGui", "SetCore", function() end)
yontem("StarterGui", "GetCore", function() end)
yontem("StarterGui", "SetCoreGuiEnabled", function() end)
yontem("ContentProvider", "PreloadAsync", function() end)
yontem("SoundService", "PlayLocalSound", function() end)
yontem("Sound", "Play", function(o)
	M.sayac["ses"] = (M.sayac["ses"] or 0) + 1
end)
yontem("Sound", "Stop", function() end)
yontem("Sound", "Pause", function() end)
yontem("Sound", "Resume", function() end)
yontem("ParticleEmitter", "Emit", function() end)
yontem("ParticleEmitter", "Clear", function() end)
yontem("Trail", "Clear", function() end)
yontem("UserInputService", "IsKeyDown", function()
	return false
end)
yontem("UserInputService", "GetMouseLocation", function()
	return rbx.Vector2.new(0, 0)
end)
yontem("UserInputService", "GetLastInputType", function()
	return rbx.Enum.UserInputType.Touch
end)
yontem("GuiService", "GetGuiInset", function()
	return rbx.Vector2.new(0, 36), rbx.Vector2.new(0, 0)
end)
yontem("GuiService", "GetSafeZoneOffsets", function()
	return { left = 0, right = 0, top = 0, bottom = 0 }
end)
yontem("ContextActionService", "BindAction", function() end)
yontem("ContextActionService", "BindActionAtPriority", function() end)
yontem("ContextActionService", "UnbindAction", function() end)
yontem("Camera", "WorldToViewportPoint", function(_, p)
	return rbx.Vector3.new(100, 100, 10), true
end)
yontem("Camera", "WorldToScreenPoint", function()
	return rbx.Vector3.new(100, 100, 10), true
end)
yontem("Camera", "ViewportPointToRay", function(c)
	return { Origin = c.CFrame.Position, Direction = c.CFrame.LookVector }
end)
yontem("Camera", "ScreenPointToRay", function(c)
	return { Origin = c.CFrame.Position, Direction = c.CFrame.LookVector }
end)
yontem("GuiObject", "TweenPosition", function() end)
yontem("BasePlayerGui", "GetGuiObjectsAtPosition", function()
	return {}
end)
yontem("GamepadService", "EnableGamepadCursor", function() end)
yontem("HapticService", "SetMotor", function() end)

-- ── betikler ──
local mat = table.clone(math)
if not mat.noise then
	mat.noise = function(x, y, z)
		return rbx.noise and rbx.noise(x, y, z) or 0
	end
end
local ortakEnv = {}
for k, v in rbxHam do
	ortakEnv[k] = v
end
ortakEnv.CFrame = rbx.CFrame
ortakEnv.TweenInfo = TWI
local RP = {}
function RP.new()
	return { FilterDescendantsInstances = {}, AddToFilter = function(s, l) end }
end
local function ortam(betik, taraf, gerek)
	local e = {
		game = game, workspace = workspace, script = betik, task = task, math = mat, table = table, string = string, coroutine = coroutine, utf8 = utf8, bit32 = bit32, buffer = buffer, debug = debug,
		print = function(...)
			print("  [" .. taraf .. "]", ...)
		end,
		warn = function(...)
			local s = ""
			for _, q in { ... } do
				s ..= tostring(q) .. " "
			end
			M.uyarilar[s] = (M.uyarilar[s] or 0) + 1
			if M.uyarilar[s] == 1 then
				print("  ! uyarı [" .. taraf .. "] " .. s)
			end
		end,
		os = { clock = function()
			return M.t
		end, time = function()
			return math.floor(1.8e9 + M.t)
		end, date = os.date },
		time = function()
			return M.t
		end, tick = function()
			return M.t
		end, wait = task.wait, spawn = task.spawn, delay = task.delay,
		pairs = pairs, ipairs = ipairs, next = next, type = type, typeof = typeof, tostring = tostring, tonumber = tonumber, assert = assert, error = error, pcall = pcall, xpcall = xpcall, select = select, unpack = table.unpack,
		setmetatable = setmetatable, getmetatable = getmetatable, rawget = rawget, rawset = rawset, rawequal = rawequal, rawlen = rawlen, newproxy = newproxy, vector = vector,
		require = gerek, _G = {}, shared = {},
	}
	for k, v in ortakEnv do
		e[k] = v
	end
	e.typeof = typeof
	e.Instance = Instance
	e.RaycastParams = RP
	e.OverlapParams = RP
	e.Random = M.Random
	return e
end
-- Random: Lune'de yoksa basit üreteç
do
	local R = {}
	R.__index = R
	function R.new(t)
		return setmetatable({ s = (t or 12345) % 2147483647 + 1 }, R)
	end
	function R:_()
		self.s = (self.s * 48271) % 2147483647
		return self.s / 2147483647
	end
	function R:NextNumber(a, b)
		return (a or 0) + ((b or 1) - (a or 0)) * self:_()
	end
	function R:NextInteger(a, b)
		return math.floor(a + self:_() * (b - a + 1))
	end
	function R:NextUnitVector()
		return rbx.Vector3.new(self:_() - 0.5, self:_() - 0.5, self:_() - 0.5).Unit
	end
	function R:Shuffle(l)
		for i = #l, 2, -1 do
			local j = self:NextInteger(1, i)
			l[i], l[j] = l[j], l[i]
		end
	end
	function R:Clone()
		return R.new(self.s)
	end
	M.Random = R
end
if not mat.noise or mat.noise(0.3, 0.4, 0.5) == 0 then
	local function g(i, j, k)
		local n = math.sin(i * 127.1 + j * 311.7 + k * 74.7) * 43758.5453
		return (n - math.floor(n)) * 2 - 1
	end
	mat.noise = mat.noise or function(x, y, z)
		return g(math.floor(x), math.floor(y or 0), math.floor(z or 0)) * 0.5
	end
end
local modul = { sunucu = {}, istemci = {} }
local function gerekli(taraf)
	local function gerek(m)
		local k = m:GetFullName()
		local c = modul[taraf][k]
		if c then
			if c.yuk then
				error("döngülü require: " .. k)
			end
			return c.v
		end
		c = { yuk = true }
		modul[taraf][k] = c
		local f = luau.load(luau.compile(m.Source, { optimizationLevel = 2, debugLevel = 1 }), { debugName = k, environment = ortam(m, taraf, gerek), injectGlobals = false })
		c.v = f()
		c.yuk = false
		return c.v
	end
	return gerek
end
M.gerek = { sunucu = gerekli("sunucu"), istemci = gerekli("istemci") }
function M.calistir(b, taraf)
	local f = luau.load(luau.compile(b.Source, { optimizationLevel = 2, debugLevel = 1 }), { debugName = b:GetFullName(), environment = ortam(b, taraf, M.gerek[taraf]), injectGlobals = false })
	task.spawn(f)
end

-- ── kare ──
local RS = game:GetService("RunService")
M.kareNo = 0
function M.kare(dt)
	dt = dt or 1 / 30
	M.t += dt
	M.kareNo += 1
	M.canYokla()
	local h = {}
	for i = #uyuyan, 1, -1 do
		if uyuyan[i][1] <= M.t then
			table.insert(h, uyuyan[i])
			table.remove(uyuyan, i)
		end
	end
	table.sort(h, function(a, b)
		return a[1] < b[1]
	end)
	for _, q in h do
		sur(q[2])
	end
	for _ = 1, 6 do
		if #kuyruk == 0 then
			break
		end
		local k = kuyruk
		kuyruk = {}
		for _, q in k do
			sur(table.unpack(q))
		end
	end
	if M.kareF then
		for _, f in M.kareF do
			sur(coroutine.create(f), dt)
		end
	end
	M.adimSay = (M.adimSay or 0) + 1
	for _, ad in { "PreRender", "RenderStepped", "PreAnimation", "PreSimulation", "Stepped", "Heartbeat", "PostSimulation" } do
		at(olayAl(RS, ad), dt, dt)
	end
end
function M.ilerle(sn, dt)
	local n = math.ceil(sn / (dt or 1 / 30))
	for _ = 1, n do
		M.kare(dt)
	end
end
M.gercek = gercek
M.rbx = rbx
return M
