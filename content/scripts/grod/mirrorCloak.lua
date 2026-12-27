local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Mirror Cloak: a stone gaze that would have worked turns the attacker to stone instead. The wearer's stacks are immune to the gaze itself (a bonus of the artifact).
local GAZE = "stoneGaze"

function Script:onAfterAttacked(server, battle, unit, other, payload)
	if payload.ranged or not other or not other:isAlive() then return end
	local chance = 0
	local gazes = other:getBonuses({type = "SPELL_AFTER_ATTACK"})
	for i = 1, gazes:size() do
		if string.find(gazes:getBonus(i):getSubtype(), GAZE, 1, true) then chance = chance + gazes:getBonus(i):getVal() end
	end
	if chance <= 0 or not server:rollAbility(battle, other, chance) then return end
	server:castSpell(battle, unit, LIBRARY:getSpellByName("core:" .. GAZE), { other }, 0)
end

return Script
