SMODS.Joker {
    key = "creepy",
    blueprint_compat = true,
    rarity = 2,
    cost = 5,
    pos = { x = 4, y = 1 },
    atlas = "LnDJokers",
    config = { extra = { chips = 200, chip_mod = -50, type = "Pair" } },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.chips,
                card.ability.extra.chip_mod,
                localize(card.ability.extra.type, "poker_hands")
            }
        }
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return {
                chips = card.ability.extra.chips
            }
        end

        if context.before and not context.blueprint and next(context.poker_hands[card.ability.extra.type]) then
            card.ability.extra.chips = card.ability.extra.chips + card.ability.extra.chip_mod
            if card.ability.extra.chips <= 0 then
                SMODS.destroy_cards(card, nil, nil, true)
                return {
                    message = "?!",
                    colour = G.C.DARK_EDITION
                }
            end

            return {
                message = "-50",
                colour = G.C.CHIPS
            }
        end
    end
}
