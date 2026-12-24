local SHRINK = 0.5
local STACK_GAP = 1.1
local DROP = 0.85
local GHOST_ALPHA = 0.72
local SLIDE = 0.35
local RISE = 0.8
local IN_TIME = 0.45
local STAGGER = 0.2
local HOLD = 0.8
local LINGER = 1.2
local OUT_TIME = 0.6
local ECHOES = {
    { x = -0.16, y = 0.05, alpha = 0.14, lag = 0.35 },
    { x = 0.12, y = -0.09, alpha = 0.2, lag = 0.18 },
}

SMODS.Shader { key = "ghost", path = "ghost.fs" }

if not SMODS.lnd_digital_draw_patch then
    SMODS.lnd_digital_draw_patch = true
    local card_draw_ref = Card.draw
    function Card:draw(layer)
        if not self.lnd_digital_ghost then return card_draw_ref(self, layer) end
        if layer == "shadow" or not self.states.visible then return end
        local shader_ref = Sprite.draw_shader
        local edition = self.edition
        local phase = (self.ID or 0) % 7
        Sprite.draw_shader = function(spr, shader, shadow_height, send, no_tilt, other, ms, mr, mx, my)
            if shadow_height or (shader and shader ~= "dissolve") then return end
            local base = other or spr
            local now = G.TIMERS.REAL + phase
            local p = self.lnd_in or 1
            local out = self.lnd_out or 0
            local fade = p * (1 - out)
            local lift = -SLIDE * (1 - p) - RISE * out
            for _, echo in ipairs(ECHOES) do
                local drift = 1 + 0.5 * math.sin((now - echo.lag) * 4)
                shader_ref(spr, "lnd_ghost", nil, { echo.alpha * fade, now - echo.lag }, true, base,
                    ms, mr, (mx or 0) + echo.x * drift, (my or 0) + echo.y * drift + lift)
            end
            shader_ref(spr, "lnd_ghost", nil, { GHOST_ALPHA * fade, now }, true, base, ms, mr, mx, (my or 0) + lift)
        end
        self.edition = nil
        local ok, err = pcall(card_draw_ref, self, layer)
        Sprite.draw_shader = shader_ref
        self.edition = edition
        if not ok then error(err) end
    end
end

local function paced(duration)
    return duration * (G.SETTINGS.GAMESPEED or 1)
end

