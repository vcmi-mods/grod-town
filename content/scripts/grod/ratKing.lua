local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Rat King, as in the HotA version. A melee hit splits him when the action is over: several part into two stacks, one who came to the battle alone becomes two whole ones, any other single one two halves that share the health left (a half counts and strikes as one).
--- Defend next to another Rat King of his side: he crawls into him. When a stack dies, a quarter of its rats climb into the others.
--- After the battle a side never has more Rat Kings than walked in: the parts of several are permanent (the engine puts them back into the army), whatever a single one turns into is temporary, and takes the place of the one who came if that one dies.
local HURT, ACTED, WAITED, DOUBLED, HALF = "grod-town:ratHurt", "grod-town:ratActed", "grod-town:ratWaited", "grod-town:ratDoubled", "grod-town:ratHalf"
local PEAK, LAST = "grod-town:ratPeak", "grod-town:ratLast"
local TEXT = "spell.grod-town.ratWords%s.description.%s"
local MAX_STACKS = 7

local function has(unit, mark) return unit:hasBonuses({ type = mark }) end

local function mark(server, battle, unit, name, turn)
	if has(unit, name) then return end
	server:addUnitBonus(battle, unit, { type = name, val = 1, hidden = true, duration = turn and ENUM.BonusDuration.nTurns or ENUM.BonusDuration.oneBattle, turns = turn and 1 or 0,
		sourceType = ENUM.BonusSource.creatureAbility, sourceID = "grod-town:ratKing" }, false)
end

local function unmark(server, battle, unit, name)
	if has(unit, name) then server:removeUnitBonuses(battle, unit, unit:getBonuses({ type = name })) end
end

--- The most this stack may hold: as many as it had when it last split or merged.
local function peak(unit) return has(unit, PEAK) and unit:getBonusesValue({ type = PEAK }) or unit:getBaseAmount() end

local function setPeak(server, battle, unit, n)
	unmark(server, battle, unit, PEAK)
	server:addUnitBonus(battle, unit, { type = PEAK, val = n, hidden = true, duration = ENUM.BonusDuration.oneBattle, sourceType = ENUM.BonusSource.creatureAbility, sourceID = "grod-town:ratKing" }, false)
end

local function isRat(unit) return unit:getCreature():getJsonKey() == "grod-town:ratKing" and not unit:isClone() end

local function rats(battle, side, except)
	return battle:getUnitsIf(function(u) return u:getSide() == side and u:isAlive() and isRat(u) and not (except and u:unitID() == except:unitID()) end)
end

--- Takes health away without a blow: the engine only shows the second number, the state itself has to be changed.
local function take(server, battle, unit, health)
	local state = unit:copy()
	state:damage(health)
	server:changeUnit(battle, state, -health)
end

--- Temporary (gone after the battle) or not.
local function summon(server, battle, unit, temporary)
	local state = unit:copy()
	state:setSummoned(temporary)
	server:changeUnit(battle, state, 0)
end

local function say(server, battle, set, level) server:appendLog(battle, { append = { TEXT:format(set, level) } }) end

local function facing(side) return side == ENUM.BattleSide.attacker and "R" or "L" end

local function touching(a, b)
	local around, there = a:getSurroundingHexes(), b:getHexes()
	for i = 1, around:size() do for j = 1, there:size() do if around:at(i) == there:at(j) then return true end end end
	return false
end

--- A free place of two hexes right next to him, the one farthest from the enemy's side first.
local function place(battle, unit)
	local side, creature, around = unit:getSide(), unit:getCreature(), unit:getSurroundingHexes()
	local left, best, value = side == ENUM.BattleSide.attacker, nil, nil
	for i = 1, around:size() do
		local h = around:at(i)
		for _, front in ipairs({ h, left and h:copyToEast() or h:copyToWest() }) do
			if front:isAvailable() and battle:isAccessibleForNewUnit(front, creature, side) then
				local v = (left and front:getX() or -front:getX()) * 100 + front:getY()
				if not value or v < value then best, value = front, v end
			end
		end
	end
	return best
