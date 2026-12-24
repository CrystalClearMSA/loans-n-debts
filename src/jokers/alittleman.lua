local lnd_alm_hand = nil
local lnd_alm_targets = {}

local function lnd_alm_reset()
    lnd_alm_hand = nil
    lnd_alm_targets = {}
end

local function lnd_alm_is_target(c)
    for _, t in ipairs(lnd_alm_targets) do
        if t == c then return true end
    end
    return false
end

if SMODS.calculate_main_scoring then
    local lnd_alm_main_scoring_ref = SMODS.calculate_main_scoring
    function SMODS.calculate_main_scoring(context, scoring_hand)
        local area = context.cardarea
        lnd_alm_main_scoring_ref(context, scoring_hand)

        if scoring_hand and area == G.play and context.scoring_hand == lnd_alm_hand then
            for _, target in ipairs(lnd_alm_targets) do
                if target.area == G.hand and not target.removed then
                    if target.debuff then
                        G.GAME.blind.triggered = true
                        G.E_MANAGER:add_event(Event({
                            trigger = 'immediate',
                            func = (function() SMODS.juice_up_blind(); return true end)
                        }))
                        card_eval_status_text(target, 'debuff')
                    else
                        local ctx = {}
                        for k, v in pairs(context) do ctx[k] = v end
                        ctx.cardarea = G.play
                        SMODS.score_card(target, ctx)
                    end
                end
            end
        end
    end

elseif print then
    print("SMODS.calculate_main_scoring not found, A Little Man will do nothing", "LnD")
end

SMODS.Joker {
    key = "alittleman",
    blueprint_compat = true,
    rarity = 1,
    cost = 4,
    pos = { x = 1, y = 0 },
    atlas = "LnDJokers",

    calculate = function(self, card, context)
        if context.before and context.scoring_hand and G.hand then
            if context.scoring_hand ~= lnd_alm_hand then
                lnd_alm_reset()
                lnd_alm_hand = context.scoring_hand
            end

            for i = #G.hand.cards, 1, -1 do
                local held = G.hand.cards[1]
                if not lnd_alm_is_target(held) then
                    table.insert(lnd_alm_targets, held)
                    table.insert(context.scoring_hand, held)
                    break
                end
            end
        elseif context.after then
            lnd_alm_reset()
        end
    end
}