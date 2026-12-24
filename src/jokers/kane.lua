SMODS.Joker {
    key = "kane",
    blueprint_compat = true,
    rarity = 3,
    cost = 7,
    pos = { x = 2, y = 1 },
    soul_pos = { x = 1, y = 4},
    atlas = "LnDJokers",

    config = { extra = { mult = 50, odds = 4 } },

    loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "lynch_odds")
        return { vars = { card.ability.extra.mult, numerator, denominator } }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return {
                mult = card.ability.extra.mult
            }
        end

        if context.after and not context.blueprint then
             if SMODS.pseudorandom_probability(card, "lynch_odds", 1, card.ability.extra.odds) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMODS.add_card({
                        key = "j_lnd_lynch",
                        set = "Joker"
                    })
                        SMODS.destroy_cards(card, nil, nil, true)
                        return true
                    end
                }))
                return {
                    message = "Flipped!",
                    colour = G.C.DARK_EDITION
                }
            end
        end
    end
}