local Base = require("spells/obstacle")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

--- Mieszko hides two more hands as soon as he has Earth Magic: 4, 6, 8, 10 in place of 4, 4, 6, 8 (the same as in HotA)
function Script:apply(mechanics, server, target)
	local hero = mechanics:getHeroCaster()
	if hero and hero:getHeroType():getJsonKey() == "grod-town:mszczuj" and mechanics:getEffectLevel() > 0 then
		local more = setmetatable({ patchCount = (self.patchCount or 0) + 2 }, { __index = self })
		return Base.apply(more, mechanics, server, target)
	end
	return Base.apply(self, mechanics, server, target)
end

return Script