local function record_hand(context)
    local scoring = {}
    for _, c in ipairs(context.scoring_hand) do scoring[c] = true end
    local record = {}
    for _, c in ipairs(context.full_hand) do
        record[#record + 1] = { card = copy_table(c:save()), scoring = scoring[c] or false }
    end
    return record
end

local function ghost_card(entry, area)
    local ghost = Card(area.T.x, area.T.y, G.CARD_W, G.CARD_H, G.P_CARDS.empty, G.P_CENTERS.c_base)
    ghost:load(copy_table(entry.card))
    ghost.playing_card = nil
    ghost.lnd_digital_ghost = true
    ghost.ability.played_this_ante = nil
    ghost.debuff = false
    ghost.states.visible = false
    ghost.lnd_in = 0
    ghost.lnd_out = 0
    area:emplace(ghost)
    SMODS.recalc_debuff(ghost)
    return ghost
end

local function ghost_ease(ghost, field, duration)
    G.E_MANAGER:add_event(Event({
        trigger = "ease",
        ease = "quad",
        blockable = false,
        blocking = false,
        ref_table = ghost,
        ref_value = field,
        ease_to = 1,
        delay = duration,
    }))
end

local function replay_hand(record, context)
    local area = CardArea(
        G.play.T.x, G.play.T.y, G.play.T.w, G.play.T.h,
        { card_limit = math.max(#record, G.play.config.card_limit or 5), type = "play", highlight_limit = 0 }
    )
    local ghosts, scorers, full_hand, scoring_hand = {}, {}, {}, {}
    for _, c in ipairs(context.full_hand) do full_hand[#full_hand + 1] = c end
    for _, c in ipairs(context.scoring_hand) do scoring_hand[#scoring_hand + 1] = c end

    for _, entry in ipairs(record) do
        local ghost = ghost_card(entry, area)
        ghosts[#ghosts + 1] = ghost
        full_hand[#full_hand + 1] = ghost
        if entry.scoring then
            scorers[#scorers + 1] = ghost
            scoring_hand[#scoring_hand + 1] = ghost
        end
    end

    local play = G.play
    local own_align = rawget(play, "align_cards")
    local played, scales = {}, {}
    for _, c in ipairs(context.full_hand) do
        played[#played + 1] = c
        scales[#scales + 1] = c.T.scale
    end

    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = paced(0.4),
        func = function()
            for i, c in ipairs(played) do c.T.scale = scales[i] * SHRINK end
            local slots = math.max(#played, play.config.temp_limit or 5)
            local stack_w = G.CARD_W * (1 + (slots - 1) * SHRINK * STACK_GAP)
            local align = play.align_cards
            play.align_cards = function(self, ...)
                align(self, ...)
                local squeeze = (math.min(self.T.w, stack_w) - G.CARD_W) / math.max(0.01, self.T.w - G.CARD_W)
                local centre = self.T.x + self.T.w / 2
                for _, c in ipairs(self.cards) do
                    if not c.states.drag.is then
                        c.T.x = centre + (c.T.x + c.T.w / 2 - centre) * math.max(0.01, squeeze) - c.T.w / 2
                        c.T.y = c.T.y + G.CARD_H * DROP
                    end
                end
            end
            play_sound("card1", 0.8)
            return true
        end,
    }))

    for i, ghost in ipairs(ghosts) do
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = paced(i == 1 and 0.4 or STAGGER),
            func = function()
                ghost.states.visible = true
                ghost_ease(ghost, "lnd_in", paced(IN_TIME))
                play_sound("card1", 0.8 + 0.1 * i, 0.8)
                return true
            end,
        }))
    end

    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = paced(HOLD),
        func = function() return true end,
    }))

    percent = percent or 0.3
    percent_delta = percent_delta or 0.08

    for _, ghost in ipairs(scorers) do
        if ghost.debuff then
            card_eval_status_text(ghost, "debuff")
        else
            SMODS.score_card(ghost, {
                cardarea = G.play,
                full_hand = full_hand,
                scoring_hand = scoring_hand,
                scoring_name = context.scoring_name,
                poker_hands = context.poker_hands,
            })
        end
    end

    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = paced(LINGER),
        func = function()
            for _, ghost in ipairs(ghosts) do ghost_ease(ghost, "lnd_out", paced(OUT_TIME)) end
            for i, c in ipairs(played) do c.T.scale = scales[i] end
            play.align_cards = own_align
            play_sound("whoosh1", 1.2, 0.4)
            return true
        end,
    }))
    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = paced(OUT_TIME) + 0.05,
        func = function()
            area:remove()
            return true
        end,
    }))
end