end

--- Puts a new stack of rats on the field. It acts in this round only if the one it came from still may.
local function rise(server, battle, side, creature, hex, count, health, temporary, acted, half)
	server:showBattleAnimation(battle, { { hex = hex } }, "ratking/rise" .. facing(side) .. ".json", "CLONE", 1)
	local new = server:addUnit(battle, { count = count, type = creature, side = side, position = hex, summoned = temporary })
	local missing = count * new:getMaxHealth() - health
	if missing > 0 then take(server, battle, new, missing) end
	mark(server, battle, new, half and HALF or DOUBLED)
	if acted then
		mark(server, battle, new, ACTED, true)
		server:addUnitBonus(battle, new, { type = "NOT_ACTIVE", val = 1, hidden = true, duration = ENUM.BonusDuration.nTurns, turns = 1, sourceType = ENUM.BonusSource.creatureAbility, sourceID = "grod-town:ratKing" }, false)
	end
	return new
end

--- How many Rat Kings of this side walked into the battle.
local function came(battle, side)
	local n = 0
	for _, u in ipairs(battle:getUnitsIf(function(u) return u:getSide() == side and isRat(u) and not u:isAddedInBattle() end)) do n = n + u:getBaseAmount() end
	return n
end

--- More of them on the field than came, not counting the temporary ones: that is a stack one of whose rats crawled into it for this battle only.
local function tooMany(battle, side)
	local n = 0
	for _, u in ipairs(rats(battle, side)) do if not u:isTemporary() then n = n + u:getCount() end end
	return n > came(battle, side)
end

local function split(server, battle, unit)
	local side, count, creature = unit:getSide(), unit:getCount(), unit:getCreature()
	if #rats(battle, side) >= MAX_STACKS or (count == 1 and has(unit, HALF)) then return end
	local full, left, acted = unit:getMaxHealth(), unit:getAvailableHealth(), has(unit, ACTED)
	local whole = count == 1 and not has(unit, DOUBLED) and came(battle, side) == 1
	if count == 1 and not whole and left < 2 then return end
	local hex = place(battle, unit)
	if not hex then return end
	if count > 1 then
		local part, temporary = math.floor(count / 2), unit:isTemporary() or tooMany(battle, side)
		say(server, battle, "A", "advanced")
		take(server, battle, unit, part * full)
		setPeak(server, battle, unit, count - part)
		rise(server, battle, side, creature, hex, part, part * full, temporary, acted, false)
	elseif whole then
		say(server, battle, "A", "basic")
		if left < full then server:healUnit(battle, unit, full - left, ENUM.HealLevel.heal, ENUM.HealPower.permanent) end
		mark(server, battle, unit, DOUBLED)
		rise(server, battle, side, creature, hex, 1, full, true, acted, false)
	else
		local part = math.floor(left / 2)
		say(server, battle, "A", "none")
		take(server, battle, unit, part)
		mark(server, battle, unit, HALF)
		rise(server, battle, side, creature, hex, 1, part, true, acted, true)
	end
	server:refreshBattleUnits(battle)
end

--- The enemies get grod/ratLast, which gathers the packs when the last of them falls.
function Script:onBattleStart(server, battle, unit)
	for _, u in ipairs(battle:getUnitsIf(function(x) return x:getSide() ~= unit:getSide() and x:isAlive() and not x:isTurret() end)) do
		if not u:hasBonuses({ type = "BATTLE_EVENT_TRIGGER", subtype = LAST }) then
			server:addUnitBonus(battle, u, { type = "BATTLE_EVENT_TRIGGER", subtype = LAST, val = 0, duration = ENUM.BonusDuration.oneBattle, stacking = LAST, hidden = true, sourceType = ENUM.BonusSource.creatureAbility, sourceID = "grod-town:ratKing" }, false)
		end
	end
end

