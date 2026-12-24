SMODS.Joker {
    key = "outlaw",
    blueprint_compat = true,
    rarity = 1,
    cost = 4,
    pos = { x = 4, y = 0 },
    atlas = "LnDJokers",
    config = { extra = { chips = 20 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.chips } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round then
            if context.other_card:get_id() <= 10 and context.other_card:get_id() >= 0 then
                if context.other_card.debuff then
                    return {
                        message = "Debuffed!",
                        colour = G.C.RED
                    }
                else
                    return {
                        chips = card.ability.extra.chips
                    }
                end
            end
        end
    end
}
