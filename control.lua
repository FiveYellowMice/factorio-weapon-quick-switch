local util = require("util")
local constants = require("constants")


---@class PlayerData
---@field last_held_item (ItemIDAndQualityIDPair|LuaItem)?

local players_metatable = {
    __index = function(self, key)
        local o = {}
        self[key] = o
        return o
    end
}
script.register_metatable("players_metatable", players_metatable)

script.on_init(function()
    ---@type table<uint32, PlayerData>
    storage.players = setmetatable({}, players_metatable)
end)

script.on_event(defines.events.on_pre_player_removed, function(event)
    storage.players[event.player_index] = nil
end)

script.on_event(defines.events.on_runtime_mod_setting_changed, function(event)
    if event.setting == constants.setting_cursor_after_switch and event.player_index then
        local player = game.get_player(event.player_index)
        if not player then return end

        if player.mod_settings[constants.setting_cursor_after_switch] ~= "restore" then
            storage.players[player.index].last_held_item = nil
        end
    end
end)

script.on_event(defines.events.on_player_cursor_stack_changed, function(event)
    local player = game.get_player(event.player_index)
    if not player then return end

    -- Weapon selector
    if
        player.cursor_stack and player.cursor_stack.valid_for_read and
        util.string_starts_with(player.cursor_stack.name, constants.weapon_selector_name_prefix)
    then
        local weapon_index = tonumber(string.sub(player.cursor_stack.name, string.len(constants.weapon_selector_name_prefix) + 1))
        ---@cast weapon_index uint

        -- Switch weapon of the controlled vehicle or character
        local weapon_holder = nil ---@type LuaEntity?
        if player.vehicle then
            local prototype = player.vehicle.prototype
            if
                (prototype.type == "car" or prototype.type == "spider-vehicle") and
                prototype.indexed_guns and #prototype.indexed_guns > 0 and
                weapon_index <= #prototype.indexed_guns
            then
                weapon_holder = player.vehicle
            end
        elseif player.character then
            local weapon_slots = player.character.get_inventory(defines.inventory.character_guns)
            if weapon_slots and weapon_index <= #weapon_slots then
                weapon_holder = player.character
            end
        end

        if weapon_holder then
            weapon_holder.selected_gun_index = weapon_index
        else
            player.play_sound{path = "utility/cannot_build"}
            player.create_local_flying_text{
                text = {"weapon-quick-switch.weapon-slot-not-exist-message", weapon_index},
                create_at_cursor = true,
            }
        end

        -- Clear cursor or restore last held item
        if player.mod_settings[constants.setting_cursor_after_switch].value == "clear" then
            player.cursor_stack.clear()

        elseif player.mod_settings[constants.setting_cursor_after_switch].value == "restore" then
            player.cursor_stack.clear()

            local last_held_stack = nil
            local last_held_item = storage.players[player.index].last_held_item
            if not last_held_item then
            elseif last_held_item.object_name == "LuaItem" then
                -- If we can locate the last held item, restore to that
                if last_held_item.valid then
                    last_held_stack = last_held_item.item_stack
                end
            else
                -- Otherwise find an item of the same prototype in player inventory
                local inventory = player.get_inventory(defines.inventory.character_main)
                if inventory then
                    last_held_stack = inventory.find_item_stack(last_held_item)
                end
            end

            if last_held_stack then
                player.cursor_stack.swap_stack(last_held_stack)
            end
        end

    -- Remember held item to prepare for restoration
    elseif player.mod_settings[constants.setting_cursor_after_switch].value == "restore" then
        if player.cursor_stack and player.cursor_stack.valid_for_read then
            if player.cursor_stack.item then
                storage.players[player.index].last_held_item = player.cursor_stack.item
            else
                storage.players[player.index].last_held_item = {
                    name = player.cursor_stack.name,
                    quality = player.cursor_stack.quality.name,
                }
            end
        else
            storage.players[player.index].last_held_item = nil
        end
    end
end)
