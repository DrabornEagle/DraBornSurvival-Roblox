--!strict
-- Parça kurma yardımcıları (yapılar, eşya modelleri, yaratıklar)
local P = {}
local M = Enum.Material
export type Ust = Instance?

function P.kutu(ust: Ust, b: Vector3, cf: CFrame, renk: Color3, mal: Enum.Material?, say: number?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = b
	p.CFrame = cf
	p.Color = renk
	p.Material = mal or M.SmoothPlastic
	if say then
		p.Transparency = say
	end
	p.Parent = ust
	return p
end

--- yatayda cap, dikeyde boy: ayakta silindir
function P.silindir(ust: Ust, boy: number, cap: number, cf: CFrame, renk: Color3, mal: Enum.Material?): Part
	local p = P.kutu(nil, Vector3.new(boy, cap, cap), cf * CFrame.Angles(0, 0, math.pi / 2), renk, mal)
	p.Shape = Enum.PartType.Cylinder
	p.Parent = ust
	return p
end

function P.top(ust: Ust, cap: number, cf: CFrame, renk: Color3, mal: Enum.Material?): Part
	local p = P.kutu(nil, Vector3.new(cap, cap, cap), cf, renk, mal)
	p.Shape = Enum.PartType.Ball
	p.Parent = ust
	return p
end

function P.kama(ust: Ust, b: Vector3, cf: CFrame, renk: Color3, mal: Enum.Material?): WedgePart
	local p = Instance.new("WedgePart")
	p.Anchored = true
	p.CanTouch = false
	p.Size = b
	p.CFrame = cf
	p.Color = renk
	p.Material = mal or M.SmoothPlastic
	p.Parent = ust
	return p
end

--- elipsoit (SpecialMesh küre)
function P.yumru(ust: Ust, b: Vector3, cf: CFrame, renk: Color3, mal: Enum.Material?): Part
	local p = P.kutu(nil, b, cf, renk, mal)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	p.Parent = ust
	return p
end

function P.isik(ust: Instance, renk: Color3, menzil: number, guc: number?): PointLight
	local l = Instance.new("PointLight")
	l.Color = renk
	l.Range = menzil
	l.Brightness = guc or 1.4
	l.Shadows = false
	l.Parent = ust
	return l
end

function P.ates(ust: Instance, boy: number, renk: Color3?): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = "Ates"
	e.Texture = "rbxasset://textures/particles/fire_main.dds"
	e.Color = ColorSequence.new(renk or Color3.fromRGB(255, 170, 70), Color3.fromRGB(255, 70, 20))
	e.LightEmission = 0.9
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, boy), NumberSequenceKeypoint.new(0.4, boy * 1.2), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new(0.25, 1)
	e.Lifetime = NumberRange.new(0.4, 0.8)
	e.Rate = 16
	e.Speed = NumberRange.new(boy * 2, boy * 3)
	e.SpreadAngle = Vector2.new(14, 14)
	e.Parent = ust
	return e
end

return P
