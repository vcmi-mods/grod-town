local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Patch over life drain: a stack marked by the Aspen Stake drains nothing.
function Script:onAfterAttack(server, battle, unit, other, payload)
	if unit:hasBonuses({type = "BATTLE_EVENT_TRIGGER", subtype = "grod-town:aspenStake"}) then return end
	Base.onAfterAttack(self, server, battle, unit, other, payload)
end

return Script
