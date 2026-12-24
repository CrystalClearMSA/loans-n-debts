local TUNABLES = {
    tarot_count = 2,
    planet_count = 2,
    spectral_count = 1,
    tag_excluded = {},
    booster_tags = { "tag_standard", "tag_charm", "tag_meteor", "tag_buffoon", "tag_ethereal" },
}

local album_covers = {
    { x = 5, y = 3 },
    { x = 6, y = 3 },
    { x = 7, y = 3 },
    { x = 8, y = 3 },
    { x = 9, y = 3 },
}

local function vinyl_roll()
    if G.STAGE == G.STAGES.RUN then
        return pseudorandom("vinyl_soul", 1, #album_covers)
    end
    return math.random(1, #album_covers)
end

local function to_set(list)
    local set = {}
    for _, k in ipairs(list) do set[k] = true end
    return set
end

local function attribute_booster_set()
    local set = {}
    if not SMODS.get_attribute_pool then return set end
    local ok, pool = pcall(SMODS.get_attribute_pool, "booster")
    if not ok or type(pool) ~= "table" then return set end
    for k, v in pairs(pool) do
        if type(v) == "string" then
            set[v] = true
        elseif type(k) == "string" and v then
            set[k] = true
        end
    end
    return set
end

local function clean_tag_pool()
    local list = {}
    if SMODS.get_clean_pool then
        local pool = SMODS.get_clean_pool("Tag")
        for _, k in ipairs(pool or {}) do
            if k ~= "UNAVAILABLE" then list[#list + 1] = k end
        end
    else
        for _, v in ipairs(G.P_CENTER_POOLS.Tag or {}) do
            if v.key then list[#list + 1] = v.key end
        end
    end
    return list
end

local function build_tag_pool(want_booster)
    local fixed = to_set(TUNABLES.booster_tags)
    local attr = attribute_booster_set()
    local excluded = to_set(TUNABLES.tag_excluded)
    local seen, out = {}, {}

    if want_booster then
        for _, k in ipairs(TUNABLES.booster_tags) do
            if G.P_TAGS[k] and not seen[k] then
                seen[k] = true
                out[#out + 1] = k
            end
        end
        for _, k in ipairs(clean_tag_pool()) do
            if attr[k] and not seen[k] and G.P_TAGS[k] then
                seen[k] = true
                out[#out + 1] = k
            end
        end
    else
        for _, k in ipairs(clean_tag_pool()) do
            if not fixed[k] and not attr[k] and not excluded[k] and not seen[k] and G.P_TAGS[k] then
                seen[k] = true
                out[#out + 1] = k
            end
        end
    end

    table.sort(out)
    return out
end

local function give_tag(want_booster)
    local pool = build_tag_pool(want_booster)
    if #pool == 0 then return end
    local key = pseudorandom_element(pool, pseudoseed(want_booster and "lnd_vinyl_boostertag" or "lnd_vinyl_tag"))
    if key then add_tag(Tag(key)) end
end

local function spawn_negatives(set, count, key_append)
    for _ = 1, count do
        SMODS.add_card({ set = set, edition = "e_negative", key_append = key_append })
    end
end

local covers = {
    function()
        spawn_negatives("Planet", TUNABLES.planet_count, "lnd_vinyl_planet")
    end,
    function()
        give_tag(true)
    end,
    function()
        spawn_negatives("Tarot", TUNABLES.tarot_count, "lnd_vinyl_tarot")
    end,
    function()
        give_tag(false)
    end,
    function()
        spawn_negatives("Spectral", TUNABLES.spectral_count, "lnd_vinyl_spectral")
    end,
}

local cover_messages = {
    { "Planets!", function() return G.C.SECONDARY_SET.Planet end },
    { "Booster!", function() return G.C.FILTER end },
    { "Tarots!", function() return G.C.SECONDARY_SET.Tarot end },
    { "Tag!", function() return G.C.FILTER end },
    { "Spectral!", function() return G.C.SECONDARY_SET.Spectral end },
}

local cover_vars = {
    [1] = function() return { TUNABLES.planet_count } end,
    [3] = function() return { TUNABLES.tarot_count } end,
}

SMODS.Joker {
    key = "vinyl",
    atlas = "LnDJokers",
    in_pool = function(self, args) return false end,
    pos = { x = 3, y = 3 },
    soul_pos = { x = 8, y = 3 },
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    config = { extra = { soul_idx = nil } },

    loc_vars = function(self, info_queue, card)
        local idx = card and card.ability and card.ability.extra and card.ability.extra.soul_idx
        if not idx or not covers[idx] then return {} end
        local vars_fn = cover_vars[idx]
        return { key = "j_lnd_vinyl_" .. idx, vars = vars_fn and vars_fn() or {} }
    end,

    set_ability = function(self, card, initial, delay_sprites)
        if not card.ability.extra.soul_idx then
            card.ability.extra.soul_idx = vinyl_roll()
        end
    end,

    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and not context.game_over and not context.blueprint then
            local idx = card.ability.extra.soul_idx
            local effect, msg = covers[idx], cover_messages[idx]
            if not effect then return end
            return {
                message = msg[1],
                colour = msg[2](),
                func = function()
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            effect()
                            return true
                        end
                    }))
                end
            }
        end
    end,

    update = function(self, card, dt)
        local idx = card.ability and card.ability.extra and card.ability.extra.soul_idx
        local fs = card.children and card.children.floating_sprite
        if idx and fs and card._vinyl_applied ~= idx then
            fs:set_sprite_pos(album_covers[idx])
            card._vinyl_applied = idx
        end
    end,
}

local function find_button_col(node)
    if type(node) ~= "table" or not node.nodes then return end
    for _, ch in ipairs(node.nodes) do
        if type(ch) == "table" and ch.n == G.UIT.R then return node end
    end
    for _, ch in ipairs(node.nodes) do
        local r = find_button_col(ch)
        if r then return r end
    end
end

local function switch_row(card)
    return {
        n = G.UIT.R, config = { align = "cl" }, nodes = {
            { n = G.UIT.C, config = {
                ref_table = card, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
                hover = true, shadow = true, colour = G.C.BLUE,
                button = "lnd_vinyl_switch", func = "lnd_can_vinyl_switch",
            }, nodes = {
                { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                { n = G.UIT.C, config = { align = "tm" }, nodes = {
                    { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                        { n = G.UIT.T, config = { text = "Switch", colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true } },
                    } },
                } },
            } },
        },
    }
end

if G.UIDEF and G.UIDEF.use_and_sell_buttons and not SMODS.lnd_vinyl_ui_patch then
    SMODS.lnd_vinyl_ui_patch = true
    local vinyl_use_and_sell_ref = G.UIDEF.use_and_sell_buttons
    function G.UIDEF.use_and_sell_buttons(card)
        local ret = vinyl_use_and_sell_ref(card)
        if card and card.config and card.config.center and card.config.center.key == "j_lnd_vinyl"
            and card.area == G.jokers then
            local ok, err = pcall(function()
                local col = find_button_col(ret)
                if col then col.nodes[#col.nodes + 1] = switch_row(card) end
            end)
            if not ok then sendWarnMessage("lnd vinyl: switch button failed: " .. tostring(err), "lnd") end
        end
        return ret
    end
end

G.FUNCS.lnd_can_vinyl_switch = function(e)
    local card = e.config.ref_table
    if not card or not card.ability or not card.ability.extra
        or G.CONTROLLER.locked or (G.GAME.STOP_USE and G.GAME.STOP_USE > 0)
        or (G.play and #G.play.cards > 0)
        or (G.STATES and G.STATES.HAND_PLAYED and G.STATE == G.STATES.HAND_PLAYED) then
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    else
        e.config.colour = G.C.BLUE
        e.config.button = "lnd_vinyl_switch"
    end
end

G.FUNCS.lnd_vinyl_switch = function(e)
    local card = e.config.ref_table
    if not card or not card.ability or not card.ability.extra then return end
    local idx = card.ability.extra.soul_idx or 1
    card.ability.extra.soul_idx = idx % #album_covers + 1
    play_sound("card1")
    card:juice_up(0.3, 0.4)
end
