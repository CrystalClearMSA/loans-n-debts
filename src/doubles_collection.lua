local LND = SMODS.lnd_cd

local ENH_ORDER = { "m_bonus", "m_lucky", "m_wild", "m_glass", "m_steel", "m_stone", "m_gold", "m_mult" }
local SEAL_ORDER = { "Gold", "Red", "Purple", "Blue" }
local PER_ROW = 4

local function found(key)
    local mod = SMODS.Mods and SMODS.Mods.loansndebts
    local cfg = mod and mod.config
    return cfg and cfg.doubles_found and cfg.doubles_found[key] and true or false
end

local function cd_known()
    local c = G.P_CENTERS and G.P_CENTERS.j_lnd_cd
    return c and c.discovered and true or false
end

local function found_list(order, map)
    local t = {}
    for _, k in ipairs(order) do
        if found(map[k]) then t[#t + 1] = k end
    end
    return t
end

local function chunk(list, size)
    local rows = {}
    for i = 1, #list, size do
        local row = {}
        for j = i, math.min(i + size - 1, #list) do row[#row + 1] = list[j] end
        rows[#rows + 1] = row
    end
    return rows
end

local function make_area(n)
    return CardArea(
        G.ROOM.T.x + 0.2 * G.ROOM.T.w / 2, G.ROOM.T.h,
        PER_ROW * 1.06 * G.CARD_W, 0.95 * G.CARD_H,
        { card_limit = math.max(n, 1), type = "title", highlight_limit = 0, collection = true }
    )
end

local function make_enh_card(area, key)
    local card = Card(area.T.x + area.T.w / 2, area.T.y, G.CARD_W, G.CARD_H,
        G.P_CARDS.S_A, G.P_CENTERS[key],
        { bypass_discovery_center = true, bypass_discovery_ui = true })
    card.lnd_preview = true
    card.ability.lnd_double_enh = key
    LND.apply_double_stats(card, key)
    area:emplace(card)
end

local function make_seal_card(area, seal)
    local card = Card(area.T.x + area.T.w / 2, area.T.y, G.CARD_W, G.CARD_H,
        G.P_CARDS.S_A, G.P_CENTERS.c_base,
        { bypass_discovery_center = true, bypass_discovery_ui = true })
    card.lnd_preview = true
    card:set_seal(seal, true, true)
    card.ability.lnd_double_seal = seal
    area:emplace(card)
end

local function row_node(area)
    return { n = G.UIT.R, config = { align = "cm", padding = 0.07, no_fill = true }, nodes = {
        { n = G.UIT.O, config = { object = area } },
    } }
end

local function empty_node()
    return { n = G.UIT.R, config = { align = "cm", padding = 0.3 }, nodes = {
        { n = G.UIT.T, config = { text = localize("lnd_doubles_empty"), scale = 0.5, colour = G.C.UI.TEXT_LIGHT } },
    } }
end

local function tab_root(rows)
    if #rows == 0 then rows[1] = empty_node() end
    return { n = G.UIT.ROOT, config = { align = "cm", padding = 0.05, colour = G.C.CLEAR }, nodes = {
        { n = G.UIT.R, config = { align = "cm", r = 0.1, colour = G.C.BLACK, emboss = 0.05, padding = 0.1 }, nodes = rows },
    } }
end

local function enh_tab()
    G.your_collection = {}
    local rows = {}
    for _, row in ipairs(chunk(found_list(ENH_ORDER, LND.double_enh), PER_ROW)) do
        local area = make_area(#row)
        G.your_collection[#G.your_collection + 1] = area
        for _, key in ipairs(row) do make_enh_card(area, key) end
        rows[#rows + 1] = row_node(area)
    end
    return tab_root(rows)
end

local function seal_tab()
    G.your_collection = {}
    local rows = {}
    local seals = found_list(SEAL_ORDER, LND.double_seal)
    if #seals > 0 then
        local area = make_area(#seals)
        G.your_collection[1] = area
        for _, seal in ipairs(seals) do make_seal_card(area, seal) end
        rows[1] = row_node(area)
    end
    return tab_root(rows)
end

function create_UIBox_lnd_doubles()
    return create_UIBox_generic_options({
        back_func = "your_collection_other_gameobjects",
        contents = {
            create_tabs({
                snap_to_nav = true,
                tab_h = 5.5,
                tabs = {
                    { label = localize("b_lnd_doubles_enh"), chosen = true, tab_definition_function = enh_tab },
                    { label = localize("b_lnd_doubles_seal"), tab_definition_function = seal_tab },
                },
            }),
        },
    })
end

function create_UIBox_lnd_doubles_locked()
    return create_UIBox_generic_options({
        back_func = "your_collection_other_gameobjects",
        contents = { { n = G.UIT.R, config = { align = "cm", r = 0.1, colour = G.C.BLACK, emboss = 0.05, padding = 0.4 }, nodes = {
            { n = G.UIT.T, config = { text = localize("lnd_doubles_locked"), scale = 0.55, colour = G.C.UI.TEXT_LIGHT } },
        } } },
    })
end

G.FUNCS.your_collection_lnd_doubles = function()
    G.SETTINGS.paused = true
    G.FUNCS.overlay_menu({
        definition = cd_known() and create_UIBox_lnd_doubles() or create_UIBox_lnd_doubles_locked(),
    })
end

SMODS.current_mod.custom_collection_tabs = function()
    return {
        UIBox_button({
            button = "your_collection_lnd_doubles",
            id = "your_collection_lnd_doubles",
            label = { localize(cd_known() and "b_lnd_doubles" or "b_lnd_doubles_locked") },
            minw = 5,
        }),
    }
end
