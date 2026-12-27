local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Wisp: whoever strikes or shoots it has looked into the light and may forget how to shoot.
---  val - chance in percent
function Script:onAfterAttacked(server, battle, unit, other)
	if not other or not other:isAlive() or not other:isShooter() or other:isTurret() or other:hasBonuses({type = "FORGETFULL"}) then return end
	local spell = LIBRARY:getSpellByName("core:forgetfulness")
	if not battle:isReceptive(unit, spell, ENUM.SpellMode.creatureActive, other) then return end
	if not server:rollAbility(battle, unit, self.val or 0) then return end
	server:castSpell(battle, unit, spell, { other }, 0)
end

return Script
