local constants = require("constants")

data:extend{
    {
        type = "int-setting",
        name = constants.setting_max_slot_number,
        setting_type = "startup",
        default_value = 10,
        minimum_value = 1,
        maximum_value = 15,
    },
    {
        type = "string-setting",
        name = constants.setting_cursor_after_switch,
        setting_type = "runtime-per-user",
        default_value = "clear",
        allowed_values = {"clear", "restore"},
    },
}