function Script:onAfterAttacked(server, battle, unit, other, payload)
	local own = self:ownEntry(unit, payload)
	if payload.ranged or not own or own.damage <= 0 or not unit:isAlive() or not isRat(unit) then return end
	mark(server, battle, unit, HURT)
end

function Script:onWait(server, battle, unit) mark(server, battle, unit, WAITED) end

function Script:onActionFinished(server, battle, unit, other)
	if not unit:isAlive() or not isRat(unit) then return end
	if other and other:unitID() == unit:unitID() then
		if has(unit, WAITED) then unmark(server, battle, unit, WAITED) else mark(server, battle, unit, ACTED, true) end
	end
	if has(unit, HURT) then
		unmark(server, battle, unit, HURT)
		split(server, battle, unit)
	end
end

--- Defend next to another: he crawls into him. The one who belongs to the army stays, a temporary one goes.
function Script:onDefend(server, battle, unit)
	if not unit:isAlive() or not isRat(unit) then return end
	for _, mate in ipairs(rats(battle, unit:getSide(), unit)) do
		if touching(unit, mate) then
			local goes, stays = unit, mate
			if mate:isTemporary() and not unit:isTemporary() then goes, stays = mate, unit end
			local health, hex, side, full = goes:getAvailableHealth(), goes:getPosition(), goes:getSide(), stays:getMaxHealth()
			say(server, battle, "A", "expert")
			server:removeUnit(battle, goes)
			server:showBattleAnimation(battle, { { hex = hex } }, "ratking/melt" .. facing(side) .. ".json", "GrRtRun", 1)
			local wound, power = stays:getCount() * full - stays:getAvailableHealth(), ENUM.HealPower.permanent
			if goes:isTemporary() and not stays:isTemporary() then  -- what is more than the one who came lasts for this battle only
				if wound > 0 then server:healUnit(battle, stays, math.min(wound, health), ENUM.HealLevel.heal, power) end
				health, power = health - math.min(wound, health), ENUM.HealPower.oneBattle
			end
			if health > 0 then server:healUnit(battle, stays, health, ENUM.HealLevel.overheal, power) end
			setPeak(server, battle, stays, math.max(peak(stays), stays:getCount()))
			mark(server, battle, stays, DOUBLED)
			server:refreshBattleUnits(battle)
			return
		end
	end
end

function Script:onDeath(server, battle, unit, killer, payload)
	if unit:isAlive() or not isRat(unit) then return end
	local side, own = unit:getSide(), self:ownEntry(unit, payload)
	local killed = math.max(1, own and own.killed or 1)
	local others = rats(battle, side, unit)
	if #others == 0 then
		if unit:isAddedInBattle() and not unit:isTemporary() then summon(server, battle, unit, true) end
		return
	end
	local share, healed = math.floor(killed * unit:getMaxHealth() / 4 / #others), {}
	for _, u in ipairs(others) do
		local wound = math.max(peak(u), u:getCount()) * u:getMaxHealth() - u:getAvailableHealth()
		if wound > 0 then table.insert(healed, { unit = u, hp = math.min(wound, share) }) end
	end
	if #healed > 0 then
		local targets = {}
		for _, h in ipairs(healed) do table.insert(targets, { unit = h.unit }) end
		say(server, battle, "B", "none")
		server:showBattleAnimation(battle, targets, "SP12_", "REGENER", 0.5)
		for _, h in ipairs(healed) do server:healUnit(battle, h.unit, h.hp, ENUM.HealLevel.overheal, ENUM.HealPower.permanent) end
	end
	-- a dead part is already counted as a loss of the stack it came from
	if unit:isAddedInBattle() then
		if not unit:isTemporary() then summon(server, battle, unit, true) end
		return
	end
	-- he came to the battle and is dead, but a part of him lives: that part goes home in his place
	for _, u in ipairs(others) do
		if killed <= 0 then return end
		if u:isTemporary() then
			summon(server, battle, u, false)
			killed = killed - 1
		end
	end
end

return Script
