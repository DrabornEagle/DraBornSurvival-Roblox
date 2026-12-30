-- Duman testi: Roblox'un kendi motorunda (Open Cloud "Luau Execution") çalışır. Yayın hattı gönderir.
-- Bütün modüller yüklenir, dünya gerçekten kurulur, bir yaratık ve bir dev doğurulup kalp atışı işletilir.
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local Log = game:GetService("LogService")
local sorun = {}
local function not_(t)
	if #sorun < 40 then
		table.insert(sorun, tostring(t):sub(1, 400))
	end
end
local bag = Log.MessageOut:Connect(function(m, tur)
	if tur == Enum.MessageType.MessageError or (tur == Enum.MessageType.MessageWarning and not m:find("DataStore") and not m:find("kay[ıi]t")) then
		not_(m)
	end
end)
local function dene(ad, f)
	local ok, h = xpcall(f, function(e)
		return tostring(e) .. " @ " .. debug.traceback():sub(1, 300)
	end)
	if not ok then
		not_(ad .. ": " .. h)
	end
	return ok
end
for _, m in RS.Ortak:GetDescendants() do
	if m:IsA("ModuleScript") then
		dene("modül " .. m:GetFullName(), function()
			require(m)
		end)
	end
end
local t0 = os.clock()
task.spawn(function()
	dene("açılış", function()
		require(SSS.Sunucu.Acilis)()
	end)
end)
while not workspace:GetAttribute("Bitti") and os.clock() - t0 < 200 do
	task.wait(0.25)
end
local kurulus = os.clock() - t0
local n = 0
for _, k in { workspace.Dunya, workspace.Yapilar } do
	for _, q in k:GetDescendants() do
		if q:IsA("BasePart") then
			n += 1
		end
	end
end
if not workspace:GetAttribute("Bitti") then
	not_("dünya 200 sn içinde bitmedi, Hazir=" .. tostring(workspace:GetAttribute("Hazir")))
end
local D = require(RS.Ortak.Dunya)
local zemin = 0
local pr = RaycastParams.new()
pr.FilterType = Enum.RaycastFilterType.Include
pr.FilterDescendantsInstances = { workspace.Terrain }
for _, y in D.yerler do
	local h = D.yukseklik(y.x, y.z)
	local r = workspace:Raycast(Vector3.new(y.x, h + 60, y.z), Vector3.new(0, -140, 0), pr)
	if r and math.abs(r.Position.Y - h) < 8 then
		zemin += 1
	end
end
if zemin < #D.yerler * 0.8 then
	not_(`arazi eksik: {zemin}/{#D.yerler} yerin zemini var`)
end
dene("yaratık", function()
	local Y = require(SSS.Sunucu.Yaratik)
	local B = require(RS.Ortak.Veri.Canavarlar)
	local i = 0
	for ad in B do
		i += 1
		local x, z = D.yer.home.x + 170 + i * 9, D.yer.home.z + (i % 5) * 9
		Y.dogur(ad, Vector3.new(x, D.yukseklik(x, z) + 3, z))
		if i >= 12 then
			break
		end
	end
end)
task.wait(6)
local canli = #workspace.Canlilar:GetChildren()
if canli < 5 then
	not_("yaratıklar doğmadı: " .. canli)
end
bag:Disconnect()
print(`[duman] kuruluş {math.floor(kurulus * 10) / 10} sn, parça {n}, zemin {zemin}/{#D.yerler}, canlı {canli}, sorun {#sorun}`)
return { kurulus = kurulus, parca = n, zemin = zemin, yer = #D.yerler, canli = canli, sorun = sorun, bellek = game:GetService("Stats"):GetTotalMemoryUsageMb() }
