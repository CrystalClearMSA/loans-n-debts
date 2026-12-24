local KEY = "j_lnd_ripper"

local B = function(x) if to_big then return to_big(x) end return x end

local function can_pay(card)
    if not card or not G.GAME or card.area ~= G.jokers then return false end
    if G.STATE ~= G.STATES.SELECTING_HAND then return false end
    if G.CONTROLLER.locked or (G.GAME.STOP_USE and G.GAME.STOP_USE > 0) then return false end
    if G.play and #G.play.cards > 0 then return false end
    local spendable = B(G.GAME.dollars) - B(G.GAME.bankrupt_at or 0)
    return spendable >= B(card.ability.extra.cost)
end

SMODS.Joker {
    key = "ripper",
    blueprint_compat = false,
    rarity = 2,
    cost = 6,
    pos = { x = 8, y = 1 },
    atlas = "LnDJokers",
    config = { extra = { stored = 0, cost = 5, mult = 20 } },

    loc_vars = function(self, info_queue, card)
        local ex = card.ability.extra
        return { vars = { ex.stored, ex.cost, ex.mult } }
    end,

    calculate = function(self, card, context)
        if context.blueprint then return end
        local ex = card.ability.extra

        if context.joker_main and ex.stored > 0 then
            return { mult = ex.stored }
        end

        if (context.after or context.debuffed_hand or (context.end_of_round and context.main_eval)) and ex.stored > 0 then
            ex.stored = 0
        end
    end,
}

G.FUNCS.lnd_can_pay_ripper = function(e)
    local card = e.config.ref_table
    if can_pay(card) then
        e.config.colour = G.C.GOLD
        e.config.button = "lnd_pay_ripper"
    else
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    end
end

G.FUNCS.lnd_pay_ripper = function(e)
    local card = e.config.ref_table
    if not can_pay(card) then return end
    local ex = card.ability.extra
    ease_dollars(-ex.cost)
    ex.stored = ex.stored + ex.mult
    play_sound("coin1")
    card:juice_up(0.3, 0.4)
    card_eval_status_text(card, "extra", nil, nil, nil, { message = "+" .. ex.stored, colour = G.C.MULT })
end

local function find_rows(node)
    if type(node) ~= "table" or not node.nodes then return end
    for _, ch in ipairs(node.nodes) do
        if type(ch) == "table" and ch.n == G.UIT.R then return node end
    end
    for _, ch in ipairs(node.nodes) do
        local r = find_rows(ch)
        if r then return r end
    end
end

local use_and_sell_ref = G.UIDEF.use_and_sell_buttons
function G.UIDEF.use_and_sell_buttons(card)
    local ret = use_and_sell_ref(card)
    if card and card.config and card.config.center and card.config.center.key == KEY
        and card.area == G.jokers then
        local col = find_rows(ret)
        if col then
            col.nodes[#col.nodes + 1] = {
                n = G.UIT.R, config = { align = "cl" }, nodes = {
                    { n = G.UIT.C, config = {
                        ref_table = card, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
                        hover = true, shadow = true, colour = G.C.GOLD,
                        button = "lnd_pay_ripper", func = "lnd_can_pay_ripper",
                    }, nodes = {
                        { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
                        { n = G.UIT.C, config = { align = "tm" }, nodes = {
                            { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                                { n = G.UIT.T, config = { text = "Pay", colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true } },
                            } },
                            { n = G.UIT.R, config = { align = "cm" }, nodes = {
                                { n = G.UIT.T, config = { text = "$", colour = G.C.WHITE, scale = 0.4, shadow = true } },
                                { n = G.UIT.T, config = { text = tostring(card.ability.extra.cost), colour = G.C.WHITE, scale = 0.55, shadow = true } },
                            } },
                        } },
                    } },
                },
            }
        end
    end
    return ret
end
