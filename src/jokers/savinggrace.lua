SMODS.Joker {
    key = "savinggrace",
    blueprint_compat = true,
    rarity = 1,
    cost = 6,
    pos = { x = 1, y = 2 },
    atlas = "LnDJokers",
    config = { extra = { xmult = 3, cost = 5, threshold = 0.75 } },

    loc_vars = function(self, info_queue, card)
        local ex = card.ability.extra
        return { vars = { ex.xmult, ex.cost, math.floor(ex.threshold * 100 + 0.5) } }
    end,

    calculate = function(self, card, context)
        if not context.joker_main then return end
        local ex = card.ability.extra
        if G.GAME.current_round.hands_left ~= 0 then return end
        local target = to_big(G.GAME.blind.chips) * ex.threshold
        if to_big(G.GAME.chips) < target then
            return {
                xmult = ex.xmult,
                dollars = -ex.cost,
            }
        end
    end,
}
