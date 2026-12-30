local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Every enemy of a Rat King carries this. When the last of them is dead, the packs of rats go back into the stacks that walked in, so that the result screen does not take a split for a loss.
function Script:onDeath(server, battle, unit)
	if unit:isAlive() then return end
	local side = unit:getSide()
	local left = battle:getUnitsIf(function(u) return u:getSide() == side and u:isAlive() and not u:isTurret() and not u:hasBonuses({ type = "SIEGE_WEAPON" }) end)
	if #left > 0 then return end
	local function rats(added)
		return battle:getUnitsIf(function(u) return u:getSide() ~= side and u:isAlive() and not u:isClone() and not u:isTemporary() and u:isAddedInBattle() == added and u:getCreature():getJsonKey() == "grod-town:ratKing" end)
	end
	for _, part in ipairs(rats(true)) do
		for _, home in ipairs(rats(false)) do
			local count = part:getCount()
			if home:getBaseAmount() - home:getCount() >= count and count > 0 and not part:isTemporary() then
				server:healUnit(battle, home, count * home:getMaxHealth(), ENUM.HealLevel.overheal, ENUM.HealPower.permanent)
				local state = part:copy()
				state:setSummoned(true)
				server:changeUnit(battle, state, 0)
				break
			end
		end
	end
end

return Script
