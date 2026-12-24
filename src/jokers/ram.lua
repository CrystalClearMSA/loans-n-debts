local function to_num(x)
    if to_number then return to_number(x) end
    return x
end

SMODS.Joker {
    key = "ram",
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    pos = { x = 2, y = 2 },
    atlas = "LnDJokers",
    config = { extra = { accumulated_m = 0 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { to_num(card.ability.extra.accumulated_m) } }
    end,

    calculate = function(self, card, context)
        if context.final_scoring_step and not context.blueprint then
            card.ability.extra.accumulated_m =
                to_num(card.ability.extra.accumulated_m) + to_num(mult / 2)
        end

        if context.end_of_round and context.main_eval and not context.blueprint then
            if to_num(card.ability.extra.accumulated_m) > 0 then
                card.ability.extra.accumulated_m = 0
                return { message = localize("k_reset") }
            end
        end

        if context.joker_main and G.GAME.current_round.hands_left == 0 then
            local amount = to_num(card.ability.extra.accumulated_m)
            if amount > 0 then
                return { mult = amount }
            end
        end
    end
}