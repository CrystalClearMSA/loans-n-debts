local to_big = to_big or function(x) return x end
local function lnd_death_double()
    local blind = G.GAME.blind
    blind.chips = to_big(blind.chips) * to_big(G.GAME.lnd_weakened and 10 or 100)
    blind.chip_text = number_format(blind.chips)

    G.E_MANAGER:add_event(Event({
        trigger = "immediate",
        func = function()
            if G.HUD_blind then
                local count = G.HUD_blind:get_UIE_by_ID("HUD_blind_count")
                if count then count:juice_up() end
            end
            blind:juice_up()
            return true
        end
    }))
end

SMODS.Blind {
    key = "death",
    pos = { x = 0, y = 3 },
    atlas = "LnDBlinds",
    atlas_table = 'ANIMATION_ATLAS',
    boss = { min = 16 },
    boss_colour = HEX("FFFFFF"),
    mult = 1000,
    dollars = 5,
    calc_dollar_bonus = function(self, blind)
        return 45, { set = "Blind", key = "bl_lnd_death" }
    end,
    in_pool = function(self)
        return G.GAME and G.GAME.modifiers and G.GAME.modifiers.lnd_liquidation or false
    end,

    set_blind = function(self)
        G.GAME.lnd_weakened = nil
    end,

    defeat = function(self)
        G.GAME.lnd_weakened = nil
    end,

    press_play = function(self)
        G.GAME.blind.lnd_death_pending = true
    end,
}

local update_draw_to_hand_ref = Game.update_draw_to_hand
function Game:update_draw_to_hand(dt)
    local blind = G.GAME and G.GAME.blind
    if blind and blind.lnd_death_pending then
        blind.lnd_death_pending = nil
        lnd_death_double()
    end
    return update_draw_to_hand_ref(self, dt)
end