--!strict
-- Görev yerleri: toplanacaklar ve yarış kapıları (sunucu denetler, istemci çizer; ikisi de aynı hesabı yapar)
local ust = script.Parent :: Instance
local O = require(ust:FindFirstChild("Ortak") :: ModuleScript) :: any
local D = require(ust:FindFirstChild("Dunya") :: ModuleScript) :: any
local Koyluler = require((ust:FindFirstChild("Veri") :: Folder):FindFirstChild("Koyluler") :: ModuleScript) :: { any }
local B = {}
local koy: { [string]: string } = {}
for _, k in Koyluler do
	koy[k.key] = k.koy or "home"
end
B.koy = koy

local npcler: { [string]: Vector3 } = {}
do
	local say: { [string]: number } = {}
	for _, n in Koyluler do
		local k = koy[n.key]
		local s = D.yer[k]
		say[k] = (say[k] or 0) + 1
		local a = math.atan2(n.z, n.x)
		local r = if k == "home" then 24 + (say[k] % 2) * 6 else 19
		npcler[n.key] = Vector3.new(s.x + math.cos(a) * r, s.y, s.z + math.sin(a) * r)
	end
end
--- köylünün durduğu yer (uzaktayken modeli yüklü olmasa da bilinir)
B.npc = npcler

local onb: { [string]: { Vector3 } } = {}
local function yer(cx: number, cz: number, a: number, r: number): Vector3
	for _ = 1, 24 do
		local x, z = cx + math.cos(a) * r, cz + math.sin(a) * r
		local h = D.kolon(x, z)
		if h > 2 and h < 150 and math.abs(D.yukseklik(x + 5, z) - h) < 5 and math.abs(D.yukseklik(x, z + 5) - h) < 5 and not D.koyde(x, z, 2) then
			return Vector3.new(x, h, z)
		end
		a += 0.37
		r += 5
	end
	return Vector3.new(cx, D.yukseklik(cx, cz), cz)
end
--- 'bul' hedefinin yerleri
function B.bul(g: any, n: number): { Vector3 }
	local l = onb[g.id]
	if not l then
		l = {}
		local s = D.yer[koy[g.npc]]
		local h = O.hash2(#g.name, g.id:byte(-1), 5) * 6.28
		for i = 1, n do
			l[i] = yer(s.x, s.z, h + i / n * 6.28 + O.hash2(i, 3, 7) * 0.6, s.r + 46 + O.hash2(i, 9, 2) * 110)
		end
		onb[g.id] = l
	end
	return l
end
--- yarış kapıları: köyün çevresinde kıvrılan bir tur
function B.kapilar(k: string, n: number): { Vector3 }
	local a = "y" .. k
	local l = onb[a]
	if not l then
		l = {}
		local s = D.yer[k]
		local h = O.hash2(#k, k:byte(-1), 11) * 6.28
		for i = 1, n do
			l[i] = yer(s.x, s.z, h + i / n * 5.2, s.r + 44 + (i % 2) * 34 + O.hash2(i, 5, 4) * 26)
		end
		onb[a] = l
	end
	return l
end
--- yarış süresi (saniye)
function B.sure(k: string, n: number): number
	local l = B.kapilar(k, n)
	local s = D.yer[k]
	local t = O.duzUzak(l[1], Vector3.new(s.x, 0, s.z))
	for i = 2, n do
		t += O.duzUzak(l[i], l[i - 1])
	end
	return math.ceil(t / 17 + 10)
end
return B