local amazing_songs = {
    { x = 5, y = 4 },
    { x = 8, y = 4 },
    { x = 9, y = 4 },
    { x = 9, y = 5 },
}
local function songsroll()
    if G.STAGE == G.STAGES.RUN then
        return pseudorandom("amazing_songs", 1, #amazing_songs)
    end
    return math.random(1, #amazing_songs)
end

SMODS.Joker {
    key = "digital",
    blueprint_compat = false,
    in_pool = function(self, args) return false end,
    rarity = 4,
    cost = 20,
    pos = { x = 5, y = 4 },
    soul_pos = { x = 2, y = 3},
    atlas = "LnDJokers",
    config = { extra = { mode = "leech", goodsongs = nil } },

    set_ability = function(self, card, initial, delay_sprites)
        if not card.ability.extra.goodsongs then
            card.ability.extra.goodsongs = songsroll()
        end
    end,
    
    update = function(self, card, dt)
        if not (self.discovered or card.bypass_discovery_center) then return end
        local idx = card.ability and card.ability.extra and card.ability.extra.goodsongs
        local center = card.children and card.children.center
        local cover = idx and amazing_songs[idx]
        if not (center and cover) then return end

        if center.sprite_pos.x ~= cover.x or center.sprite_pos.y ~= cover.y then
            center:set_sprite_pos(cover)
        end
    end,

    loc_vars = function(self, info_queue, card)
        local record = card.ability.extra.record
        return { vars = { record and #record or 0 } }
    end,

    calculate = function(self, card, context)
        if context.blueprint then return end
        local ex = card.ability.extra
        ex.mode = ex.mode or "leech"

        if context.before and ex.mode == "leech" then
            ex.record = record_hand(context)
            return {
                message = localize("k_lnd_recorded"),
                colour = G.C.GREEN,
            }
        end

        if context.final_scoring_step and ex.mode == "seed" and ex.record then
            local record = ex.record
            ex.record = nil
            ex.mode = "off"
            return {
                message = localize("k_lnd_seeding"),
                colour = G.C.BLUE,
                func = function()
                    replay_hand(record, context)
                end,
            }
        end
    end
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

local function mode_row(card, mode)
    local status = { text = "" }
    return {
        n = G.UIT.R, config = { align = "cl" }, nodes = {
            { n = G.UIT.C, config = {
                ref_table = card, lnd_mode = mode, lnd_status = status, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
                hover = true, shadow = true, colour = G.C.JOKER_GREY,
                button = "lnd_digital_mode", func = "lnd_can_digital_mode",
            }, nodes = {
                { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                { n = G.UIT.C, config = { align = "tm" }, nodes = {
                    { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                        { n = G.UIT.T, config = { text = localize("b_lnd_" .. mode), colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true } },
                    } },
                    { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                        { n = G.UIT.T, config = { ref_table = status, ref_value = "text", colour = G.C.UI.TEXT_LIGHT, scale = 0.28, shadow = true } },
                    } },
                } },
            } },
        },
    }
end

if G.UIDEF and G.UIDEF.use_and_sell_buttons and not SMODS.lnd_digital_ui_patch then
    SMODS.lnd_digital_ui_patch = true
    local use_and_sell_ref = G.UIDEF.use_and_sell_buttons
    function G.UIDEF.use_and_sell_buttons(card)
        local ret = use_and_sell_ref(card)
        if card and card.config and card.config.center and card.config.center.key == "j_lnd_digital"
            and card.area == G.jokers then
            local ok, err = pcall(function()
                local col = find_button_col(ret)
                if col then
                    col.nodes[#col.nodes + 1] = mode_row(card, "leech")
                    col.nodes[#col.nodes + 1] = mode_row(card, "seed")
                end
            end)
            if not ok then sendWarnMessage("lnd digital: buttons failed: " .. tostring(err), "lnd") end
        end
        return ret
    end
end

G.FUNCS.lnd_can_digital_mode = function(e)
    local card = e.config.ref_table
    local mode = e.config.lnd_mode
    local ex = card and card.ability and card.ability.extra
    e.config.lnd_status.text = ex and (ex.mode or "leech") == mode and localize("b_lnd_active") or ""
    local locked = not ex
        or G.CONTROLLER.locked or (G.GAME.STOP_USE and G.GAME.STOP_USE > 0)
        or (G.play and #G.play.cards > 0)
        or (G.STATES and G.STATES.HAND_PLAYED and G.STATE == G.STATES.HAND_PLAYED)
        or (mode == "seed" and not ex.record)
    if locked then
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    else
        local active = (ex.mode or "leech") == mode
        e.config.colour = active and (mode == "leech" and G.C.GREEN or G.C.BLUE) or G.C.JOKER_GREY
        e.config.button = "lnd_digital_mode"
    end
end

G.FUNCS.lnd_digital_mode = function(e)
    local card = e.config.ref_table
    local mode = e.config.lnd_mode
    local ex = card and card.ability and card.ability.extra
    if not ex or (mode == "seed" and not ex.record) then return end
    ex.mode = (ex.mode or "leech") == mode and "off" or mode
    play_sound("card1")
    card:juice_up(0.3, 0.4)
end
