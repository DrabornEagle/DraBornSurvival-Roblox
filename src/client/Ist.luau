--!strict
-- İstemcinin ortak durumu ve küçük olay yolu
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Ortak = RS:WaitForChild("Ortak")
local Ag = RS:WaitForChild("Ag")
local Veri = Ortak:WaitForChild("Veri")
local I = {} :: any
I.oyuncu = Players.LocalPlayer
I.O = require(Ortak:WaitForChild("Ortak") :: ModuleScript) :: any
I.K = require(Ortak:WaitForChild("Karakter") :: ModuleScript) :: any
I.D = require(Ortak:WaitForChild("Dunya") :: ModuleScript) :: any
I.H = require(Ortak:WaitForChild("Hava") :: ModuleScript) :: any
I.Bul = require(Ortak:WaitForChild("Bul") :: ModuleScript) :: any
I.X = require(Ortak:WaitForChild("Modeller") :: ModuleScript) :: any
I.E = require(Ortak:WaitForChild("EsyaModel") :: ModuleScript) :: any
I.N = require(Ortak:WaitForChild("Nesne") :: ModuleScript) :: any
I.P = require(Ortak:WaitForChild("Parca") :: ModuleScript) :: any
for _, k in { "Esyalar", "Tarifler", "Siniflar", "Gorevler", "Koyluler", "Biyomlar", "Devler", "Canavarlar", "Aylar", "Bloklar", "Varlik" } do
	I[k] = require(Veri:WaitForChild(k) :: ModuleScript) :: any
end
I.koylu = {}
for _, n in I.Koyluler do
	I.koylu[n.key] = n
end
-- değişen durum
I.c = nil -- karakter tablosu
I.d = nil -- türetilmiş değerler
I.hesap = nil
I.st, I.mp, I.food, I.warm, I.bf = 100, 60, 100, 60, {}
I.cd = {} -- yetenek no → { biter, süre }
I.oyunda, I.eglence, I.oldu = false, false, false
I.panel = nil -- açık panel adı
I.tren = nil
I.ucus = false
I.yaris = nil
I.kilit = nil -- kilitlenen canlı (Part)
I.iklim = 0

local dinle: { [string]: { (...any) -> () } } = {}
function I.uzerine(ad: string, f: (...any) -> ())
	local l = dinle[ad] or {}
	dinle[ad] = l
	table.insert(l, f)
end
function I.yay(ad: string, ...: any)
	for _, f in dinle[ad] or {} do
		task.spawn(f, ...)
	end
end
local Istek = Ag:WaitForChild("Istek") :: RemoteEvent
function I.iste(...: any)
	Istek:FireServer(...)
end
function I.sor(k: string): any
	local ok, v = pcall(function()
		return (Ag:WaitForChild("Sor") :: RemoteFunction):InvokeServer(k)
	end)
	return if ok then v else nil
end

function I.kar(): Model?
	return I.oyuncu.Character
end
function I.hrp(): BasePart?
	local k = I.oyuncu.Character
	return k and k:FindFirstChild("HumanoidRootPart") :: BasePart?
end
function I.hum(): Humanoid?
	local k = I.oyuncu.Character
	return k and k:FindFirstChildOfClass("Humanoid")
end
function I.yer(): Vector3
	local h = I.hrp()
	if h then
		return h.Position
	end
	local c = workspace.CurrentCamera
	return if c then c.CFrame.Position else Vector3.zero
end
--- seçili kısayoldaki eşya
function I.eldeki(): (any, any)
	local c = I.c
	local s = c and c.inv[c.hot]
	return s or nil, if s then I.Esyalar[s.k] else nil
end
function I.dokunmatik(): boolean
	return (UIS :: any).PreferredInput == (Enum :: any).PreferredInput.Touch
end
function I.kol(): boolean
	return (UIS :: any).PreferredInput == (Enum :: any).PreferredInput.Gamepad
end
function I.ayar(k: string, varsayilan: any): any
	local a = I.c and I.c.ayar
	local v = a and a[k]
	if v == nil then
		return varsayilan
	end
	return v
end
function I.ayarla(k: string, v: any)
	if I.c then
		I.c.ayar[k] = v
	end
	I.iste("ayar", k, v)
	I.yay("ayar", k, v)
end
function I.zaman(): number
	return I.H.zaman()
end
--- görevin şu an gidilecek yeri
function I.gorevYer(g: any): Vector3?
	local c = I.c
	if not c then
		return nil
	end
	local s = c.quests[g.id]
	if not s then
		return I.Bul.npc[g.npc]
	end
	if s.s == 1 then
		return I.Bul.npc[g.npc]
	end
	local p = I.yer()
	for i, h in g.goal do
		if s.p[i] < h.n then
			if h.t == "visit" then
				local en, b = 1e9, nil
				for _, y in I.D.yerler do
					if (y.key == h.k or y.key:sub(1, #h.k) == h.k) and not c.seen[y.key] then
						local d = (y.x - p.X) ^ 2 + (y.z - p.Z) ^ 2
						if d < en * en or b == nil then
							en, b = math.sqrt(d), y
						end
					end
				end
				if b then
					return Vector3.new(b.x, b.y, b.z)
				end
			elseif h.t == "talk" then
				return I.Bul.npc[h.k]
			elseif h.t == "boss" then
				local d = I.Devler[h.k]
				local y = d and not d.acik and I.D.yer[d.site]
				if y then
					return Vector3.new(y.x, y.y, y.z)
				end
			elseif h.t == "savun" then
				local y = I.D.yer[h.k]
				return Vector3.new(y.x, y.y, y.z)
			elseif h.t == "bul" then
				local en, b = 1e9, nil
				for q, v in I.Bul.bul(g, h.n) do
					if not (s.b and s.b[q]) then
						local d = (v - p).Magnitude
						if d < en then
							en, b = d, v
						end
					end
				end
				return b
			elseif h.t == "yaris" then
				if I.yaris then
					return I.Bul.kapilar(h.k, h.n)[I.yaris.i]
				end
				return I.Bul.npc[g.npc]
			elseif h.t == "tren" then
				local en, b = 1e9, nil
				for _, y in I.D.hat.duraklar do
					local d = (Vector3.new(y.x, 0, y.z) - Vector3.new(p.X, 0, p.Z)).Magnitude
					if d < en then
						en, b = d, y
					end
				end
				return b and Vector3.new(b.x, b.y, b.z)
			elseif h.t == "roket" then
				local y = I.D.yer.rampa
				return Vector3.new(y.x, y.y, y.z)
			end
			return nil
		end
	end
	return nil
end
return I
