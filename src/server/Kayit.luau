--!strict
-- Kalıcı kayıt: oyuncu başına üç kahraman, en iyiler listesi
local DSS = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Ortak = game:GetService("ReplicatedStorage"):WaitForChild("Ortak")
local K = require(Ortak:WaitForChild("Karakter") :: ModuleScript) :: any
local Y = {}
local depo: DataStore?, sirali: { [string]: OrderedDataStore } = nil, {}
pcall(function()
	depo = DSS:GetDataStore("DraBornKahraman1")
	for _, k in { "seviye", "dev", "ay" } do
		sirali[k] = DSS:GetOrderedDataStore("DraBornEnIyi1_" .. k)
	end
end)
Y.acik = depo ~= nil

local function dene(f: () -> any, n: number): (boolean, any)
	local ok, h
	for i = 1, n do
		ok, h = pcall(f)
		if ok then
			return true, h
		end
		task.wait(i * 1.2)
	end
	return false, h
end

--- hesap: { yuva = {kahraman|false ×3}, son, ayar }
function Y.yukle(id: number): (any, boolean)
	local bos = { v = 1, yuva = { false, false, false }, ayar = {} }
	if not depo then
		return bos, false
	end
	local ok, h = dene(function()
		return (depo :: DataStore):GetAsync("User_" .. id)
	end, 4)
	if not ok then
		warn("[kayıt] okunamadı: " .. tostring(h))
		return bos, false
	end
	if type(h) ~= "table" then
		return bos, true
	end
	for i = 1, 3 do
		local y = h.yuva and (h.yuva[i] or h.yuva[tostring(i)])
		if type(y) == "table" then
			local o2, c = pcall(K.onar, y)
			bos.yuva[i] = if o2 then c else y
		end
	end
	bos.ayar = if type(h.ayar) == "table" then h.ayar else {}
	bos.son = h.son
	return bos, true
end

function Y.kaydet(id: number, hesap: any): boolean
	if not depo then
		return false
	end
	local ok, h = dene(function()
		return (depo :: DataStore):UpdateAsync("User_" .. id, function(eski)
			-- daha yeni bir oturumun kaydının üstüne yazma
			if type(eski) == "table" and type(eski.damga) == "number" and hesap.damga and eski.damga > hesap.damga + 1 then
				return nil
			end
			return hesap, { id }
		end)
	end, 3)
	if not ok then
		warn("[kayıt] yazılamadı: " .. tostring(h))
	end
	return ok
end

function Y.puan(id: number, k: string, n: number)
	local d = sirali[k]
	if d and n > 0 then
		pcall(function()
			d:SetAsync(tostring(id), n)
		end)
	end
end

local onbellek, onbT = {} :: { [string]: any }, 0
function Y.enIyiler(): { [string]: any }
	if os.clock() - onbT < 90 and next(onbellek) then
		return onbellek
	end
	onbT = os.clock()
	local Players = game:GetService("Players")
	for k, d in sirali do
		pcall(function()
			local l = {}
			for _, e in d:GetSortedAsync(false, 15):GetCurrentPage() do
				local ad = "Oyuncu"
				pcall(function()
					ad = Players:GetNameFromUserIdAsync(tonumber(e.key) :: number)
				end)
				table.insert(l, { ad = ad, n = e.value })
			end
			onbellek[k] = l
		end)
	end
	return onbellek
end
Y.Http = HttpService
return Y
