local ed = ease_dollars
function ease_dollars(mod, x)
    ed(mod, x)

    local gain = to_big(mod or 0)
    if gain > to_big(0) then
        for i = 1, #G.jokers.cards do
            eval_card(G.jokers.cards[i], {
                lnd_insurancefraud_money_gain = gain
            })
        end
    end
end

SMODS.Joker {
    key = "insurancefraud",
    blueprint_compat = true,
    rarity = 1,
    cost = 4,
    pos = { x = 9, y = 1 },
    atlas = "LnDJokers",
    config = { extra = { mult = 0, mult_mod = 2, dollar_mod = 1 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.mult, card.ability.extra.mult_mod, card.ability.extra.dollar_mod } }
    end,

    calculate = function(self, card, context)
        if context.lnd_insurancefraud_money_gain and not context.blueprint
        and context.lnd_insurancefraud_money_gain > to_big(0) then
            ease_dollars(-card.ability.extra.dollar_mod)
            card.ability.extra.mult = card.ability.extra.mult + card.ability.extra.mult_mod
            return {
                message = localize { vars = { card.ability.extra.mult } }
            }
        end

        if context.joker_main then
            return {
                mult = card.ability.extra.mult
            }
        end
    end
}