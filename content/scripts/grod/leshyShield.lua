--- The trees of a side protect its Leshies: INVINCIBLE while at least one stands. Done here and not with a propagated bonus: that one never reached the Leshies in 1.8.0, and the engine would drop it for all trees when the first one falls.
local Shield = {}
local TREES = { ["grod-town:livingTree"] = true, ["grod-town:livingTreeWoman"] = true, ["grod-town:livingTreeBig"] = true }

function Shield.update(server, battle, side)
	local function own(test)
		return battle:getUnitsIf(function(u) return u:getSide() == side and u:isAlive() and test(u:getCreature():getJsonKey()) end)
	end
	local stands = #own(function(key) return TREES[key] end) > 0
	for _, leshy in ipairs(own(function(key) return key == "grod-town:leshy" end)) do
		local has = leshy:hasBonuses({ type = "INVINCIBLE" })
		if stands and not has then
			server:addUnitBonus(battle, leshy, { type = "INVINCIBLE", val = 1, duration = ENUM.BonusDuration.oneBattle, stacking = "grod.livingTree", hidden = true, sourceType = ENUM.BonusSource.creatureAbility, sourceID = "grod-town:leshy" }, false)
		elseif has and not stands then
			server:removeUnitBonuses(battle, leshy, leshy:getBonuses({ type = "INVINCIBLE" }))
		end
	end
end

return Shield
