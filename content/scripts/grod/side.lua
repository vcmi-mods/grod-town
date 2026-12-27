--- Small helpers for the Grod artifact scripts. An artifact gives its script to every stack of the wearer, so whatever happens once per battle is done by the first of them.
local Side = {}

--- Living stacks of one side that take part in the battle as creatures (no war machines, towers).
function Side.units(battle, side)
	return battle:getUnitsIf(function(u)
		return u:getSide() == side and u:isAlive() and not u:isTurret() and not u:hasBonuses({type = "SIEGE_WEAPON"})
	end)
end

function Side.isFirst(battle, unit)
	for _, u in ipairs(Side.units(battle, unit:getSide())) do
		if u:unitID() < unit:unitID() then return false end
	end
	return not unit:hasBonuses({type = "SIEGE_WEAPON"}) and not unit:isTurret()
end

function Side.enemy(side)
	return side == ENUM.BattleSide.attacker and ENUM.BattleSide.defender or ENUM.BattleSide.attacker
end

return Side
