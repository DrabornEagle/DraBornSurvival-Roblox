-- Roblox arayüz yerleşiminin taklidi: UDim2, UIScale, liste, ızgara, dolgu, otomatik boy. Mutlak yer ve boyları hesaplar.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
return function(M, W, H)
	local HARF = serde.decode("json", fs.readFile("harfler.json"))
	local V2 = M.rbx.Vector2.new
	local L = { W = W, H = H }
	local kut = {} -- nesne → {x,y,w,h,s}
	local icer = {} -- liste → içerik boyu
	local function font(o)
		local n = o.Font.Name
		return if n == "GothamBlack" then "G900" elseif n == "GothamBold" then "G700" elseif n == "Fondamento" then "F" else "G500"
	end
	local function en(t, f, b)
		local g, q = HARF[f], 0
		for _, c in utf8.codes(t) do
			q += (g[utf8.char(c)] or (if c == 0xFE0F then 0 elseif c > 0x2000 then 1.15 else 0.6))
		end
		return q * b * (if f == "F" then 1 else 0.94)
	end
	L.en = en
	local function metin(o, gen, s, boy)
		local t = o.Text
		if o.RichText then
			t = t:gsub("<[^>]*>", "")
		end
		local f = font(o)
		local b = boy or o.TextSize * s
		local top, sat = 0, 0
		for _, par in t:split("\n") do
			if o.TextWrapped and gen > 0 then
				local x, say = 0, 1
				local bos = en(" ", f, b)
				for _, k in par:split(" ") do
					local w = en(k, f, b)
					if x > 0 and x + bos + w > gen + 0.5 then
						say += 1
						top = math.max(top, x)
						x = w
					else
						x += (if x > 0 then bos else 0) + w
					end
				end
				top = math.max(top, x)
				sat += say
			else
				top = math.max(top, en(par, f, b))
				sat += 1
			end
		end
		return top, sat * b * 1.0 * (o.LineHeight or 1) * 1.17
	end
	L.metin = metin
	local function ilk(o, s)
		return o:FindFirstChildOfClass(s)
	end
	local function yazili(o)
		return o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
	end
	local function ud(u, p, s)
		return u.Scale * p + u.Offset * s
	end
	local function dolgu(o, w, h, s)
		local p = ilk(o, "UIPadding")
		if not p then
			return 0, 0, 0, 0
		end
		return ud(p.PaddingLeft, w, s), ud(p.PaddingTop, h, s), ud(p.PaddingRight, w, s), ud(p.PaddingBottom, h, s)
	end
	local function cocuk(o)
		local l = {}
		for _, c in o:GetChildren() do
			if c:IsA("GuiObject") and c.Visible then
				table.insert(l, c)
			end
		end
		return l
	end
	local boyu
	--- içeriğin kapladığı alan
	local function icerik(o, w, h, s)
		local l = cocuk(o)
		local li, gr = ilk(o, "UIListLayout"), ilk(o, "UIGridLayout")
		if gr then
			local cw, ch = ud(gr.CellSize.X, w, s), ud(gr.CellSize.Y, h, s)
			local px, py = ud(gr.CellPadding.X, w, s), ud(gr.CellPadding.Y, h, s)
			local n = math.max(1, math.floor((w + px + 0.01) / (cw + px)))
			local r = math.ceil(#l / n)
			return math.min(#l, n) * (cw + px) - px, r * (ch + py) - py
		end
		local x, y = 0, 0
		if li then
			local yat = li.FillDirection.Name == "Horizontal"
			local ara = ud(li.Padding, if yat then w else h, s)
			if yat and li.Wraps then
				local sx, sh, ty = 0, 0, 0
				for _, c in l do
					local cw, ch = boyu(c, w, h, s)
					if sx > 0 and sx + cw > w + 0.5 then
						ty += sh + ara
						x = math.max(x, sx - ara)
						sx, sh = 0, 0
					end
					sx += cw + ara
					sh = math.max(sh, ch)
				end
				return math.max(x, sx - ara), ty + sh
			end
			for i, c in l do
				local cw, ch = boyu(c, w, h, s)
				if yat then
					x += cw + (if i > 1 then ara else 0)
					y = math.max(y, ch)
				else
					y += ch + (if i > 1 then ara else 0)
					x = math.max(x, cw)
				end
			end
			return x, y
		end
		for _, c in l do
			local cw, ch = boyu(c, w, h, s)
			local p, a = c.Position, c.AnchorPoint
			x = math.max(x, ud(p.X, w, s) - a.X * cw + cw)
			y = math.max(y, ud(p.Y, h, s) - a.Y * ch + ch)
		end
		return x, y
	end
	function boyu(o, pw, ph, s)
		local u = ilk(o, "UIScale")
		local k = if u then u.Scale else 1
		local z = o.Size
		local w, h = ud(z.X, pw, s) * k, ud(z.Y, ph, s) * k
		local sc = o.SizeConstraint.Name
		if sc == "RelativeYY" then
			w = ud(z.X, ph, s) * k
		elseif sc == "RelativeXX" then
			h = ud(z.Y, pw, s) * k
		end
		local s2 = s * k
		local a = o.AutomaticSize.Name
		if a ~= "None" then
			local l, t, r, b = dolgu(o, w, h, s2)
			local iw, ih = icerik(o, math.max(0, w - l - r), math.max(0, h - t - b), s2)
			if yazili(o) and o.Text ~= "" then
				local tw, th = metin(o, if a == "Y" then w - l - r else 0, s2)
				iw, ih = math.max(iw, tw), math.max(ih, th)
			end
			if a == "X" or a == "XY" then
				w = math.max(w, iw + l + r)
			end
			if a == "Y" or a == "XY" then
				h = math.max(h, ih + t + b)
			end
		end
		local q = ilk(o, "UISizeConstraint")
		if q then
			w = math.clamp(w, q.MinSize.X * s, math.max(q.MinSize.X, q.MaxSize.X) * s)
			h = math.clamp(h, q.MinSize.Y * s, math.max(q.MinSize.Y, q.MaxSize.Y) * s)
		end
		local ar = ilk(o, "UIAspectRatioConstraint")
		if ar then
			if w / h > ar.AspectRatio then
				w = h * ar.AspectRatio
			else
				h = w / ar.AspectRatio
			end
		end
		return w, h, s2
	end
	local yer
	local function icine(o, x, y, w, h, s)
		local l, t, r, b = dolgu(o, w, h, s)
		x += l
		y += t
		w = math.max(0, w - l - r)
		h = math.max(0, h - t - b)
		if o:IsA("ScrollingFrame") then
			local cw, ch = math.max(w, ud(o.CanvasSize.X, w, s)), math.max(h, ud(o.CanvasSize.Y, h, s))
			local ac = o.AutomaticCanvasSize.Name
			if ac ~= "None" then
				local iw, ih = icerik(o, w, h, s)
				if ac == "Y" or ac == "XY" then
					ch = math.max(ch, ih)
				end
				if ac == "X" or ac == "XY" then
					cw = math.max(cw, iw)
				end
			end
			icer[o] = V2(cw, ch)
			local cp = o.CanvasPosition
			x -= math.clamp(cp.X, 0, cw - w)
			y -= math.clamp(cp.Y, 0, ch - h)
			if ac == "None" then
				w, h = cw, ch
			end
		end
		local lst = cocuk(o)
		local li, gr = ilk(o, "UIListLayout"), ilk(o, "UIGridLayout")
		if li or gr then
			local sr = (li or gr).SortOrder.Name == "LayoutOrder"
			local sira = {}
			for i, c in lst do
				sira[c] = i
			end
			table.sort(lst, function(a, c)
				if sr and a.LayoutOrder ~= c.LayoutOrder then
					return a.LayoutOrder < c.LayoutOrder
				end
				return sira[a] < sira[c]
			end)
		end
		if gr then
			local cw, ch = ud(gr.CellSize.X, w, s), ud(gr.CellSize.Y, h, s)
			local px, py = ud(gr.CellPadding.X, w, s), ud(gr.CellPadding.Y, h, s)
			local n = math.max(1, math.floor((w + px + 0.01) / (cw + px)))
			for i, c in lst do
				yer(c, x + ((i - 1) % n) * (cw + px), y + ((i - 1) // n) * (ch + py), cw, ch, s)
			end
		elseif li then
			local yat = li.FillDirection.Name == "Horizontal"
			local ara = ud(li.Padding, if yat then w else h, s)
			local iw, ih = icerik(o, w, h, s)
			local hz, vz = li.HorizontalAlignment.Name, li.VerticalAlignment.Name
			local fx = if hz == "Center" then 0.5 elseif hz == "Right" then 1 else 0
			local fy = if vz == "Center" then 0.5 elseif vz == "Bottom" then 1 else 0
			local cx, cy = 0, 0
			local sh = 0
			for _, c in lst do
				local cw, ch, s2 = boyu(c, w, h, s)
				if yat then
					if li.Wraps and cx > 0 and cx + cw > w + 0.5 then
						cx = 0
						cy += sh + ara
						sh = 0
					end
					yer(c, x + (w - iw) * (if li.Wraps then 0 else fx) + cx, y + (if li.Wraps then cy else (h - ch) * fy), cw, ch, s2)
					cx += cw + ara
					sh = math.max(sh, ch)
				else
					yer(c, x + (w - cw) * fx, y + (h - ih) * fy + cy, cw, ch, s2)
					cy += ch + ara
				end
			end
		else
			for _, c in lst do
				local cw, ch, s2 = boyu(c, w, h, s)
				local p, a = c.Position, c.AnchorPoint
				yer(c, x + ud(p.X, w, s) - a.X * cw, y + ud(p.Y, h, s) - a.Y * ch, cw, ch, s2)
			end
		end
	end
	function yer(o, x, y, w, h, s)
		kut[o] = { x, y, w, h, s }
		icine(o, x, y, w, h, s)
	end
	local kare = -1
	function L.hesap(zorla)
		if kare == M.kareNo and not zorla then
			return
		end
		kare = M.kareNo
		kut, icer = {}, {}
		if not M.oyuncu then
			return
		end
		for _, g in M.oyuncu.PlayerGui:GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled then
				kut[g] = { 0, 0, W, H, 1 }
				icine(g, 0, 0, W, H, 1)
			end
		end
	end
	function L.kutu(o)
		return kut[o]
	end
	local function al(f)
		return function(o)
			L.hesap()
			local k = kut[o]
			return if k then f(k, o) else V2(0, 0)
		end
	end
	M.ozellik("GuiObject", "AbsoluteSize", al(function(k)
		return V2(k[3], k[4])
	end))
	M.ozellik("GuiObject", "AbsolutePosition", al(function(k)
		return V2(k[1], k[2])
	end))
	M.ozellik("ScrollingFrame", "AbsoluteWindowSize", al(function(k)
		return V2(k[3], k[4])
	end))
	M.ozellik("ScrollingFrame", "AbsoluteCanvasSize", function(o)
		L.hesap()
		return icer[o] or V2(0, 0)
	end)
	M.ozellik("ScreenGui", "AbsoluteSize", V2(W, H))
	-- Roblox menüsü ve sohbet düğmesi sol üstte durur
	M.ozellik("GuiService", "TopbarInset", function()
		return M.rbx.Rect.new(166, 11, W - 8, 55)
	end)
	M.ozellik("Camera", "ViewportSize", V2(W, H))
	--- boyama ağacı
	local function n(v)
		return math.round(v * 100) / 100
	end
	local function rk(c)
		return string.format("#%02x%02x%02x", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
	end
	local function gec(g)
		local o = { a = g.Rotation, k = {} }
		for _, q in g.Color.Keypoints do
			table.insert(o.k, { n(q.Time), rk(q.Value) })
		end
		o.t = {}
		for _, q in g.Transparency.Keypoints do
			table.insert(o.t, { n(q.Time), n(q.Value) })
		end
		return o
	end
	local function boya(o, ux, uy)
		local k = kut[o]
		if not k then
			return nil
		end
		local d = { ad = o.Name, x = n(k[1] - ux), y = n(k[2] - uy), w = n(k[3]), h = n(k[4]), z = o.ZIndex, r = o.Rotation, bg = rk(o.BackgroundColor3), bt = n(o.BackgroundTransparency), clip = o.ClipsDescendants or o:IsA("ScrollingFrame"), c = {} }
		for _, q in o:GetChildren() do
			if q:IsA("UICorner") then
				d.kose = n(math.min(ud(q.CornerRadius, math.min(k[3], k[4]), k[5]), math.min(k[3], k[4]) / 2))
			elseif q:IsA("UIStroke") and q.Enabled then
				local t = { r = rk(q.Color), k = n(q.Thickness), t = n(q.Transparency) }
				if q.ApplyStrokeMode.Name == "Border" or not yazili(o) then
					d.ciz = t
				else
					d.yciz = t
				end
			elseif q:IsA("UIGradient") and q.Enabled then
				d.gec = gec(q)
			end
		end
		if yazili(o) and o.Text ~= "" then
			local b = o.TextSize * k[5]
			local l, t, r, a = dolgu(o, k[3], k[4], k[5])
			if o.TextScaled then
				local en_, bo = 1, 100
				local cs = ilk(o, "UITextSizeConstraint")
				if cs then
					en_, bo = cs.MinTextSize, cs.MaxTextSize
				end
				b = bo
				while b > en_ do
					local tw, th = metin(o, k[3], 1, b)
					if th <= k[4] and (tw <= k[3]) then
						break
					end
					b -= 1
				end
			end
			d.yazi = { t = o.Text, f = font(o), b = n(b), r = rk(o.TextColor3), s = n(o.TextTransparency), x = o.TextXAlignment.Name, y = o.TextYAlignment.Name, w = o.TextWrapped, rich = o.RichText, d = { n(l), n(t), n(r), n(a) }, lh = o.LineHeight }
			local tw, th = metin(o, if o.TextWrapped then k[3] - l - r else 0, k[5], b)
			d.tas = (tw > k[3] - l - r + 2 and o.TextTruncate.Name == "None") or th > k[4] - t - a + 6
		end
		if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.Image ~= "" then
			d.img = { u = o.Image, ox = o.ImageRectOffset.X, oy = o.ImageRectOffset.Y, sw = o.ImageRectSize.X, sh = o.ImageRectSize.Y, t = n(o.ImageTransparency), fit = o.ScaleType.Name, r = rk(o.ImageColor3) }
		elseif o:IsA("ViewportFrame") then
			d.vp = true
		end
		for i, c in o:GetChildren() do
			if c:IsA("GuiObject") and c.Visible then
				local q = boya(c, k[1], k[2])
				if q then
					q.i = i
					table.insert(d.c, q)
				end
			end
		end
		return d
	end
	function L.dok()
		L.hesap(true)
		local o = {}
		for _, g in M.oyuncu.PlayerGui:GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled then
				local e = { ad = g.Name, z = g.DisplayOrder, x = 0, y = 0, w = W, h = H, bt = 1, bg = "#000000", r = 0, c = {} }
				for i, c in g:GetChildren() do
					if c:IsA("GuiObject") and c.Visible then
						local q = boya(c, 0, 0)
						if q then
							q.i = i
							table.insert(e.c, q)
						end
					end
				end
				table.insert(o, e)
			end
		end
		return o
	end
	--- küçük düğme, taşan yazı ve ekran dışı denetimi
	function L.denetle(ad)
		L.hesap(true)
		local sor = {}
		local function gez(o, kx, ky, kw, kh, kay)
			for _, c in o:GetChildren() do
				if c:IsA("GuiObject") and c.Visible then
					local k = kut[c]
					if k then
						local x0, y0, x1, y1 = math.max(kx, k[1]), math.max(ky, k[2]), math.min(kx + kw, k[1] + k[3]), math.min(ky + kh, k[2] + k[4])
						local gor = x1 > x0 and y1 > y0
						if gor and c:IsA("GuiButton") and c.Active ~= false and k[3] < W * 0.9 then
							if math.min(k[3], k[4]) < 33 then
								table.insert(sor, `küçük düğme {c:GetFullName():sub(-70)} {math.floor(k[3])}×{math.floor(k[4])}`)
							end
							if not kay and (k[1] < -2 or k[2] < -2 or k[1] + k[3] > W + 2 or k[2] + k[4] > H + 2) then
								table.insert(sor, `ekran dışı düğme {c:GetFullName():sub(-70)} {math.floor(k[1])},{math.floor(k[2])}`)
							end
						end
						if gor and yazili(c) and c.Text ~= "" and c.TextTransparency < 1 and not c.TextScaled then
							local l, t, r, a = dolgu(c, k[3], k[4], k[5])
							local tw, th = metin(c, if c.TextWrapped then k[3] - l - r else 0, k[5])
							if c.TextTruncate.Name == "None" and tw > k[3] - l - r + 3 and c.AutomaticSize.Name == "None" then
								table.insert(sor, `yazı sığmıyor: "{c.Text:sub(1, 40)}" {math.floor(tw)} > {math.floor(k[3] - l - r)}`)
							elseif c.TextWrapped and th > k[4] - t - a + 5 then
								table.insert(sor, `yazı alta taşıyor: "{c.Text:sub(1, 50)}" {math.floor(th)} > {math.floor(k[4] - t - a)}`)
							end
							if c.TextSize * k[5] < 9.6 then
								table.insert(sor, `yazı çok küçük: "{c.Text:sub(1, 30)}" {c.TextSize * k[5]}`)
							end
						end
						local kes = c.ClipsDescendants or c:IsA("ScrollingFrame")
						if kes then
							if gor then
								gez(c, x0, y0, x1 - x0, y1 - y0, kay or c:IsA("ScrollingFrame"))
							end
						else
							gez(c, kx, ky, kw, kh, kay)
						end
					end
				end
			end
		end
		for _, g in M.oyuncu.PlayerGui:GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled then
				gez(g, 0, 0, W, H, false)
			end
		end
		for _, q in sor do
			print(`  [{ad}] {q}`)
		end
		return #sor
	end
	return L
end
