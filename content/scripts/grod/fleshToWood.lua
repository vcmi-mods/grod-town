local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local Side = require("grod/side")
local Trees = require("grod/leshyTrees")
local MARK = "grod-town:turnToWood"

--- Stone of Weles: at the start of the battle every living enemy stack is marked. Whoever carries the mark and is wiped out becomes a tree (grod/turnToWood).
function Script:onBattleStart(server, battle, unit)
	if not Side.isFirst(battle, unit) then return end
	for _, u in ipairs(Side.units(battle, Side.enemy(unit:getSide()))) do
		if u:isLiving() and Trees.of(u) and not u:hasBonuses({type = "BATTLE_EVENT_TRIGGER", subtype = MARK}) then
			server:addUnitBonus(battle, u, {
				type = "BATTLE_EVENT_TRIGGER", subtype = MARK, val = 0, duration = ENUM.BonusDuration.oneBattle, stacking = MARK, hidden = true,
				sourceType = ENUM.BonusSource.creatureAbility, sourceID = unit:getCreature():getJsonKey()
			}, false)
		end
	end
end

return Script
