SMODS.Joker {
    key = "walktheline",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 6, y = 1 },
    atlas = "LnDJokers",
    config = {
        extra = {
            dollars = 5,
            penalty = 7,
            low = 25,
            high = 75
        }
    },

    loc_vars = function(self, info_queue, card)
        local ex = card.ability.extra
        return { vars = { ex.dollars, ex.penalty, ex.low, ex.high } }
    end,

    calculate = function(self, card, context)
        if context.after then
            local ex = card.ability.extra
            local score = SMODS.last_hand_score

            if score then
                local big = to_big or function(x) return x end
                local req = big(G.GAME.blind.chips)
                local s = big(score)
                local too_low = s < req * (ex.low / 100)
                local too_high = s > req * (ex.high / 100)
                if too_low or too_high then
                    return { dollars = -ex.penalty }
                end
            end

            return { dollars = ex.dollars }
        end
    end,
}