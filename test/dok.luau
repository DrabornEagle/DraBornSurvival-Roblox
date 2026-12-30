-- modelleri JSON'a döker
local M = require("./motor")
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local D = {}
function D.parca(q, cf)
	local x, y, z, a, b, c, d, e, f, g, h, i = (cf or q.CFrame):GetComponents()
	local r = q.Color
	local t = q.ClassName == "WedgePart" and "w" or q.ClassName == "CornerWedgePart" and "c" or "k"
	local s = q.Size
	local sm = q:FindFirstChildWhichIsA("SpecialMesh")
	if q.ClassName == "Part" then
		t = q.Shape.Name == "Cylinder" and "s" or q.Shape.Name == "Ball" and "y" or (sm and sm.MeshType.Name == "Sphere") and "y" or "k"
	end
	local function n(v)
		return math.round(v * 1000) / 1000
	end
	return { t, n(x), n(y), n(z), n(a), n(b), n(c), n(d), n(e), n(f), n(g), n(h), n(i), n(s.X), n(s.Y), n(s.Z), math.floor(r.R * 255), math.floor(r.G * 255), math.floor(r.B * 255), q.Material.Name, n(q.Transparency) }
end
function D.model(m)
	local l = {}
	for _, q in m:GetDescendants() do
		if q:IsA("BasePart") and q.Transparency < 0.99 then
			table.insert(l, D.parca(q))
		end
	end
	return l
end
function D.yaz(yol, t)
	fs.writeFile(yol, serde.encode("json", t))
end
D.M = M
return D
