LnD = LnD or {}
LnD.quests = LnD.quests or {}
LnD.quest_list = LnD.quest_list or {}

function LnD.register_quest(def)
    assert(def.key and def.goal and def.calculate, "quest needs key, goal, calculate")
    if not LnD.quests[def.key] then
        table.insert(LnD.quest_list, def.key)
    end
    LnD.quests[def.key] = def
end

function LnD.pick(card, list, seed)
    local n = #list
    if n == 0 then return nil end
    for i = 1, n - 1 do
        if SMODS.pseudorandom_probability(card, seed .. "_" .. i, 1, n - i + 1, seed, true) then
            return list[i]
        end
    end
    return list[n]
end

local function tagged_card(id)
    if not id then return end
    for _, c in ipairs(G.playing_cards or {}) do
        if c.ability and c.ability.lnd_quest_tag == id then return c end
    end
end

-- Digital
LnD.register_quest {
    key = "digital_quest",
    text  = "Score the tagged card 20 times",
    goal = 20,
    rewards = { "j_lnd_digital" },
    calculate = function(card, context)
        local state = card.ability.extra.state
        local id = state.tag_id
        if not id then return end
        local lost = false
        if context.remove_playing_cards then
            for _, removed in ipairs(context.removed or {}) do
                if removed.ability and removed.ability.lnd_quest_tag == id then lost = true end
            end
        elseif context.before or (context.end_of_round and context.main_eval) then
            lost = not tagged_card(id)
        end
        if lost then
            state.tag_id = nil
            return { set = 0 }
        end
        if context.before then
            for _, scored_card in ipairs(context.scoring_hand) do
                if scored_card.ability.lnd_quest_tag == id and not scored_card.debuff then return 1 end
            end
        end
    end,
}

-- Cassette
LnD.register_quest {
    key = "cassette_quest",
    text  = "Finish 8 rounds in a row with",
    text2 = "equal hands and discards left",
    goal = 8,
    rewards = { "j_lnd_cassette" },
    calculate = function(card, context)
        if context.end_of_round and context.main_eval and not context.game_over then
            local hands = G.GAME.current_round.hands_left
            if hands > 0 and hands == G.GAME.current_round.discards_left then return 1 end
            return { set = 0 }
        end
    end,
}

-- Vinyl
LnD.register_quest {
    key = "vinyl_quest",
    text  = "Sell 50 Tarot or Planet cards",
    goal = 50,
    rewards = { "j_lnd_vinyl" },
    calculate = function(card, context)
        if context.selling_card and context.card and context.card.ability then
            local set = context.card.ability.set
            if set == "Tarot" or set == "Planet" then return 1 end
        end
    end,
}

-- Streaming
LnD.register_quest {
    key = "streaming_quest",
    text  = "Destroy 20 Jokers",
    text2 = "within 9 rounds",
    goal = 20,
    rewards = { "j_lnd_streaming" },
    calculate = function(card, context)
        if context.end_of_round and context.main_eval and not context.game_over then
            local targets = {}
            local index
            for i, joker in ipairs(G.jokers.cards) do
                if joker == card then index = i end
            end
            if index then
                for i = index + 1, math.min(index + 3, #G.jokers.cards) do
                    local joker = G.jokers.cards[i]
                    if not SMODS.is_eternal(joker, card) and not joker.getting_sliced then
                        targets[#targets + 1] = joker
                    end
                end
            end
            if #targets > 0 then SMODS.destroy_cards(targets) end

            local st = card.ability.extra.state
            st.window = st.window or {}
            table.insert(st.window, #targets)
            while #st.window > 9 do table.remove(st.window, 1) end

            local total = 0
            for _, n in ipairs(st.window) do total = total + n end
            return { set = total }
        end
    end,
}

-- CD
LnD.register_quest {
    key = "cd_quest",
    text  = "Strip 100 Enhancements & Seals",
    text2 = "from scored cards",
    goal = 100,
    rewards = { "j_lnd_cd" },
    calculate = function(card, context)
        local state = card.ability.extra.state
        if context.before and not context.blueprint and state and state.strip then
            local stripped = 0
            for _, scored_card in ipairs(context.scoring_hand) do
                if not scored_card.debuff then
                    local touched = false
                    if next(SMODS.get_enhancements(scored_card)) then
                        scored_card:set_ability("c_base", nil, true)
                        stripped = stripped + 1
                        touched = true
                    end

                    if scored_card.seal then
                        scored_card:set_seal(nil, true)
                        local ab = scored_card.ability
                        ab.lnd_back_seal, ab.lnd_back_seal_ab = nil, nil
                        ab.lnd_seal_oldest, ab.lnd_double_seal = nil, nil
                        stripped = stripped + 1
                        touched = true
                    end

                    if touched then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                scored_card:juice_up()
                                return true
                            end,
                        }))
                    end
                end
            end

            if stripped > 0 then return stripped end
        end
    end,
}

