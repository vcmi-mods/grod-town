local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local KINDS = require("grod/leshyTrees")
local Shield = require("grod/leshyShield")

--- Leshy: a living troop he strikes down becomes a green tree on his side. While one of his trees stands nobody can harm him (grod/leshyShield).
function Script:onAfterAttack(server, battle, unit, other, payload)
	for _, target in ipairs(payload.targets) do
		local dead = target.unit
		if dead and not dead:isAlive() and dead:getSide() ~= unit:getSide() and dead:isLiving() and not dead:isClone() and not dead:isSummoned() then
			local name = KINDS.of(dead)
			local hex = dead:getPosition()
			if name and hex:isValid() then
				local tree = LIBRARY:getCreatureByName("grod-town:" .. name)
				server:removeUnit(battle, dead)
				if battle:isAccessibleForNewUnit(hex, tree, unit:getSide()) then
					server:showBattleAnimation(battle, { { hex = hex } }, "grod/spells/" .. name .. "_grow.json", "BIND", 1, true)
					server:addUnit(battle, { count = 1, type = tree, side = unit:getSide(), position = hex, summoned = true })
					server:refreshBattleUnits(battle)
					Shield.update(server, battle, unit:getSide())
					server:appendLog(battle, { append = { "spell.grod-town.forestTree.description.none" } })
				end
			end
		end
	end
end

local function speed(server, battle, unit, val, duration, source)
	server:addUnitBonus(battle, unit, { type = "STACKS_SPEED", val = val, duration = duration, hidden = true, sourceType = ENUM.BonusSource.creatureAbility, sourceID = source }, false)
end

--- He acts as late as his speed says (5), but on the roots he gets anywhere (Alex: like in HotA). So he has 15 more, and 15 less until it is his turn: that second part goes when the unit is activated.
local function slow(server, battle, unit)
	if unit:isAlive() then speed(server, battle, unit, -15, ENUM.BonusDuration.stackGetsTurn, "grod-town:livingTree") end
end

function Script:onBattleSetup(server, battle, unit)
	speed(server, battle, unit, 15, ENUM.BonusDuration.oneBattle, "grod-town:leshy")
	slow(server, battle, unit)
end

--- After his own action he is slow again, so the turn order shown for the next round is right.
function Script:onActionFinished(server, battle, unit, other)
	if other and other:unitID() == unit:unitID() then slow(server, battle, unit) end
end

--- A Leshy who is there from the start (Sacred Grove) or comes later (clone) gets his protection too.
function Script:onBattleStart(server, battle, unit)
	Shield.update(server, battle, unit:getSide())
	slow(server, battle, unit)
end

function Script:onRoundStart(server, battle, unit)
	Shield.update(server, battle, unit:getSide())
	slow(server, battle, unit)
end

return Script
