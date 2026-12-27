local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

local BattleLog = require("battleLog")

--- Noonwraith: each one that is killed bursts into sunlight and burns the stack that killed her, no matter how far away it stands.
---  val - damage per killed Noonwraith
function Script:onAfterAttacked(server, battle, unit, other, payload)
	if not other or not other:isAlive() or unit:isClone() then return end
	local entry = self:ownEntry(unit, payload)
	if entry == nil or entry.killed <= 0 then return end
	server:showBattleAnimation(battle, { { unit = other } }, "C05SPF0", "FIRESHIE", 0.8, true)
	local _, killed = server:damageUnit(battle, other, entry.killed * (self.val or 0))
	BattleLog.creaturesPerish(server, battle, other, killed)
end

return Script
