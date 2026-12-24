local WAR_ORDER = {
    "hook", "ox", "house", "wall", "wheel", "arm", "club", "fish", "psychic", "goad",
    "water", "window", "manacle", "eye", "mouth", "plant", "pillar", "needle", "head",
    "tooth", "flint", "mark", "final_vessel", "final_bell", "final_heart", "final_acorn",
}
local WAR_SUIT = { club = "Clubs", goad = "Spades", window = "Diamonds", head = "Hearts" }

local function combo_is_safe(keys)
    local suits, n, mouth, eye = {}, 0, false, false
    for _, k in ipairs(keys) do
        local s = WAR_SUIT[k]
        if s and not suits[s] then suits[s] = true; n = n + 1 end
        if k == "mouth" then mouth = true end
        if k == "eye" then eye = true end
    end
    return n < 4 and not (mouth and eye)
end

function LND_war_roll_combo()
    for _ = 1, 200 do
        local pool = {}
        for _, k in ipairs(WAR_ORDER) do pool[#pool + 1] = k end
        local pick = {}
        for _ = 1, 8 do
            local _, idx = pseudorandom_element(pool, pseudoseed("lnd_war"))
            pick[#pick + 1] = table.remove(pool, idx)
        end
        if combo_is_safe(pick) then return pick end
    end
    return { "club", "goad", "window", "plant", "psychic", "wheel", "flint", "arm" }
end

local function has(key)
    for _, k in ipairs(G.GAME.lnd_war_combo or {}) do if k == key then return true end end
    return false
end

local function war_box_contents(combo)
    local contents = {
        { n = G.UIT.R, config = { align = "cm", padding = 0.15 }, nodes = {
            { n = G.UIT.T, config = { text = localize("lnd_war_ui_title"),
                scale = 0.6, colour = G.C.UI.TEXT_LIGHT, shadow = true } } } },
    }
    local row
    for i, k in ipairs(combo) do
        if (i - 1) % 4 == 0 then
            row = { n = G.UIT.R, config = { align = "cm", padding = 0.1 }, nodes = {} }
            contents[#contents + 1] = row
        end
        local key = "bl_" .. k
        local def = G.P_BLINDS[key]
        local sprite = AnimatedSprite(0, 0, 1.1, 1.1,
            G.ANIMATION_ATLAS[def.atlas] or G.ANIMATION_ATLAS["blind_chips"],
            copy_table(def.pos))
        sprite.states.click.can = false
        sprite.states.drag.can = false
        sprite.states.hover.can = false
        row.nodes[#row.nodes + 1] = { n = G.UIT.C, config = { align = "tm", padding = 0.12, minw = 1.9 }, nodes = {
            { n = G.UIT.R, config = { align = "cm" }, nodes = {
                { n = G.UIT.O, config = { object = sprite } } } },
            { n = G.UIT.R, config = { align = "cm" }, nodes = {
                { n = G.UIT.T, config = {
                    text = localize { type = "name_text", set = "Blind", key = key },
                    scale = 0.32, colour = G.C.UI.TEXT_LIGHT, shadow = true } } } },
        } }
    end
    return contents
end

function LND_close_war_box()
    if G.lnd_war_overlay then
        if G.OVERLAY_MENU and G.OVERLAY_MENU == G.lnd_war_overlay then
            G.FUNCS.exit_overlay_menu()
        end
        G.lnd_war_overlay = nil
    end
end

function LND_show_war_box()
    if G.OVERLAY_MENU then return end
    local combo = G.GAME.lnd_war_combo
    if not combo then return end
    G.FUNCS.overlay_menu {
        definition = create_UIBox_generic_options { contents = war_box_contents(combo) },
    }
    G.lnd_war_overlay = G.OVERLAY_MENU
end

G.FUNCS.lnd_war_view = function(e)
    LND_show_war_box()
end

local function undo_common()
    LND_close_war_box()
    local b = G.GAME.blind
    if b.lnd_hands_sub then ease_hands_played(b.lnd_hands_sub); b.lnd_hands_sub = nil end
    if b.lnd_discards_sub then ease_discard(b.lnd_discards_sub); b.lnd_discards_sub = nil end
    if b.lnd_hand_size_sub then G.hand:change_size(b.lnd_hand_size_sub); b.lnd_hand_size_sub = nil end
    for _, c in ipairs(G.playing_cards or {}) do c.ability.forced_selection = nil end
    for _, j in ipairs(G.jokers and G.jokers.cards or {}) do
        SMODS.debuff_card(j, false, "lnd_war_heart")
    end
end

function LND_war_weaken()
    local b = G.GAME.blind
    local combo = G.GAME.lnd_war_combo
    if not (b and combo and #combo > 4) then return end

    local before = {}
    local pool = {}
    for _, k in ipairs(combo) do
        before[k] = true
        pool[#pool + 1] = k
    end

    local kept = {}
    for _ = 1, 4 do
        local _, idx = pseudorandom_element(pool, pseudoseed("lnd_war_weaken"))
        kept[#kept + 1] = table.remove(pool, idx)
    end
    G.GAME.lnd_war_combo = kept

    local function dropped(k) return before[k] and not has(k) end

    if dropped("needle") and b.lnd_hands_sub then
        ease_hands_played(b.lnd_hands_sub)
        b.lnd_hands_sub = nil
    end
    if dropped("water") and b.lnd_discards_sub then
        ease_discard(b.lnd_discards_sub)
        b.lnd_discards_sub = nil
    end
    if dropped("manacle") and b.lnd_hand_size_sub then
        G.hand:change_size(b.lnd_hand_size_sub)
        b.lnd_hand_size_sub = nil
    end

    local old_ratio = b.lnd_mult_ratio or 1
    local new_ratio = (has("wall") and 4 or 1) * (has("final_vessel") and 6 or 1)
    if new_ratio ~= old_ratio then
        b.chips = b.chips / old_ratio * new_ratio
        if b.mult then b.mult = b.mult / old_ratio * new_ratio end
        b.chip_text = number_format(b.chips)
        b.lnd_mult_ratio = new_ratio > 1 and new_ratio or nil
        if G.HUD_blind then
            local count = G.HUD_blind:get_UIE_by_ID("HUD_blind_count")
            if count then count:juice_up() end
        end
    end

    if dropped("final_acorn") then
        for _, j in ipairs(G.jokers.cards) do
            if j.facing == "back" then j:flip() end
        end
    end
    if dropped("final_heart") then
        for _, j in ipairs(G.jokers.cards) do
            SMODS.debuff_card(j, false, "lnd_war_heart")
        end
    end
    if dropped("final_bell") then
        for _, card in ipairs(G.playing_cards) do card.ability.forced_selection = nil end
    end

    if dropped("house") or dropped("mark") or dropped("wheel") or dropped("fish") then
        local first_hand = G.GAME.current_round.hands_played == 0 and G.GAME.current_round.discards_used == 0
        for _, card in ipairs(G.hand and G.hand.cards or {}) do
            if card.facing == "back" then
                local still = has("wheel") or has("fish")
                    or (has("mark") and card:is_face(true))
                    or (has("house") and first_hand)
                if not still then
                    card:flip()
                    card.ability.wheel_flipped = nil
                end
            end
        end
    end

    for _, card in ipairs(G.playing_cards) do b:debuff_card(card) end

    local reopen = G.lnd_war_overlay and G.OVERLAY_MENU == G.lnd_war_overlay
    LND_close_war_box()
    if reopen then
        G.E_MANAGER:add_event(Event({ trigger = "after", delay = 0.1, func = function()
            LND_show_war_box()
            return true
        end }))
    end
end

SMODS.Blind {
    key = "war",
    pos = { x = 0, y = 1 },
    atlas = "LnDBlinds",
    atlas_table = 'ANIMATION_ATLAS',
    dollars = 5,
    mult = 5,
    boss_colour = HEX("7A1F1F"),
    calc_dollar_bonus = function(self, blind)
        return 45, { set = "Blind", key = "bl_lnd_war" }
    end,
    boss = { min = 1, max = 1000, showdown = true },
    in_pool = function(self)
        return G.GAME and G.GAME.modifiers and G.GAME.modifiers.lnd_liquidation or false
    end,
    loc_vars = function(self)
        local current = G.GAME and G.GAME.blind
        if current and current.config and current.config.blind == self then
            return { key = "bl_lnd_war_fight" }
        end
        return {}
    end,

    set_blind = function(self)
        if not G.GAME.lnd_war_combo then G.GAME.lnd_war_combo = LND_war_roll_combo() end
        G.GAME.lnd_weakened = nil
        local b = G.GAME.blind
        b.lnd_only_hand, b.lnd_hands_seen, b.lnd_fish = nil, {}, nil

        if has("needle") then
            b.lnd_hands_sub = G.GAME.round_resets.hands - 1
            ease_hands_played(-b.lnd_hands_sub)
        end
        if has("water") then
            b.lnd_discards_sub = G.GAME.current_round.discards_left
            ease_discard(-b.lnd_discards_sub)
        end
        if has("manacle") then
            b.lnd_hand_size_sub = 1
            G.hand:change_size(-1)
        end

        local ratio = (has("wall") and 4 or 1) * (has("final_vessel") and 6 or 1)
        if ratio > 1 and b.mult then
            b.lnd_mult_ratio = ratio
            b.chips = b.chips * ratio
            b.mult = b.mult * ratio
            b.chip_text = number_format(b.chips)
        end

        if has("final_acorn") then
            G.jokers:unhighlight_all()
            for _, j in ipairs(G.jokers.cards) do j:flip() end
            if #G.jokers.cards > 1 then
                G.E_MANAGER:add_event(Event({ trigger = "after", delay = 0.2, func = function()
                    for _, pitch in ipairs({ 0.85, 1.15, 1 }) do
                        G.E_MANAGER:add_event(Event({ func = function()
                            G.jokers:shuffle("lnd_war_acorn"); play_sound("cardSlide1", pitch); return true
                        end }))
                        delay(0.15)
                    end
                    return true
                end }))
            end
        end

        G.E_MANAGER:add_event(Event({ trigger = "after", delay = 0.6, func = function()
            LND_show_war_box()
            return true
        end }))
    end,

    recalc_debuff = function(self, card, from_blind)
        if card.area == G.jokers then return false end
        for _, k in ipairs(G.GAME.lnd_war_combo or {}) do
            if WAR_SUIT[k] and card:is_suit(WAR_SUIT[k], true) then return true end
            if k == "plant" and card:is_face(true) then return true end
            if k == "pillar" and card.ability.played_this_ante then return true end
        end
        return false
    end,

    debuff_hand = function(self, cards, hand, handname, check)
        local b = G.GAME.blind
        local blocked = (has("psychic") and #cards < 5)
            or (has("mouth") and b.lnd_only_hand and b.lnd_only_hand ~= handname)
            or (has("eye") and b.lnd_hands_seen and b.lnd_hands_seen[handname])
        if blocked then
            if not check then b.triggered = true end
            return true
        end
        if not check then
            if has("mouth") then b.lnd_only_hand = handname end
            if has("eye") then b.lnd_hands_seen[handname] = true end
            if has("ox") and handname == G.GAME.current_round.most_played_poker_hand then
                b.triggered = true
                ease_dollars(-G.GAME.dollars, true)
            end
            if has("arm") and G.GAME.hands[handname].level > 1 then
                b.triggered = true
                level_up_hand(b.children.animatedSprite, handname, nil, -1)
            end
        end
        return false
    end,

    modify_hand = function(self, cards, poker_hands, text, mult, hand_chips)
        if has("flint") then
            return math.max(math.floor(mult * 0.5 + 0.5), 1),
                   math.max(math.floor(hand_chips * 0.5 + 0.5), 0), true
        end
        return mult, hand_chips, false
    end,

    stay_flipped = function(self, area, card)
        if area ~= G.hand then return false end
        local b = G.GAME.blind
        if has("house") and G.GAME.current_round.hands_played == 0
            and G.GAME.current_round.discards_used == 0 then return true end
        if has("wheel") and pseudorandom(pseudoseed("lnd_war_wheel")) < G.GAME.probabilities.normal / 7 then
            return true
        end
        if has("mark") and card:is_face(true) then return true end
        if has("fish") and b.lnd_fish then return true end
        return false
    end,

    press_play = function(self)
        local b = G.GAME.blind
        if has("fish") then b.lnd_fish = true end
        if has("tooth") then
            b.triggered = true
            G.E_MANAGER:add_event(Event({ trigger = "after", delay = 0.2, func = function()
                for i = 1, #G.play.cards do
                    G.E_MANAGER:add_event(Event({ func = function()
                        G.play.cards[i]:juice_up(); return true
                    end }))
                    ease_dollars(-1)
                    delay(0.23)
                end
                return true
            end }))
        end
        if has("hook") then
            G.E_MANAGER:add_event(Event({ trigger = "after", delay = 0.2, func = function()
                local pool, any = {}, false
                for _, c in ipairs(G.hand.cards) do pool[#pool + 1] = c end
                for _ = 1, 2 do
                    if #pool > 0 then
                        local card, idx = pseudorandom_element(pool, pseudoseed("lnd_war_hook"))
                        G.hand:add_to_highlighted(card, true)
                        table.remove(pool, idx)
                        any = true
                        play_sound("card1", 1)
                    end
                end
                if any then G.FUNCS.discard_cards_from_highlighted(nil, true) end
                return true
            end }))
            b.triggered = true
        end
    end,

    drawn_to_hand = function(self)
        local b = G.GAME.blind
        b.lnd_fish = nil
        if has("final_bell") then
            local any = false
            for _, c in ipairs(G.hand.cards) do if c.ability.forced_selection then any = true end end
            if not any and G.hand.cards[1] then
                G.hand:unhighlight_all()
                local forced = pseudorandom_element(G.hand.cards, pseudoseed("lnd_war_bell"))
                forced.ability.forced_selection = true
                G.hand:add_to_highlighted(forced)
            end
        end
        if has("final_heart") and G.jokers.cards[1] then
            for _, j in ipairs(G.jokers.cards) do SMODS.debuff_card(j, false, "lnd_war_heart") end
            local j = pseudorandom_element(G.jokers.cards, pseudoseed("lnd_war_heart"))
            SMODS.debuff_card(j, true, "lnd_war_heart")
        end
    end,

    disable = function(self)
        local b = G.GAME.blind
        if b.lnd_mult_ratio then
            b.chips = b.chips / b.lnd_mult_ratio
            b.mult = b.mult / b.lnd_mult_ratio
            b.chip_text = number_format(b.chips)
            b.lnd_mult_ratio = nil
        end
        undo_common()
    end,
    defeat = function(self)
        undo_common()
        G.GAME.lnd_war_combo = nil
        G.GAME.lnd_weakened = nil
    end,
}

local blind_choice_ref = create_UIBox_blind_choice
function create_UIBox_blind_choice(blind_type, run_info)
    local t = blind_choice_ref(blind_type, run_info)
    if run_info or blind_type ~= "Boss" then return t end
    local choices = G.GAME and G.GAME.round_resets and G.GAME.round_resets.blind_choices
    if not (choices and choices.Boss == "bl_lnd_war" and G.GAME.lnd_war_combo) then return t end

    local function find_desc(node)
        if _G.type(node) ~= "table" then return nil end
        if node.config and node.config.id == "blind_desc" then return node end
        for _, child in ipairs(node.nodes or {}) do
            local found = find_desc(child)
            if found then return found end
        end
        return nil
    end

    local desc = find_desc(t)
    local holder = desc and desc.nodes and desc.nodes[1]
    if holder and holder.nodes then
        holder.nodes[#holder.nodes + 1] = { n = G.UIT.R, config = { align = "cm", padding = 0.05 }, nodes = {
            { n = G.UIT.R, config = {
                align = "cm", minw = 2.2, minh = 0.5, padding = 0.05, r = 0.1,
                colour = G.C.RED, hover = true, shadow = true, button = "lnd_war_view",
            }, nodes = {
                { n = G.UIT.T, config = { text = localize("lnd_war_ui_view"),
                    scale = 0.35, colour = G.C.UI.TEXT_LIGHT, shadow = true } } } } } }
    end
    return t
end

local blind_click_ref = Blind.click
function Blind:click()
    if blind_click_ref then blind_click_ref(self) end
    if self ~= G.GAME.blind then return end
    local ctrl = G.CONTROLLER
    if ctrl.cursor_up.time - ctrl.cursor_down.time > 0.3 then return end
    local key = self.config and self.config.blind and self.config.blind.key
    if key == "bl_lnd_war" and G.GAME.lnd_war_combo then
        LND_show_war_box()
    end
end
