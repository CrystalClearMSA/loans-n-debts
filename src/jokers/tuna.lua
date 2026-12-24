SMODS.Joker {
    key = "tuna",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 5, y = 1 },
    atlas = "LnDJokers",
    config = {
        extra = {
            percent = -50,
            Xmult = 3
        }
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.percent, card.ability.extra.Xmult
            }
        }
    end,

    add_to_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({
            func = function()
                G.GAME.discount_percent =
                    (G.GAME.discount_percent or 0) + card.ability.extra.percent
                for _, v in pairs(G.I.CARD) do
                    if v.set_cost then v:set_cost() end
                end
                return true
            end
        }))
    end,

    remove_from_deck = function(self, card, from_debuff)
        G.E_MANAGER:add_event(Event({
            func = function()
                G.GAME.discount_percent =
                    (G.GAME.discount_percent or 0) - card.ability.extra.percent
                for _, v in pairs(G.I.CARD) do
                    if v.set_cost then v:set_cost() end
                end
                return true
            end
        }))
    end,

    calculate = function(self, card, context)
        if context.joker_main then
            return {
                Xmult = card.ability.extra.Xmult
            }
        end
    end
}
