    local function jump_to_random_slot(card)
    local cards = G.jokers.cards
    if #cards < 2 then return end
    local old
    for i, c in ipairs(cards) do
        if c == card then old = i; break end
    end
    if not old then return end
    local new = pseudorandom(pseudoseed("lnd_starfish"), 1, #cards - 1)
    if new >= old then new = new + 1 end

    table.remove(cards, old)
    table.insert(cards, new, card)
    G.jokers:set_ranks()
    G.jokers:align_cards()
    card:juice_up(0.5, 0.5)
end

local function set_jokers_draggable(can)
    if not (G.jokers and G.jokers.cards) then return end
    for _, j in ipairs(G.jokers.cards) do
        if j.states and j.states.drag then j.states.drag.can = can end
    end
end

SMODS.Joker {
    key = "starfish",
    rarity = 1,
    cost = 4,
    pos = { x = 7, y = 4 },
    atlas = "LnDJokers",
    blueprint_compat = true,
    config = { extra = { xmult = 2, locked = false } },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.xmult } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return { xmult = card.ability.extra.xmult }
        end

        if context.setting_blind then
            jump_to_random_slot(card)
            card.ability.extra.locked = true
            set_jokers_draggable(false)
        end

        if context.end_of_round and not context.individual and not context.repetition then
            card.ability.extra.locked = false
            set_jokers_draggable(true)
        end
    end,

    update = function(self, card, dt)
        if card.area == G.jokers and card.ability.extra.locked then
            set_jokers_draggable(false)
        end
    end,

    remove_from_deck = function(self, card, from_debuff)
        if card.ability.extra.locked then set_jokers_draggable(true) end
    end,
}