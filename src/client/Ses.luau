--!strict
-- Ses: yüklenen müzik ve efektler; yüklenmediyse Roblox'un kendi sesleri
local SS = game:GetService("SoundService")
local TS = game:GetService("TweenService")
local I = require(script.Parent:WaitForChild("Ist") :: ModuleScript) :: any
local Ikonlar = require(game:GetService("ReplicatedStorage"):WaitForChild("Ortak"):WaitForChild("Veri"):WaitForChild("Ikonlar") :: ModuleScript) :: any
local S = {}
local V = I.Varlik.ses -- paket adı → rbxassetid
local BOLGE = require(game:GetService("ReplicatedStorage"):WaitForChild("Ortak"):WaitForChild("Veri"):WaitForChild("Sesler") :: ModuleScript) :: any -- ad → { paket, başlangıç, süre }
local BOL = Ikonlar.ses :: { [string]: { number } }
local muzikG = Instance.new("SoundGroup")
muzikG.Name = "Muzik"
muzikG.Parent = SS
local efektG = Instance.new("SoundGroup")
efektG.Name = "Efekt"
efektG.Parent = SS
local function guc()
	muzikG.Volume = I.ayar("muzik", 0.6) :: number
	efektG.Volume = I.ayar("ses", 0.9) :: number
end
guc()
I.uzerine("ayar", guc)
I.uzerine("kar", guc)

-- ── efektler ──
local Y = "rbxasset://sounds/"
-- yedek: { dosya, hız, güç }
local YEDEK: { [string]: { any } } = {
	swing = { "swordslash.wav", 1, 0.5 }, swing_heavy = { "swordlunge.wav", 0.7, 0.5 }, swing_fast = { "swordslash.wav", 1.35, 0.4 }, stab = { "swordlunge.wav", 1.2, 0.4 }, hit = { "splat.wav", 1.3, 0.5 }, crit = { "splat.wav", 0.85, 0.7 }, parry = { "unsheath.wav", 1, 0.7 }, slam = { "collide.wav", 0.6, 0.8 },
	bow_draw = { "Rubber band.wav", 0.7, 0.3 }, bow = { "Rubber band.wav", 1.1, 0.6 }, arrow_hit = { "snap.mp3", 1.2, 0.5 }, shoot = { "Rubber band.wav", 1.2, 0.5 }, cast = { "electronicpingshort.wav", 0.7, 0.4 }, fire = { "Launching rocket.wav", 1.3, 0.35 }, ice = { "electronicpingshort.wav", 1.6, 0.4 },
	zap = { "electronicpingshort.wav", 0.5, 0.6 }, heal = { "electronicpingshort.wav", 1.25, 0.5 }, explode = { "collide.wav", 0.4, 1 }, warn = { "electronicpingshort.wav", 0.45, 0.6 }, thunder = { "collide.wav", 0.3, 1 }, splash = { "impact_water.mp3", 1, 0.6 }, dash = { "swordlunge.wav", 1.5, 0.35 },
	click = { "clickfast.wav", 1, 0.5 }, open = { "switch.wav", 1.1, 0.5 }, close = { "switch.wav", 0.9, 0.5 }, error = { "bass.wav", 1, 0.5 }, pickup = { "snap.mp3", 1.7, 0.35 }, coin = { "electronicpingshort.wav", 1.9, 0.35 }, chest = { "switch.wav", 0.7, 0.7 }, level = { "electronicpingshort.wav", 1, 0.7 },
	quest = { "electronicpingshort.wav", 1.15, 0.6 }, craft = { "snap.mp3", 0.8, 0.6 }, upgrade = { "electronicpingshort.wav", 0.8, 0.6 }, eat = { "snap.mp3", 0.6, 0.5 }, drink = { "impact_water.mp3", 1.7, 0.4 }, pop = { "Kerplunk.wav", 1.2, 0.5 }, hurt = { "hit.wav", 1, 0.6 }, die = { "ouch.ogg", 1, 0.6 },
	dig_stone = { "snap.mp3", 0.7, 0.5 }, dig_wood = { "Kerplunk.wav", 0.9, 0.5 }, dig_soft = { "splat.wav", 1.6, 0.25 }, pull = { "Launching rocket.wav", 0.6, 0.4 },
}
local ESAD: { [string]: string } = { kukre = "roar_beast", ulu = "howl", dolum = "dev_dolum", hiss = "zombie", door = "open", yildirim = "thunder", patlama = "explode", vur = "hit" }
local TUR: { [string]: { string } } = {} -- ad → numaralı çeşitler
for k in BOL do
	local a = k:match("^(.-)%d$")
	if a then
		TUR[a] = TUR[a] or {}
		table.insert(TUR[a], k)
	end
