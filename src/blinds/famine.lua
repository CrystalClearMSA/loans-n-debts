local function lnd_famine_take(list, count, seed, check_eternal)
    local eligible = {}
    for _, card in ipairs(list) do
        if not check_eternal or not SMODS.is_eternal(card, { destroy_cards = true }) then
            eligible[#eligible + 1] = card
        end
    end
    if count > #eligible then count = #eligible end
    if count <= 0 then return {} end
    pseudoshuffle(eligible, pseudoseed(seed))
    local out = {}
    for i = 1, count do out[i] = eligible[i] end
    return out
end

local function lnd_famine_amount(total, stage)
    if G.GAME.lnd_weakened then
        if stage >= 4 then return math.ceil(total / 2) end
        return math.ceil(total / 3)
    end
    if stage >= 4 then return total end
    return math.ceil(total / 2)
end

local function lnd_famine_copy(area)
    local list = {}
    for _, card in ipairs(area or {}) do list[#list + 1] = card end
    return list
end

local function lnd_famine_strike(stage)
    local playing = lnd_famine_copy(G.playing_cards)
    local consumables = lnd_famine_copy(G.consumeables and G.consumeables.cards)
    local jokers = lnd_famine_copy(G.jokers and G.jokers.cards)
    local tags = lnd_famine_copy(G.GAME.tags)

    local doomed_playing = lnd_famine_take(playing, lnd_famine_amount(#playing, stage), "lnd_famine_playing", true)
    local doomed_consumables = lnd_famine_take(consumables, lnd_famine_amount(#consumables, stage), "lnd_famine_consumable", true)
    local doomed_jokers = lnd_famine_take(jokers, lnd_famine_amount(#jokers, stage), "lnd_famine_joker", true)

    if #doomed_jokers > 0 then SMODS.destroy_cards(doomed_jokers) end
    if #doomed_consumables > 0 then SMODS.destroy_cards(doomed_consumables) end
    if #doomed_playing > 0 then SMODS.destroy_cards(doomed_playing) end

    local doomed_tags = lnd_famine_take(tags, lnd_famine_amount(#tags, stage), "lnd_famine_tag")
    for _, tag in ipairs(doomed_tags) do tag:remove() end
end

SMODS.Blind {
    key = "famine",
    pos = { x = 0, y = 2 },
    atlas = "LnDBlinds",
    atlas_table = 'ANIMATION_ATLAS',
    boss = { min = 16 },
    boss_colour = HEX("2E7D32"),
    mult = 5,
    dollars = 5,
    calc_dollar_bonus = function(self, blind)
        return 145, { set = "Blind", key = "bl_lnd_famine" }
    end,
    in_pool = function(self)
        return G.GAME and G.GAME.modifiers and G.GAME.modifiers.lnd_liquidation or false
    end,

    set_blind = function(self)
        G.GAME.lnd_famine_hands = 0
        G.GAME.lnd_weakened = nil
    end,

    defeat = function(self)
        G.GAME.lnd_famine_hands = nil
        G.GAME.lnd_weakened = nil
    end,

    calculate = function(self, blind, context)
        if context.after and not context.blueprint and G.GAME.modifiers.lnd_liquidation then
            G.GAME.lnd_famine_hands = (G.GAME.lnd_famine_hands or 0) + 1
            lnd_famine_strike(G.GAME.lnd_famine_hands)
        end
    end,
}
