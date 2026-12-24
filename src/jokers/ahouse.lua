SMODS.Joker {
    key = "ahouse",
    blueprint_compat = true,
    rarity = 2,
    cost = 5,
    pos = { x = 2, y = 0 },
    atlas = "LnDJokers",
    config = { extra = { repetitions = 5, type = "Full House" } },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.repetitions,
                localize(card.ability.extra.type, "poker_hands")
            }
        }
    end,

    calculate = function(self, card, context)
        if context.before and not context.blueprint and context.scoring_name == card.ability.extra.type then
            for i = 2, #context.scoring_hand do
                SMODS.debuff_card(context.scoring_hand[i], true, self.key)
            end
        end

        if context.repetition and context.cardarea == G.play and context.scoring_name == card.ability.extra.type and context.other_card == context.scoring_hand[1] then
            return { repetitions = card.ability.extra.repetitions }
        end

        if context.after and not context.blueprint then
            local played = context.full_hand
            local source = self.key
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.3,
                func = function()
                    for _, c in ipairs(played) do
                        SMODS.debuff_card(c, false, source)
                    end
                    return true
                end
            }))
        end
    end
}