end
local havuz: { Sound } = {}
local sonAn: { [string]: number } = {}
local ISIK = Instance.new("Folder")
ISIK.Name = "SesYerleri"
ISIK.Parent = workspace

local function hazirla(ad: string): (string?, NumberRange?, number, number)
	ad = ESAD[ad] or ad
	if V.efekt and V.efekt ~= "" then
		local l = TUR[ad]
		local k = if l then l[math.random(1, #l)] else ad
		local b = BOL[k]
		if b then
			return V.efekt, NumberRange.new(b[1], b[1] + b[2]), 1, 0.8
		end
	end
	local y = YEDEK[ad] or YEDEK[(ad:gsub("%d$", ""))]
	if y then
		return Y .. y[1], nil, y[2], y[3]
	end
	return nil, nil, 1, 1
end
--- ses çal; yer verilirse 3B
function S.cal(ad: string, g: number?, hiz: number?, yer: Vector3?, menzil: number?)
	local n = os.clock()
	if (sonAn[ad] or 0) > n - 0.045 then
		return
	end
	local kam = workspace.CurrentCamera
	if yer and kam and (kam.CFrame.Position - yer).Magnitude > (menzil or 170) then
		return
	end
	sonAn[ad] = n
	local id, bol, h, gc = hazirla(ad)
	if not id then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = (g or 1) * gc
	s.PlaybackSpeed = (hiz or 1) * h * (0.95 + math.random() * 0.1)
	s.SoundGroup = efektG
	if bol then
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = bol
	end
	local ust: Instance = efektG
	if yer then
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.Position = yer
		p.Parent = ISIK
		s.RollOffMinDistance = 14
		s.RollOffMaxDistance = menzil or 170
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		ust = p
	end
	s.Parent = ust
	s:Play()
	table.insert(havuz, s)
	local omur = if bol then (bol.Max - bol.Min) / math.max(0.3, s.PlaybackSpeed) + 0.2 else 3
	task.delay(omur, function()
		if ust ~= efektG then
			ust:Destroy()
		else
			s:Destroy()
		end
	end)
end
I.uzerine("ses", function(ad, g, h, y)
	S.cal(ad, g, h, y)
end)

-- ── müzik ──
local calan: { [string]: Sound } = {}
local simdi: string? = nil
local function sound(k: string): Sound?
	local s = calan[k]
	if s then
		return s
	end
	local b = BOLGE[k]
	local id = b and V[b[1]]
	if not id or id == "" then
		return nil
	end
	local n = Instance.new("Sound")
	n.Name = k
	n.SoundId = id
	n.Looped = true
	n.PlaybackRegionsEnabled = true
	n.PlaybackRegion = NumberRange.new(b[2], b[2] + b[3])
	n.LoopRegion = NumberRange.new(b[2], b[2] + b[3])
	n.Volume = 0
	n.SoundGroup = muzikG
	n.Parent = muzikG
	calan[k] = n
	return n
end
function S.muzik(k: string?)
	if k == simdi then
		return
	end
	if simdi and calan[simdi] then
		local e = calan[simdi]
		local t = TS:Create(e, TweenInfo.new(1.6), { Volume = 0 })
		t.Completed:Once(function()
			if e.Volume < 0.01 then
				e:Pause()
			end
		end)
		t:Play()
	end
	simdi = k
	local s = k and sound(k)
	if s then
		if not s.IsPlaying then
			s:Resume()
			if not s.IsPlaying then
				s:Play()
			end
		end
		TS:Create(s, TweenInfo.new(2), { Volume = 0.55 }):Play()
	end
end
--- ortam sesi (yağmur, rüzgâr, tren): 0..1 güç
function S.ortam(k: string, g: number)
	local s = sound(k)
	if not s then
		return
	end
	s.SoundGroup = efektG
	if g > 0.02 then
		if not s.IsPlaying then
			s:Play()
		end
		s.Volume = s.Volume + (g - s.Volume) * 0.12
	elseif s.IsPlaying then
		s.Volume *= 0.85
		if s.Volume < 0.01 then
			s:Stop()
		end
	end
end
S.efektG = efektG
return S
