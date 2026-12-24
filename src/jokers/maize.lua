SMODS.Joker {
    key = "maize",
    blueprint_compat = true,
    rarity = 1,
    cost = 5,
    pos = { x = 6, y = 0 },
    atlas = "LnDJokers",
    config = { extra = { odds = 2, Xmult = 3, chips = -10 } },

    loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "lnd_maize")

        return {
            vars = {
                numerator,
                denominator,
                card.ability.extra.Xmult,
                card.ability.extra.chips
            }
        }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            local ret = {}
            if SMODS.pseudorandom_probability(card, "lnd_maize", 1, card.ability.extra.odds) then
                ret.Xmult = card.ability.extra.Xmult
            end
            ret.chips = card.ability.extra.chips
            return ret
        end
    end
}