SMODS.Joker {
    key = "questjoker",
    blueprint_compat = false,
    rarity = 2,
    cost = 5,
    pos = { x = 3, y = 2 },
    soul_pos = { x = 4, y = 4 },
    atlas = "LnDJokers",
    config = { extra = {
        quest = nil,
        progress = 0,
        goal = 1,
        claimed = false,
        state = {},
    }},

    set_ability = function(self, card, initial, delay_sprites)
        local ex = card.ability.extra
        if not ex.quest and #LnD.quest_list > 0 then
            local key = LnD.pick(card, LnD.quest_list, "lnd_questjoker_quest")
            ex.quest = key
            ex.goal = LnD.quests[key].goal
        end
    end,

    remove_from_deck = function(self, card, from_debuff)
        local state = card.ability.extra.state
        local id = state and state.tag_id
        if from_debuff or not id then return end
        for _, other in ipairs(G.jokers and G.jokers.cards or {}) do
            local ex = other ~= card and other.ability and other.ability.extra
            if type(ex) == "table" and type(ex.state) == "table" and ex.state.tag_id == id then return end
        end
        local tagged = tagged_card(id)
        if tagged then tagged.ability.lnd_quest_tag = nil end
    end,

    loc_vars = function(self, info_queue, card)
        local ex = card.ability.extra
        return {
            key = ex.quest and (self.key .. "_" .. ex.quest) or nil,
            vars = { ex.progress, ex.goal },
        }
    end,

    calculate = function(self, card, context)
        if context.blueprint then return end
        local ex = card.ability.extra
        local quest = ex.quest and LnD.quests[ex.quest]
        if ex.claimed or not quest then return end
        ex.state = ex.state or {}

        local ret = quest.calculate(card, context)
        if not ret then return end

        local before = ex.progress
        if type(ret) == "table" then
            if ret.set then ex.progress = ret.set
            elseif ret.gain then ex.progress = ex.progress + ret.gain end
        else
            ex.progress = ex.progress + ret
        end
        if ex.progress > ex.goal then ex.progress = ex.goal end
        if ex.progress == before then return end

        if ex.progress >= ex.goal then
            ex.claimed = true
            local reward = LnD.pick(card, quest.rewards or ex.rewards, "lnd_questjoker_reward")

            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card({
                        key = reward,
                        set = "Joker",
                    })
                    SMODS.destroy_cards(card)
                    return true
                end,
            }))
            return {
                message = "Congratulations!",
                colour = G.C.DARK_EDITION,
            }
        elseif not quest.silent then
            return {
                message = ex.progress .. "/" .. ex.goal,
                colour = G.C.ATTENTION,
            }
        end
    end,
}

G.FUNCS.lnd_can_strip = function(e)
    local state = e.config.ref_table.ability.extra.state
    e.config.colour = state.strip and G.C.RED or G.C.GREY
end

G.FUNCS.lnd_toggle_strip = function(e)
    local card = e.config.ref_table
    local state = card.ability.extra.state
    state.strip = not state.strip
    state.strip_label = state.strip and "(active!)" or " "
    play_sound("button")
    card:juice_up(0.3, 0.4)
end

local function find_rows(node)
    if type(node) ~= "table" or not node.nodes then return end
    for _, ch in ipairs(node.nodes) do
        if type(ch) == "table" and ch.n == G.UIT.R then return node end
    end
    for _, ch in ipairs(node.nodes) do
        local r = find_rows(ch)
        if r then return r end
    end
end

