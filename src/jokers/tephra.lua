SMODS.Joker {
    key = "tephra",
    blueprint_compat = true,
    rarity = 1,
    cost = 5,
    pos = { x = 6, y = 4 },
    atlas = "LnDJokers",
    config = { extra = { mult = 4, chips = 30 }},

    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.m_mult
        info_queue[#info_queue+1] = G.P_CENTERS.m_bonus
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and
            SMODS.has_enhancement(context.other_card, "m_bonus") then
            return {
                mult = card.ability.extra.mult,
            }
        end

        if context.individual and context.cardarea == G.play and
            SMODS.has_enhancement(context.other_card, "m_mult") then
            return {
                chips = card.ability.extra.chips,
            }
        end
    end,

    in_pool = function(self, args)
        for _, playing_card in ipairs(G.playing_cards or {}) do
            if SMODS.has_enhancement(playing_card, "m_bonus") or SMODS.has_enhancement(playing_card, "m_mult") then
                return true
            end
        end
        return false
    end
}