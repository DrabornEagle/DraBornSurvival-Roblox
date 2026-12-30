--!nocheck
-- Yaratıklar.
local C: { [string]: any } = {
	curuk = { key = "curuk", name = "Çürük", hp = 34, dmg = 9, spd = 2.6, xp = 12, ai = "melee", r = 0.42, h = 1.8, rng = 1.7, cd = 1.5, drops = {{"fiber", 0.5, 1, 2}, {"bonepiece", 0.25, 1, 1}, {"bread", 0.06, 1, 1}}, col = "#8fb84a", coin = 2, snd = "zombie", sc = 1 },
	kumsarik = { key = "kumsarik", name = "Kum Sargın", hp = 42, dmg = 11, spd = 2.7, xp = 16, ai = "melee", r = 0.42, h = 1.8, rng = 1.7, cd = 1.5, drops = {{"wool", 0.5, 1, 2}, {"bonepiece", 0.3, 1, 1}, {"rawgold", 0.12, 1, 1}}, col = "#e8d6a8", coin = 3, snd = "zombie", sc = 1 },
	ayazcuruk = { key = "ayazcuruk", name = "Ayaz Çürük", hp = 46, dmg = 11, spd = 2.4, xp = 17, ai = "melee", r = 0.42, h = 1.8, rng = 1.7, cd = 1.6, drops = {{"frostlily", 0.3, 1, 1}, {"gem", 0.15, 1, 1}, {"bonepiece", 0.3, 1, 1}}, col = "#bdf3ff", coin = 3, snd = "zombie", sc = 1 },
	agci = { key = "agci", name = "Ağcı", hp = 28, dmg = 8, spd = 3.8, xp = 14, ai = "leap", r = 0.7, h = 1, rng = 1.8, cd = 1.2, drops = {{"silk", 0.75, 1, 2}}, col = "#ff3b5c", coin = 2, snd = "spider", sc = 1 },
	kumagci = { key = "kumagci", name = "Kum Ağcısı", hp = 34, dmg = 10, spd = 3.9, xp = 17, ai = "leap", r = 0.7, h = 1, rng = 1.8, cd = 1.2, drops = {{"silk", 0.75, 1, 2}}, col = "#2fe8d4", coin = 3, snd = "spider", sc = 1 },
	buzagci = { key = "buzagci", name = "Buz Ağcısı", hp = 36, dmg = 10, spd = 3.6, xp = 18, ai = "leap", r = 0.7, h = 1, rng = 1.8, cd = 1.3, drops = {{"silk", 0.8, 1, 2}, {"gem", 0.12, 1, 1}}, col = "#59c8ff", coin = 3, snd = "spider", sc = 1 },
	kemikokcu = { key = "kemikokcu", name = "Kemik Okçu", hp = 28, dmg = 9, spd = 2.6, xp = 16, ai = "ranged", r = 0.4, h = 1.85, rng = 17, cd = 2.1, drops = {{"bonepiece", 0.8, 1, 2}, {"arrow", 0.7, 2, 6}}, col = "#b06bff", coin = 3, snd = "", sc = 1 },
	fitil = { key = "fitil", name = "Fitil", hp = 24, dmg = 34, spd = 3, xp = 18, ai = "bomb", r = 0.5, h = 1.3, rng = 2.3, cd = 1.4, drops = {{"spore", 0.9, 1, 2}}, col = "#ff7a1c", coin = 3, snd = "", sc = 1 },
	kandil = { key = "kandil", name = "Hayalet Kandil", hp = 38, dmg = 12, spd = 2.8, xp = 24, ai = "ghost", r = 0.5, h = 2, rng = 13, cd = 2.4, drops = {{"ectoplasm", 0.8, 1, 2}}, col = "#6affd8", coin = 5, snd = "", sc = 1 },
	ifrit = { key = "ifrit", name = "Kor İfrit", hp = 44, dmg = 13, spd = 3, xp = 28, ai = "caster", r = 0.42, h = 1.3, rng = 13, cd = 2.2, drops = {{"ember", 0.7, 1, 2}, {"coal", 0.5, 1, 3}}, col = "#ff8a2a", coin = 6, snd = "", sc = 1 },
	bekci = { key = "bekci", name = "Taş Bekçi", hp = 190, dmg = 24, spd = 1.9, xp = 90, ai = "slam", r = 1, h = 2.9, rng = 2.9, cd = 2.6, drops = {{"golemcore", 1, 1, 1}, {"rawiron", 0.8, 2, 5}, {"rawsky", 0.4, 1, 2}}, col = "#ffb347", coin = 24, snd = "", sc = 1 },
	yunak = { key = "yunak", name = "Yünak", hp = 22, dmg = 0, spd = 1.4, xp = 4, ai = "passive", r = 0.55, h = 1.2, rng = 0, cd = 0, drops = {{"wool", 1, 1, 3}, {"rawmeat", 0.8, 1, 2}}, col = "#f6ead8", coin = 0, snd = "animal", sc = 1 },
	geyik = { key = "geyik", name = "Çayır Geyiği", hp = 26, dmg = 0, spd = 1.8, xp = 5, ai = "passive", r = 0.5, h = 1.6, rng = 0, cd = 0, drops = {{"leather", 1, 1, 2}, {"rawmeat", 1, 1, 2}}, col = "#c07a48", coin = 0, snd = "animal", sc = 1 },
	domuz = { key = "domuz", name = "Boynuzdomuz", hp = 32, dmg = 7, spd = 2.6, xp = 8, ai = "neutral", r = 0.55, h = 1, rng = 1.6, cd = 1.4, drops = {{"leather", 0.8, 1, 2}, {"rawmeat", 1, 1, 3}}, col = "#7a4f42", coin = 0, snd = "animal", sc = 1 },
	tombul = { key = "tombul", name = "Tombul", hp = 10, dmg = 0, spd = 1.5, xp = 2, ai = "passive", r = 0.35, h = 0.8, rng = 0, cd = 0, drops = {{"feather", 1, 1, 3}, {"rawmeat", 0.6, 1, 1}}, col = "#ffcf5a", coin = 0, snd = "chirp", sc = 1 },
}
return C
