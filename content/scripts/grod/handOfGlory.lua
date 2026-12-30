local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local Side = require("grod/side")

--- Hand of Glory: each of the four burning fingers shines on another random enemy stack and puts it to sleep for one round. One stack always stays awake. A finger on an immune stack is wasted.
local FINGERS = 4

function Script:onBattleStart(server, battle, unit)
	if not Side.isFirst(battle, unit) then return end
	local blind = LIBRARY:getSpellByName("core:blind")
	local enemies = Side.units(battle, Side.enemy(unit:getSide()))
	for _ = 1, math.min(FINGERS, #enemies - 1) do
		local target = table.remove(enemies, server:rngInt(1, #enemies))
		if battle:isReceptive(unit, blind, ENUM.SpellMode.creatureActive, target) then
			server:showBattleAnimation(battle, { { unit = target } }, "C02SPF0", "BLIND", 1.0)
			server:applySpellEffects(battle, unit, blind, { target }, 1, 1, false)
		end
	end
end

return Script
