local tunables = {
    cap_played = 0,
    cap_held = 0,
    end_of_round_held = true
}

local function streaming_counts(card)
    if not G.jokers or not G.jokers.cards then return 0, 0 end
    local idx
    for i, j in ipairs(G.jokers.cards) do
        if j == card then
            idx = i
            break
        end
    end
    if not idx then return 0, 0 end
    local played = #G.jokers.cards - idx
    local held = idx - 1
    if tunables.cap_played > 0 then played = math.min(played, tunables.cap_played) end
    if tunables.cap_held > 0 then held = math.min(held, tunables.cap_held) end
    return played, held
end

SMODS.Joker {
    key = "streaming",
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    in_pool = function(self, args) return false end,
    atlas = "LnDStreaming",
    pos = { x = 0, y = 0 },
    config = { extra = {} },

    loc_vars = function(self, info_queue, card)
        local played, held = 0, 0
        if card.area == G.jokers then
            played, held = streaming_counts(card)
        end
        return { vars = { played, held } }
    end,

    calculate = function(self, card, context)
        if context.blueprint then return end

        if context.repetition and context.cardarea == G.play then
            local played = streaming_counts(card)
            if played > 0 then
                return { repetitions = played }
            end
        end

        if context.repetition and context.cardarea == G.hand then
            if context.end_of_round and not tunables.end_of_round_held then return end
            if not (next(context.card_effects[1]) or #context.card_effects > 1) then return end
            local _, held = streaming_counts(card)
            if held > 0 then
                return { repetitions = held }
            end
        end
    end
}
