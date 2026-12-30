--!strict
--!native
--!optimize 2
-- Ortak yardımcılar: sayı, gürültü, rastgele, renk
local O = {}

local floor, noise, clamp = math.floor, math.noise, math.clamp

function O.lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

--- a..b aralığında yumuşak 0..1 geçişi (a > b olabilir)
function O.smooth(a: number, b: number, x: number): number
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

--- 0..1 arası, her cihazda aynı sonuç veren karma
function O.hash2(x: number, z: number, s: number?): number
	local n = (floor(x) * 374761393 + floor(z) * 668265263 + (s or 0) * 1442695 + 917531) % 4294967296
	n = bit32.bxor(n, bit32.rshift(n, 15))
	n = (n * 1103515) % 4294967296
	n = bit32.bxor(n, bit32.rshift(n, 13))
	n = (n * 1376312) % 4294967296
	n = bit32.bxor(n, bit32.rshift(n, 16))
	return n / 4294967296
end

--- kabaca -1..1 aralığında katmanlı gürültü
function O.fbm(x: number, z: number, okt: number, s: number): number
	local a, f, t, n = 1, 1, 0, 0
	for i = 1, okt do
		t += noise(x * f + s * 3.17, z * f - s * 1.93, s + i * 7.31) * a
		n += a
		a *= 0.5
		f *= 2.03
	end
	return t / n * 1.9
end

function O.ridge(x: number, z: number, okt: number, s: number): number
	local a, f, t, n = 1, 1, 0, 0
	for i = 1, okt do
		local v = 1 - math.abs(noise(x * f + s * 2.11, z * f + s * 0.77, s + i * 5.17)) * 2
		t += v * v * a
		n += a
		a *= 0.5
		f *= 2.05
	end
	return clamp(t / n, 0, 1)
end

function O.renk(h: string): Color3
	return Color3.fromHex(h)
end

function O.rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

--- düz bir anahtar listesini kopyalar
function O.kopya<T>(t: T): T
	if type(t) ~= "table" then
		return t
	end
	local n = {}
	for k, v in t :: any do
		n[k] = O.kopya(v)
	end
	return n :: any
end

function O.duzUzak(a: Vector3, b: Vector3): number
	local dx, dz = a.X - b.X, a.Z - b.Z
	return math.sqrt(dx * dx + dz * dz)
end

function O.yaw(dx: number, dz: number): number
	return math.atan2(-dx, -dz)
end

--- yaw açısının baktığı yön (Roblox: -Z ileri)
function O.yon(yaw: number): Vector3
	return Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
end

function O.acifark(a: number, b: number): number
	return (a - b + math.pi) % (2 * math.pi) - math.pi
end

return O
