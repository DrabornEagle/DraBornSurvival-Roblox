-- yer listesini yazar
local M = require("./motor")
local D = M.gerek.sunucu(M.game:GetService("ReplicatedStorage").Ortak.Dunya)
for _, y in D.yerler do
	print(y.key, y.ad, y.tip, math.floor(y.x), math.floor(y.z), y.r, y.dev or "")
end
