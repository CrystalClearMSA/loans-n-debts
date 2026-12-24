SMODS.Joker {
    key = "floppydisk",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 9, y = 0 },
    atlas = "LnDJokers",
    config = { extra = { rounds = 0, required = 4 } },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.rounds, card.ability.extra.required } }
    end,

    calculate = function(self, card, context)
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint then
            card.ability.extra.rounds = card.ability.extra.rounds + 1

            return {
                message = (card.ability.extra.rounds < card.ability.extra.required)
                    and (card.ability.extra.rounds .. "/" .. card.ability.extra.required)
                    or "Active!",
                    colour = G.C.FILTER
            }
        end

    if context.joker_main and card.ability.extra.rounds >= card.ability.extra.required then
        local played_card = context.scoring_hand and context.scoring_hand[1]
            if played_card and G.hand and G.hand.cards then
                for i = 1, #G.hand.cards do
                    local hand_card = G.hand.cards[i]
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            copy_card(played_card, hand_card)
                            return true
                        end
                    }))
                end
            end
            G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.destroy_cards(card, nil, nil, true)
                    return true
                end
            }))
            return {
                message = "Converted!",
                colour = G.C.FILTER
            }
        end
    end
}