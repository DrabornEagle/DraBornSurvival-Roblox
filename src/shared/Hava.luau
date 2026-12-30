--!strict
-- Zaman, hava ve afet takvimi: sunucu ile bütün istemciler aynı saatten aynı sonucu çıkarır
local O = require(script.Parent:FindFirstChild("Ortak") :: ModuleScript) :: any
local Veri = script.Parent:FindFirstChild("Veri") :: Folder
local Aylar = require(Veri:FindFirstChild("Aylar") :: ModuleScript) :: { any }
local D = require(script.Parent:FindFirstChild("Dunya") :: ModuleScript) :: any
local H = {}
H.GUN, H.AKSAM, H.GECE, H.SAFAK, H.DILIM = 1200, 0.6, 0.645, 0.955, 210
H.Aylar = Aylar

function H.zaman(): number
	return workspace:GetServerTimeNow() - (workspace:GetAttribute("T0") or 0)
end
--- gün sayısı ve günün oranı (0 gün doğumu, .6 akşam, .645 gece, .955 şafak)
function H.gun(t: number): (number, number)
	local g = t / H.GUN
	return math.floor(g), g % 1
end
function H.geceMi(f: number): boolean
	return f > H.GECE and f < H.SAFAK
end
--- Roblox saatine çeviri
function H.saat(f: number): number
	if f < 0.6 then
		return 6.4 + f / 0.6 * 11.5
	elseif f < 0.645 then
		return 17.9 + (f - 0.6) / 0.045 * 0.9
	elseif f < 0.955 then
		return (18.8 + (f - 0.645) / 0.31 * 10.6) % 24
	end
	return 5.4 + (f - 0.955) / 0.045
end

local desteler: { [number]: { number } } = {}
--- o gecenin ayı: 11 günde bir karılan deste
function H.ay(gun: number): any
	local zorla = workspace:GetAttribute("AyZorla")
	if type(zorla) == "number" and zorla > 0 then
		return Aylar[zorla]
	end
	local tur = gun // 11
	local d = desteler[tur]
	if not d then
		d = {}
		for i = 1, 11 do
			d[i] = i
		end
		local r = Random.new(tur * 97 + 41)
		for i = 11, 2, -1 do
			local j = r:NextInteger(1, i)
			d[i], d[j] = d[j], d[i]
		end
		if tur == 0 then -- ilk gece her zaman Dişli Ay
			local k = table.find(d, 1) :: number
			d[k], d[1] = d[1], 1
		end
		desteler[tur] = d
	end
	return Aylar[d[gun % 11 + 1]]
end

local OLAS: { [string]: number } = { rain = 0.42, snow = 0.62, sand = 0.4, dust = 0.4, storm = 0.62, spore = 1, ash = 1, clear = 0 }
local Biyomlar = require(Veri:FindFirstChild("Biyomlar") :: ModuleScript) :: { any }
--- iklimin o anki havası ve şiddeti (0..1)
function H.hava(t: number, b: number): (string, number)
	local z = workspace:GetAttribute("HavaZorla")
	if type(z) == "string" and z ~= "" then
		return z, 1
	end
	local tip = Biyomlar[b + 1].weather
	local s = t // H.DILIM
	local u = t % H.DILIM
	if tip == "clear" or O.hash2(s, b, 61) > OLAS[tip] then
		return "clear", 0
	end
	if tip == "spore" or tip == "ash" then
		return tip, 0.7
	end
	return tip, O.smooth(0, 22, u) * O.smooth(H.DILIM, H.DILIM - 22, u) * (0.55 + 0.45 * O.hash2(s, b, 62))
end

local OLAY: { [number]: { string } } = {
	[0] = { "firtina", "hortum", "dolu" }, { "firtina", "hortum" }, { "hortum", "deprem" }, { "tipi" }, { "tipi", "dolu" }, { "kumhortum", "kumhortum" }, { "deprem", "hortum" }, { "simsek", "firtina" }, { "deprem", "simsek" }, { "goktasi", "deprem" }, { "simsek" }, {},
}
H.OLAYAD = {
	firtina = { "Fırtına", "Rüzgâr yıldırım taşıyor. Yüksek yerde ve ağaç dibinde durma!", "#8fb4ff" },
	simsek = { "Yıldırım Fırtınası", "Ayağının altı parlarsa koş!", "#cfe0ff" },
	hortum = { "Hortum", "Dönen buluttan uzaklaş, seni havaya savurur!", "#c8c8d8" },
	kumhortum = { "Kum Hortumu", "Kumun içinde duvarlar yürüyor. Uzak dur!", "#ffd27a" },
	dolu = { "Dolu", "Yumruk kadar buz yağıyor. Bir çatı altına gir!", "#bfe8ff" },
	deprem = { "Deprem", "Yer sallanıyor. Yarıkların üstünde durma!", "#ffb35a" },
	tipi = { "Tipi", "Ayaz kemiğe işliyor. Ateş yak ya da içeri gir!", "#dff4ff" },
	goktasi = { "Göktaşı Yağmuru", "Gökten kor taşlar iniyor. Halkalardan kaç!", "#ff8a4a" },
} :: { [string]: { string } }

--- iklimdeki etkin afet: ad, başlangıcından beri geçen süre, dilim no
function H.olay(t: number, b: number): (string?, number, number)
	local z = workspace:GetAttribute("AfetZorla")
	if type(z) == "string" and z ~= "" then
		return z, t - (workspace:GetAttribute("AfetT") or t), 0
	end
	local s = t // H.DILIM
	local l = OLAY[b]
	if #l == 0 or t < 300 or O.hash2(s, b, 71) > 0.3 then
		return nil, 0, s
	end
	local u = t % H.DILIM - 30
	if u < 0 or u > 130 then
		return nil, 0, s
	end
	return l[math.floor(O.hash2(s, b, 72) * #l) + 1], u, s
end

--- hortumun yeri: iklim merkezinde geniş kıvrımlar çizer
function H.hortum(t: number, b: number, s: number, i: number): (number, number)
	local n, bx, bz = 0, 0, 0
	for j = 1, 5 do
		for k = 1, 5 do
			local c = D.hucre[j][k]
			if c.b == b then
				n += 1
				if n == 1 or O.hash2(s, n + i * 7, b) < 0.5 then
					bx, bz = c.x, c.z
				end
			end
		end
	end
	local a = t * 0.05 + s * 2.1 + i * 2.6
	return bx + math.sin(a) * 210 + math.sin(a * 2.7) * 70, bz + math.cos(a * 0.8) * 210 + math.cos(a * 2.3) * 60
end

H.ROKET = { bas = 0.97, geri = 45 }
--- roketin fırlatılışından beri geçen süre (olumsuzsa geri sayım)
function H.roket(t: number): number
	local g, f = H.gun(t)
	local kalk = (g + H.ROKET.bas) * H.GUN
	local d = t - kalk
	if f < 0.2 and g > 0 then
		d = t - (g - 1 + H.ROKET.bas) * H.GUN
	end
	return d
end

return H
