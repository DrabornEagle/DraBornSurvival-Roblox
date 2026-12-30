--!strict
-- Eğlence modu: ayrı sunucu, her şey açık, kayıt yok
local TS = game:GetService("TeleportService")
local S = require(script.Parent:WaitForChild("Oyun") :: ModuleScript) :: any
local U = require(script.Parent:WaitForChild("Oyuncular") :: ModuleScript) :: any
local D, K, H, Arazi, Esyalar = S.D, S.K, S.H, S.Arazi, S.Esyalar
local V = Vector3.new
local E = {}
S.eglence = game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0
workspace:SetAttribute("Eglence", S.eglence)
type Oy = any

local kod: string? = nil
--- menüden mod değiştir: istemcinin 'mod' isteği
function E.git(p: Player, tur: string)
	if (E.git_ :: any)[p] and os.clock() - (E.git_ :: any)[p] < 8 then
		return
	end
	(E.git_ :: any)[p] = os.clock()
	local ok, h = pcall(function()
		if tur == "eglence" and not S.eglence then
			kod = kod or game:GetService("HttpService"):GenerateGUID(false)
			local o = Instance.new("TeleportOptions")
			o.ReservedServerId = kod :: string
			TS:TeleportAsync(game.PlaceId, { p }, o)
		elseif tur == "macera" and S.eglence then
			TS:TeleportAsync(game.PlaceId, { p })
		end
	end)
	if not ok then
		warn("[mod] " .. tostring(h))
		local ag = game:GetService("ReplicatedStorage"):WaitForChild("Ag"):WaitForChild("Olay") :: RemoteEvent
		ag:FireClient(p, "soyle", "Şu an geçiş yapılamadı, biraz sonra yeniden dene", "#ff9a7a")
	end
end
E.git_ = setmetatable({}, { __mode = "k" }) :: any

local X: { [string]: (Oy, any) -> () } = {}
function X.zaman(_, v)
	if type(v) == "number" and v >= 0 and v < 1 then
		S.zamanAyarla((H.gun(S.zaman())), v)
	end
end
function X.hava(_, v)
	if v == "" or v == "clear" or v == "rain" or v == "snow" or v == "sand" or v == "storm" or v == "ash" or v == "spore" then
		workspace:SetAttribute("HavaZorla", v)
	end
end
function X.afet(_, v)
	if v == "" or H.OLAYAD[v] then
		workspace:SetAttribute("AfetT", S.zaman())
		workspace:SetAttribute("AfetZorla", v)
	end
end
function X.ay(_, v)
	if type(v) == "number" and v % 1 == 0 and v >= 0 and v <= 11 then
		workspace:SetAttribute("AyZorla", v)
	end
end
function X.dev(oy, v)
	for item, e in Esyalar do
		if e.boss == v then
			local s = D.yer[S.Dev.ARENA[v] or ""]
			if s then
				U.isinla(oy, V(s.x + s.r * 0.6, s.y + 5, s.z))
			end
			S.sonra(0.6, function()
				S.Dev.cagir(oy, item)
			end)
			return
		end
	end
end
function X.esya(oy, v)
	if type(v) == "string" and Esyalar[v] then
		S.ver(oy, v, math.min(Esyalar[v].stack or 1, 20))
	end
end
function X.seviye(oy, v)
	if type(v) == "number" and v % 1 == 0 and v >= 1 and v <= K.MAXSV then
		oy.c.lv, oy.c.xp = v, 0
		oy.c.points = v * 2
		oy.d = K.turet(oy.c)
		oy.hum.MaxHealth, oy.hum.Health = oy.d.hp, oy.d.hp
		oy.kirli = true
	end
end
function X.tanri(oy, v)
	oy.tanri = v == true
	S.soyle(oy, if oy.tanri then "Ölümsüzlük açık" else "Ölümsüzlük kapalı", "#ffe14d")
end
function X.ucus(oy, v)
	oy.ucus = v == true
	S.yolla(oy, "ucus", oy.ucus)
end
function X.isinla(oy, v)
	local s = type(v) == "string" and D.yer[v]
	if s then
		U.isinla(oy, V(s.x + s.r * 0.55, Arazi.zemin(s.x + s.r * 0.55, s.y + 20, s.z) + 4, s.z))
	elseif v == "gokada" then
		local a = D.adalar[1]
		U.isinla(oy, V(a.x + 10, a.y + 6, a.z + 16))
	end
end
U.istek.eglence = function(oy: Oy, k: any, v: any)
	if S.eglence and type(k) == "string" and X[k] and S.canli(oy) then
		X[k](oy, v)
	end
end
return E
