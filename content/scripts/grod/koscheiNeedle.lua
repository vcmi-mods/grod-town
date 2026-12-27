local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Koschei's Needle: once per battle the first stack of the wearer to be wiped out rises again with a single creature.
local SPENT = "REBIRTH_SPENT"
local MARK = "grodNeedle"

function Script:onDeath(server, battle, unit)
	if unit:isAlive() or unit:isClone() or unit:isTemporary() or unit:isTurret() then return end
	if unit:hasBonuses({type = "SIEGE_WEAPON"}) then return end
	local spent = unit:getBonuses({type = SPENT}):filter(function(b) return b:getStacking() == MARK end)
	if spent:size() > 0 then return end

	-- the whole side remembers that the needle is broken
	for _, u in ipairs(battle:getUnitsIf(function(u) return u:getSide() == unit:getSide() end)) do
		server:addUnitBonus(battle, u, {
			type = SPENT, val = 0, duration = ENUM.BonusDuration.oneBattle, stacking = MARK, hidden = true,
			sourceType = ENUM.BonusSource.creatureAbility, sourceID = unit:getCreature():getJsonKey()
		}, true)
	end
	server:showBattleAnimation(battle, { { unit = unit } }, "C01SPE0", "RESURECT", 0.5)
	server:healUnit(battle, unit, unit:getMaxHealth(), ENUM.HealLevel.resurrect, ENUM.HealPower.permanent)
end

return Script
