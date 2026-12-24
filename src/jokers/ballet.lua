SMODS.Joker {
    key = "ballet",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 0, y = 1 },
    atlas = "LnDJokers",
    config = { extra = {
        Xmult = 0.5,
        Xmult_gain = 0.5,
        Xmult_start = 0.5,
        Xmult_max = 5,
        last_hand = false
    }},

    loc_vars = function(self, info_queue, card)
        local ex = card.ability.extra
        local shown = ex.last_hand and localize(ex.last_hand, "poker_hands") or "None"
        return { vars = { ex.Xmult, ex.Xmult_gain, shown } }
    end,

    calculate = function(self, card, context)
        local ex = card.ability.extra

        if context.before and not context.blueprint then
            local previous = ex.last_hand
            ex.last_hand = context.scoring_name

            if not previous then return end

            if previous == context.scoring_name then
                if ex.Xmult < ex.Xmult_max then
                    ex.Xmult = math.min(ex.Xmult + ex.Xmult_gain, ex.Xmult_max)
                    return {
                        message = localize { type = "variable", key = "a_xmult", vars = { ex.Xmult } }
                    }
                end
            elseif ex.Xmult > ex.Xmult_start then
                ex.Xmult = ex.Xmult_start
                return {
                    message = "Reset!",
                    colour = G.C.FILTER
                }
            end
        end

        if context.joker_main then
            return {
                Xmult = ex.Xmult
            }
        end
    end
}
