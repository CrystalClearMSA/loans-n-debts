SMODS.Joker {
    key = "nosramus",
    blueprint_compat = true,
    rarity = 2,
    cost = 5,
    pos = { x = 7, y = 1 },
    atlas = "LnDJokers",
    config = { extra = { destroy = 1 } },

    calculate = function(self, card, context)
        if context.before and G.GAME.current_round.hands_played == 0 and #context.full_hand == 1 then
            local destroyed_cards = {}
            local temp_hand = {}

            if context.scoring_hand[1] then
                context.scoring_hand[1]:set_edition({ negative = true }, true)
            end

            if G.hand and #G.hand.cards > 0 then
                for _, playing_card in ipairs(G.hand.cards) do
                    temp_hand[#temp_hand + 1] = playing_card
                end

                table.sort(temp_hand, function(a, b)
                    return not a.playing_card or not b.playing_card or a.playing_card < b.playing_card
                end)

                pseudoshuffle(temp_hand, pseudoseed("nosramus"))
                for i = 1, math.min(card.ability.extra.destroy, #temp_hand) do
                    destroyed_cards[#destroyed_cards + 1] = temp_hand[i]
                end
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.4,
                    func = function()
                        play_sound("tarot1")
                        card:juice_up(0.3, 0.5)
                        SMODS.destroy_cards(destroyed_cards)
                        return true
                    end
                }))
            end

            return {
                message = "Negative!",
                G.C.DARK_EDITION
            }
        end
    end
}