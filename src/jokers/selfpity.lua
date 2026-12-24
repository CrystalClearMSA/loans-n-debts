SMODS.Joker {
    key = "selfpity",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 8, y = 0 },
    atlas = "LnDJokers",
    config = { extra = {
        Xmult = 0.75,
        Xmult_mod = 0.05,
        unique_cards = {}
    }},

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.Xmult_mod, card.ability.extra.Xmult, card.ability.extra.mult } }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            local id = context.other_card.sort_id
            card.ability.extra.unique_cards = card.ability.extra.unique_cards or {}

            if not card.ability.extra.unique_cards[id] and not context.blueprint then
                card.ability.extra.unique_cards[id] = true
                card.ability.extra.Xmult = card.ability.extra.Xmult + card.ability.extra.Xmult_mod
                return {
                    message = localize { vars = { card.ability.extra.Xmult } }
                }
            end
        end

        if context.joker_main then
            return {
                Xmult = card.ability.extra.Xmult,
            }
        end
    end
}