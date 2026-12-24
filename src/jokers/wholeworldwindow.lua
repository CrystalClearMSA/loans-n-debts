SMODS.Joker {
    key = "wholeworldwindow",
    blueprint_compat = true,
    rarity = 3,
    cost = 7,
    pos = { x = 3, y = 0 },
    atlas = "LnDJokers",
    config = { extra = { Xmult = 1, Xmult_mod = 0.75 } },

    loc_vars = function(self, info_queue, card)
        return { vars = {
            card.ability.extra.Xmult,
            card.ability.extra.Xmult_mod
        }}
    end,

    calculate = function(self, card, context)
        local function all_five_score()
            return G.GAME.current_round.hands_played == 0
                and context.full_hand and #context.full_hand == 5
                and context.scoring_hand and #context.scoring_hand == 5
        end

        if context.first_hand_drawn and not context.blueprint then
            local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES end
            juice_card_until(card, eval, true)
        end

        if context.before and not context.blueprint and all_five_score() then
            card.ability.extra.Xmult = card.ability.extra.Xmult + card.ability.extra.Xmult_mod
        end

        if context.destroy_card and not context.blueprint and all_five_score() then
            for _, c in ipairs(context.full_hand) do
                if context.destroy_card == c then
                    return { remove = true }
                end
            end
        end

        if context.joker_main then
            return {
                Xmult = card.ability.extra.Xmult
            }
        end
    end
}