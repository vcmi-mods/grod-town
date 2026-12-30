local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local Shield = require("grod/leshyShield")

--- Living Tree: when the last one falls, the Leshies of its side can be harmed again.
function Script:onDeath(server, battle, unit)
	if not unit:isAlive() then Shield.update(server, battle, unit:getSide()) end
end

return Script
