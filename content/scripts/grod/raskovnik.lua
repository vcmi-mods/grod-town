local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Raskovnik: no lock withstands the herb. The town gate breaks before the first turn, no matter which hero wears it.
local GATE = ENUM.WallPart.gate

function Script:onBattleStart(server, battle, unit)
	if not battle:hasFortifications() then return end
	local health = battle:getWallState(GATE)
	if health == nil or health <= 0 then return end   -- already broken by another stack of the wearer
	server:catapultAttack(battle, nil, GATE, health)
end

return Script
