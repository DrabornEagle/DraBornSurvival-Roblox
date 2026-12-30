local D = require("./dok")
local M = D.M
local C = M.rbx.CFrame.new
local X = M.gerek.istemci(M.game:GetService("ReplicatedStorage").Ortak.Modeller)
local o = {}
local function ekle(ad, b, olc)
	local r = X.kur(b, olc or 1, ad)
	local cik = X.durus(r, C(0, 0, 0))
	for i, q in r.parca do q.CFrame = cik[i] end
	o[ad] = D.model(r.model)
	print(ad, #r.parca)
end
for k, f in X.tarif do ekle(k, f()) end
for k in X.AYR do ekle("ay_" .. (k == "" and "dis" or k), X.ay(k)) end
ekle("ejder", X.ejder(1)) ; ekle("roket", X.roket())
for i = 1, 4 do ekle("vagon" .. i, X.vagon(i)) end
D.yaz(M.args[2], o)
