--!strict
-- Sunucunun açılışı: dünya kurulur, modüller bağlanır, kalp atışı başlar.
-- Ayrı modül olması, yayın hattındaki duman testinin de aynı açılışı çalıştırabilmesi içindir.
return function()
	local RS = game:GetService("ReplicatedStorage")
	local Run = game:GetService("RunService")
	local PPS = game:GetService("ProximityPromptService")
	local Players = game:GetService("Players")
	local t0 = os.clock()
	workspace:SetAttribute("T0", workspace:GetServerTimeNow() - 40)
	workspace:SetAttribute("Hazir", 0)
	local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
	local U = require(script.Parent:WaitForChild("Oyuncular") :: ModuleScript) :: any
	local Kayit = require(script.Parent:WaitForChild("Kayit") :: ModuleScript) :: any
	local Arazi = require(script.Parent:WaitForChild("Arazi") :: ModuleScript) :: any
	local Yapilar = require(script.Parent:WaitForChild("Yapilar") :: ModuleScript) :: any
	local Doga = require(script.Parent:WaitForChild("Doga") :: ModuleScript) :: any
	local Insa = require(script.Parent:WaitForChild("Insa") :: ModuleScript) :: any
	require(script.Parent:WaitForChild("Dovus") :: ModuleScript)
	local Yaratik = require(script.Parent:WaitForChild("Yaratik") :: ModuleScript) :: any
	require(script.Parent:WaitForChild("Dev") :: ModuleScript)
	local Afet = require(script.Parent:WaitForChild("Afet") :: ModuleScript) :: any
	local Gorev = require(script.Parent:WaitForChild("Gorev") :: ModuleScript) :: any
	local Eglence = require(script.Parent:WaitForChild("Eglence") :: ModuleScript) :: any
	local Ag = RS:WaitForChild("Ag")

	Arazi.suzgec({ workspace.Terrain, workspace:WaitForChild("Dunya"), workspace:WaitForChild("Yapilar") })
	U.kur()

	-- ── istekler ──
	local I = U.istek
	local MENU = { hazir = U.hazir, basla = U.basla, sil = U.sil, mod = Eglence.git } :: { [string]: (Player, ...any) -> () }
	local kova: { [Player]: { n: number, t: number } } = {}
	Players.PlayerRemoving:Connect(function(p)
		kova[p] = nil
	end)
	local function izin(p: Player): boolean
		local g = os.clock()
		local k = kova[p]
		if not k then
			k = { n = 40, t = g }
			kova[p] = k
		end
		k.n = math.min(50, k.n + (g - k.t) * 26)
		k.t = g
		if k.n < 1 then
			return false
		end
		k.n -= 1
		return true
	end
	(Ag:WaitForChild("Istek") :: RemoteEvent).OnServerEvent:Connect(function(p: Player, tip: any, ...: any)
		if type(tip) ~= "string" or not izin(p) then
			return
		end
		local m = MENU[tip]
		if m then
			m(p, ...)
			return
		end
		local oy = S.oyuncular[p]
		local f = I[tip]
		if oy and f and oy.c then
			local ok, h = pcall(f, oy, ...)
			if not ok then
				warn(`[istek] {tip}: {h}`)
			end
		end
	end);
	(Ag:WaitForChild("Sor") :: RemoteFunction).OnServerInvoke = function(p: Player, tip: any)
		if izin(p) and tip == "enIyiler" then
			return Kayit.enIyiler()
		end
		return nil
	end
	PPS.PromptTriggered:Connect(function(pr: ProximityPrompt, p: Player)
		local oy = S.oyuncular[p]
		local tur = pr:GetAttribute("Tur")
		if not oy or not S.canli(oy) or type(tur) ~= "string" then
			return
		end
		local ok, h = pcall(function()
			if tur == "npc" then
				local m = pr:FindFirstAncestorWhichIsA("Model") :: Model
				while m and not m:GetAttribute("Npc") do
					m = m:FindFirstAncestorWhichIsA("Model") :: Model
				end
				Gorev.konus(oy, m:GetAttribute("Npc") :: string)
			elseif tur == "sunak" then
				S.Dev.sunak(oy, pr:GetAttribute("Yer"))
			elseif tur == "ruzgar" then
				oy.guvenliT = os.clock() + 4
				S.yolla(oy, "ucur", pr:GetAttribute("Hedef"))
			elseif tur == "hazine" then
				local m = pr:FindFirstAncestorWhichIsA("Model") :: Model
				Gorev.hazine(oy, m:GetAttribute("Hazine") :: number, m:GetPivot().Position)
			else
				Insa.istemCalis(oy, pr, tur)
			end
		end)
		if not ok then
			warn(`[istem] {tur}: {h}`)
		end
	end)

	-- ── kalp atışı ──
	Run.Heartbeat:Connect(function(dt)
		dt = math.min(dt, 0.1)
		S.adim(dt)
		U.adim(dt)
		Yaratik.adim(dt)
		Afet.adim(dt)
		Gorev.adim(dt)
	end)

	-- ── dünya ──
	Yapilar.kur()
	Doga.kur()
	Arazi.uret(function(o: number)
		workspace:SetAttribute("Hazir", math.floor(o * 100) / 100)
	end)
	Yapilar.sonra()
	Doga.sonra()
	task.wait(0.5)
	Gorev.sandiklar()
	Insa.sabitIstemler()
	Gorev.koyluler()
	workspace:SetAttribute("Bitti", true)
	print(`[DraBornSurvival] dünya {math.floor((os.clock() - t0) * 10) / 10} sn içinde kuruldu`)
	task.spawn(function()
		while task.wait(12) do
			Yaratik.bekciler()
		end
	end)
end
