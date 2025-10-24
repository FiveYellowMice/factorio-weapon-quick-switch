local constants = require("constants")

data:extend{{
    type = "item-subgroup",
    name = constants.name_prefix.."selector",
    group = "other",
    order = "f[weapon-quick-switch]",
}}

for i = 1, settings.startup[constants.setting_max_slot_number].value do
    data:extend{{
        type = "item",
        name = constants.weapon_selector_name_prefix..i,
        subgroup = constants.name_prefix.."selector",
        flags = {"only-in-cursor", "not-stackable", "spawnable"},
        hidden_in_factoriopedia = true,
        stack_size = 1,
        order = string.format("f[weapon-quick-switch]-l[%02u]", i),
        localised_name = {"weapon-quick-switch.selector-item-name", tostring(i)},
        localised_description = {"weapon-quick-switch.selector-item-description", tostring(i)},
        icons = {
            {
                icon = "__base__/graphics/icons/signal/signal-weapon.png",
                icon_size = 64,
                tint = {204, 204, 204},
            },
            {
                icon = "__weapon-quick-switch__/graphics/icons/overlay-"..i..".png",
                icon_size = 128,
                draw_background = true,
            },
        },
    }}
end
