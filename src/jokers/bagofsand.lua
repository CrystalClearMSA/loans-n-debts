SMODS.Joker {
    key = "bagofsand",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 0, y = 2 },
    atlas = "LnDJokers",
    config = { extra = {} },

    calculate = function(self, card, context)
        if context.joker_main then
            return {
                message = "Swapped!",
                colour = G.C.FILTER,
                extra = { swap = true },
            }
        end
    end,
}
