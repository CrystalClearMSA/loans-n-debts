SMODS.Joker {
    key = "lynch",
    blueprint_compat = true,
    rarity = 3,
    cost = 7,
    pos = { x = 3, y = 1 },
    soul_pos = { x = 2, y = 4},
    atlas = "LnDJokers",

    config = { extra = { max = 4, min = 0.5, odds = 4 } },

    loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "kane_odds")
        return { vars = { card.ability.extra.max, card.ability.extra.min, numerator, denominator } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return {
                Xmult = pseudorandom("lynch_xmult", card.ability.extra.min, card.ability.extra.max)
            }
        end

        if context.after and not context.blueprint then
            if SMODS.pseudorandom_probability(card, "kane_odds", 1, card.ability.extra.odds) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMODS.add_card({
                        key = "j_lnd_kane",
                        set = "Joker"
                    })
                        SMODS.destroy_cards(card, nil, nil, true)
                        return true
                    end
                }))
                return {
                    message = "!deppliF",
                    colour = G.C.DARK_EDITION
                }
            end
        end
    end
}
