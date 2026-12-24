local marked = {}
local needs_shuffle = false

SMODS.Joker {
    key = "cheating",
    blueprint_compat = false,
    rarity = 1,
    cost = 4,
    pos = { x = 1, y = 1 },
    atlas = "LnDJokers",
    config = { extra = {} },

    calculate = function(self, card, context)
        if context.blueprint then return end

        if context.after then
            marked = {}
            for _, c in ipairs(context.scoring_hand or {}) do
                marked[c] = true
            end
            return
        end

        if context.stay_flipped and context.from_area == G.play and context.to_area == G.discard
            and context.other_card and marked[context.other_card] then
            marked[context.other_card] = nil
            needs_shuffle = true
            return { modify = { to_area = G.deck } }
        end

        if context.drawing_cards and needs_shuffle then
            needs_shuffle = false
            G.deck:shuffle("lnd_cheating")
        end
    end,
}
