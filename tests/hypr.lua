local noop = function() end
local dispatch = setmetatable({}, {
    __index = function() return setmetatable({}, { __index = function() return noop end, __call = noop }) end,
})
local general, decoration
local htopRules = 0
local rofiBlur
hl = setmetatable({
    dsp = dispatch,
    layer_rule = function(rule)
        if rule.name == "rofi-blur" then rofiBlur = rule.blur end
    end,
    config = function(config)
        general = config.general or general
        decoration = config.decoration or decoration
    end,
    window_rule = function(rule)
        if rule.name == "htop-float" then htopRules = htopRules + 1 end
    end,
}, { __index = function() return noop end })

dofile("hypr/hyprland.lua")
assert(general.layout == "scrolling")
assert(htopRules == 1)
assert(rofiBlur == (arg[1] == "blur"))
if arg[1] == "focus" then
    assert(decoration.rounding == 0 and general.gaps_in == 0 and general.gaps_out == 0)
else
    assert(decoration.rounding == 12)
end
