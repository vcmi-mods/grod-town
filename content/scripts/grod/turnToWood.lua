local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local Trees = require("grod/leshyTrees")

--- Stone of Weles: a marked stack that is wiped out becomes a Screaming Tree on its hex. As in HotA the tree belongs to the side that died, has 100 health and blocks the way until somebody fells it. The body is gone.
function Script:onDeath(server, battle, unit, killer)
	if unit:isAlive() or unit:isClone() or unit:isSummoned() then return end
	if killer and killer:getCreature():getJsonKey() == "grod-town:leshy" then return end  -- the Leshy makes his own, green ones
	local hex, name = unit:getPosition(), Trees.screaming(unit)
	if not name or not hex:isValid() then return end
	local tree, side = LIBRARY:getCreatureByName("grod-town:" .. name), unit:getSide()
	server:removeUnit(battle, unit)
	if not battle:isAccessibleForNewUnit(hex, tree, side) then return end
	server:showBattleAnimation(battle, { { hex = hex } }, "grod/spells/" .. name .. "_grow.json", "BIND", 1, true)
	server:addUnit(battle, { count = 1, type = tree, side = side, position = hex, summoned = true })
	server:refreshBattleUnits(battle)
	server:appendLog(battle, { append = { "spell.grod-town.fleshTreeA.description.none" } })
end

return Script