local use_and_sell_ref = G.UIDEF.use_and_sell_buttons
function G.UIDEF.use_and_sell_buttons(card)
    local ret = use_and_sell_ref(card)
    if not (card and card.config and card.config.center and card.config.center.key == "j_lnd_questjoker"
        and card.area == G.jokers) then
        return ret
    end
    local ex = card.ability.extra
    local col = ex.quest == "cd_quest" and not ex.claimed and find_rows(ret)
    if col then
        ex.state = ex.state or {}
        ex.state.strip_label = ex.state.strip and "(active!)" or " "
        col.nodes[#col.nodes + 1] = {
            n = G.UIT.R, config = { align = "cl" }, nodes = {
                { n = G.UIT.C, config = {
                    ref_table = card, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
                    hover = true, shadow = true, colour = G.C.GREY,
                    button = "lnd_toggle_strip", func = "lnd_can_strip",
                }, nodes = {
                    { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                    { n = G.UIT.C, config = { align = "tm" }, nodes = {
                        { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                            { n = G.UIT.T, config = { text = "Strip", colour = G.C.UI.TEXT_LIGHT, scale = 0.45, shadow = true } },
                        } },
                        { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                            { n = G.UIT.T, config = { ref_table = ex.state, ref_value = "strip_label", colour = G.C.WHITE, scale = 0.35, shadow = true } },
                        } },
                    } },
                } },
            },
        }
    end
    return ret
end

local function can_tag(card)
    if not (card and card.area == G.jokers and G.playing_cards) then return false end
    local ex = card.ability.extra
    return not ex.claimed and not tagged_card(ex.state and ex.state.tag_id)
end

G.FUNCS.lnd_can_tag = function(e)
    if can_tag(e.config.ref_table) then
        e.config.colour = G.C.GOLD
        e.config.button = "lnd_tag_card"
    else
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    end
end

G.FUNCS.lnd_tag_card = function(e)
    local card = e.config.ref_table
    if not can_tag(card) then return end
    local ex = card.ability.extra
    ex.state = ex.state or {}
    local pool = {}
    for _, c in ipairs(G.playing_cards) do
        if not c.ability.lnd_quest_tag then pool[#pool + 1] = c end
    end
    if #pool == 0 then return end
    local target = pseudorandom_element(pool, pseudoseed("lnd_quest_tag"))
    G.GAME.lnd_quest_tags = (G.GAME.lnd_quest_tags or 0) + 1
    ex.state.tag_id = G.GAME.lnd_quest_tags
    ex.progress = 0
    target.ability.lnd_quest_tag = ex.state.tag_id
    play_sound("button")
    card:juice_up(0.3, 0.4)
    target:juice_up(0.3, 0.4)
end

local tag_buttons_ref = G.UIDEF.use_and_sell_buttons
function G.UIDEF.use_and_sell_buttons(card)
    local ret = tag_buttons_ref(card)
    if not (card and card.config and card.config.center and card.config.center.key == "j_lnd_questjoker"
        and card.area == G.jokers) then
        return ret
    end
    local ex = card.ability.extra
    local col = ex.quest == "digital_quest" and not ex.claimed and find_rows(ret)
    if col then
        col.nodes[#col.nodes + 1] = {
            n = G.UIT.R, config = { align = "cl" }, nodes = {
                { n = G.UIT.C, config = {
                    ref_table = card, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
                    hover = true, shadow = true, colour = G.C.GOLD,
                    button = "lnd_tag_card", func = "lnd_can_tag",
                }, nodes = {
                    { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                    { n = G.UIT.C, config = { align = "tm" }, nodes = {
                        { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                            { n = G.UIT.T, config = { text = "Tag", colour = G.C.UI.TEXT_LIGHT, scale = 0.45, shadow = true } },
                        } },
                    } },
                } },
            },
        }
    end
    return ret
end

local set_ability_ref = Card.set_ability
function Card:set_ability(...)
    local tag = self.ability and self.ability.lnd_quest_tag
    local ret = set_ability_ref(self, ...)
    if self.ability then self.ability.lnd_quest_tag = tag end
    return ret
end

local copy_card_ref = copy_card
function copy_card(other, new_card, ...)
    local tag = new_card and new_card.ability and new_card.ability.lnd_quest_tag
    local ret = copy_card_ref(other, new_card, ...)
    if ret and ret.ability then ret.ability.lnd_quest_tag = tag end
    return ret
end

SMODS.DrawStep {
    key = "lnd_quest_tag",
    order = 40,
    func = function(self, layer)
        if not (self.ability and self.ability.lnd_quest_tag and self.children.center) then return end
        local sprite = G.lnd_quest_tag_sprite
        if not sprite then
            sprite = Sprite(0, 0, G.CARD_W, G.CARD_H, G.ASSET_ATLAS["lnd_LnDQuestTag"], { x = 0, y = 0 })
            G.lnd_quest_tag_sprite = sprite
        end
        sprite.role.draw_major = self
        sprite:draw_shader("dissolve", nil, nil, nil, self.children.center)
    end,
    conditions = { vortex = false, facing = "front" },
}
