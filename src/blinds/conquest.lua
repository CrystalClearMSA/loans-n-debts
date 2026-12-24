local to_big = to_big or function(x) return x end

local PLUS_KEYS = { mult = true, h_mult = true, mult_mod = true }
local TIMES_KEYS = {
    x_mult = true, Xmult = true, xmult = true, x_mult_mod = true,
    Xmult_mod = true, h_x_mult = true,
}

local function lnd_conquest_active()
    local game = G.GAME
    local blind = game and game.blind
    return game
        and game.modifiers
        and game.modifiers.lnd_liquidation
        and blind
        and not blind.disabled
        and blind.config
        and blind.config.blind
        and blind.config.blind.key == "bl_lnd_conquest"
end

SMODS.Blind {
    key = "conquest",
    pos = { x = 0, y = 0 },
    atlas = "LnDBlinds",
    atlas_table = 'ANIMATION_ATLAS',
    boss = { min = 16 },
    boss_colour = HEX("FFE600"),
    mult = 5,
    dollars = 5,
    calc_dollar_bonus = function(self, blind)
        return 45, { set = "Blind", key = "bl_lnd_conquest" }
    end,
    set_blind = function(self)
        G.GAME.lnd_weakened = nil
    end,
    defeat = function(self)
        G.GAME.lnd_weakened = nil
    end,
    in_pool = function(self)
        return G.GAME and G.GAME.modifiers and G.GAME.modifiers.lnd_liquidation or false
    end,
}

local calculate_individual_effect_ref = SMODS.calculate_individual_effect
SMODS.calculate_individual_effect = function(effect, scored_card, key, amount, from_edition)
    if type(amount) ~= "nil" and (PLUS_KEYS[key] or TIMES_KEYS[key]) and lnd_conquest_active() then
        if PLUS_KEYS[key] then
            if to_big(amount) > to_big(0) then
                amount = amount - (G.GAME.lnd_weakened and 25 or 50)
            end
        elseif not (to_big(amount) == to_big(1)) then
            amount = amount - (G.GAME.lnd_weakened and 0.375 or 0.75)
        end
    end
    return calculate_individual_effect_ref(effect, scored_card, key, amount, from_edition)
end
