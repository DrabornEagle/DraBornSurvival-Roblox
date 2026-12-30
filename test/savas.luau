-- İstemci ile sunucu birlikte: sınıf yetenekleri, devler, afetler, tren, roket, inşa
return function(M, x)
	local rbx, workspace = M.rbx, M.workspace
	local V, C = rbx.Vector3.new, rbx.CFrame.new
	local S, oy, I, src, D = x.S, x.oy, x.I, x.src, M.D
	local Ktr = M.gerek.istemci(x.ist.Kontrol)
	local Y = M.gerek.sunucu(src.Yaratik)
	local function yer(px, pz)
		return V(px, D.yukseklik(px, pz) + 4, pz)
	end
	local function git(px, pz)
		oy.guvenliT = os.clock() + 9
		oy.kar:PivotTo(C(yer(px, pz)))
		M.ilerle(0.6)
	end
	local function bitir()
		for _, e in S.canlilar do
			if e.tur then
				Y.sil(e)
			end
		end
	end
	oy.c.lv, oy.c.coin = 20, 9000
	x.U.tazele(oy)
	oy.tanri = true
	if x.tur == "sinif" then
		assert(oy.c.cls == x.ne, "sınıf seçilemedi: " .. tostring(oy.c.cls))
		git(420, 300)
		local Canavar = M.gerek.sunucu(x.RSt.Ortak.Veri.Canavarlar)
		local ad = {}
		for k in Canavar do
			table.insert(ad, k)
		end
		table.sort(ad)
		for tur = 1, 4 do
			for i = 0, 3 do
				local k = ad[((tur - 1) * 4 + i) % #ad + 1]
				Y.dogur(k, oy.hrp.Position + V(8 + i * 4, 0, -6 + i * 4), 6)
			end
			M.ilerle(0.8)
			oy.mp, oy.cd = 999, {}
			Ktr.kilitle()
			for i = 1, 5 do
				Ktr.basla()
				M.ilerle(if i % 2 == 0 then 0.9 else 0.15)
				Ktr.birak()
				M.ilerle(0.35)
			end
			oy.mp, oy.cd = 999, {}
			Ktr.yetenek(tur)
			M.ilerle(1.6)
			Ktr.kac()
			Ktr.blok(true)
			M.ilerle(0.5)
			Ktr.blok(false)
			Ktr.iksir()
			M.ilerle(0.6)
			print(x.ne, "yetenek", tur, "canlı istemcide", #workspace.Canlilar:GetChildren(), "xp", oy.c.xp)
			bitir()
		end
	elseif x.tur == "dev" then
		local s = D.yer[S.Dev.ARENA[x.ne] or ""]
		local p = if s then V(s.x, s.y, s.z) else yer(500, 300)
		git(p.X + 26, p.Z)
		local ay
		if x.ne == "disliay" then
			_, ay = next(S.Dev.Aylar)
		end
		local b = S.Dev.dogur(x.ne, p, nil, ay)
		M.ilerle(3)
		assert(#workspace.Canlilar:GetChildren() > 0, "dev istemcide yok")
		for a, f in S.Dev.A[x.ne] do
			if a == "sal" and not ay then
				continue
			end
			b.act, b.sersem, b.gizli, b.evre = nil, nil, false, 2
			oy.hrp.CFrame = C(b.p + V(b.r + 14, 3, 6))
			f(b)
			M.ilerle(3)
			S.canliVur(b, 50, { oy = oy })
		end
		for _ = 1, 30 do
			if b.oldu then
				break
			end
			S.canliVur(b, b.max * 0.2, { oy = oy })
			M.ilerle(0.4)
		end
		M.ilerle(4)
		print(x.ne, "öldü", b.oldu == true)
	elseif x.tur == "afet" then
		git(300, 300)
		for _, a in x.ne:split(",") do
			workspace:SetAttribute("AfetT", workspace:GetServerTimeNow())
			workspace:SetAttribute("AfetZorla", a)
			M.ilerle(5)
			print("afet", a, S.H and S.H.olay and "" or "")
		end
	else
		-- inşa: bütün bloklar, ocak, sandık, tarla
		git(260, 330)
		oy.c.inv = {}
		oy.c.hot = 1
		local ad = {}
		for k, e in S.Esyalar do
			if e.type == "block" or e.type == "seed" or e.type == "station" then
				table.insert(ad, k)
			end
		end
		table.sort(ad)
		local once, konan = #workspace.Yapilar:GetDescendants(), {}
		for i, k in ad do
			oy.c.inv[1] = { k = k, n = 3 }
			if I.c then
				I.c.inv, I.c.hot = { { k = k, n = 3 } }, 1
			end
			oy.kirli = true
			git(260 + (i % 8) * 12, 330 + math.floor(i / 8) * 12)
			M.ilerle(0.3)
			local d = #workspace.Yapilar:GetDescendants()
			Ktr.basla()
			M.ilerle(0.3)
			Ktr.birak()
			if #workspace.Yapilar:GetDescendants() > d then
				table.insert(konan, k)
			end
		end
		print(`yerleştirme: {#konan}/{#ad}, parça +{#workspace.Yapilar:GetDescendants() - once}`)
		-- günün her saati ve havası
		for _, h in { "clear", "rain", "storm", "snow", "sand", "fog", "dust" } do
			workspace:SetAttribute("HavaZorla", h)
			M.ilerle(1)
		end
		workspace:SetAttribute("HavaZorla", nil)
		for _, y in D.yerler do
			git(y.x + 30, y.z + 30)
		end
		print("bütün yerler gezildi", #D.yerler)
		-- tren ve roket
		local t0 = workspace:GetAttribute("T0")
		for k = 1, 24 do
			workspace:SetAttribute("T0", t0 - k * 50)
			M.ilerle(0.5)
		end
		print("bir gün geçti")
	end
	bitir()
end
