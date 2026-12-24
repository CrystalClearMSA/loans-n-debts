local HORSEMEN = { "bl_lnd_death", "bl_lnd_conquest", "bl_lnd_war", "bl_lnd_famine" }
local FN_SET = {}

SMODS.Stake {
    key = "liquidation",
    atlas = "LnDStakes",
    pos = { x = 1, y = 0 },
    sticker_atlas = "LnDStakeStickers",
    sticker_pos = { x = 1, y = 0 },
    applied_stakes = { "debts" },
    above_stake = "debts",
    colour = HEX("FFFFFF"),
    unlocked = false,
    modifiers = function()
        G.GAME.win_ante = 16
        G.GAME.modifiers.lnd_liquidation = true
    end,
}

for _, key in ipairs(HORSEMEN) do FN_SET[key] = true end

LnD_Horseman = {}

function LnD_Horseman.active()
    local mods = G.GAME and G.GAME.modifiers
    return (mods and mods.lnd_liquidation) and true or false
end

function LnD_Horseman.is_horseman(key)
    return key and FN_SET[key] or false
end

function LnD_Horseman.target_ante()
    local win = G.GAME.win_ante or 16
    return math.ceil(G.GAME.round_resets.ante / win) * win
end

local ORGAN_LEVELS = { [2] = 0.25, [1] = 0.5, [0] = 1 }
local GLOW_LEVELS = { [3] = 0.2, [2] = 0.4, [1] = 0.65, [0] = 1 }

function LnD_Horseman.gap()
    if not LnD_Horseman.active() then return nil end
    return LnD_Horseman.target_ante() - G.GAME.round_resets.ante
end

function LnD_Horseman.level()
    local gap = LnD_Horseman.gap()
    return gap and ORGAN_LEVELS[gap] or 0
end

function LnD_Horseman.glow_level()
    local gap = LnD_Horseman.gap()
    return gap and GLOW_LEVELS[gap] or 0
end

function LnD_Horseman.get()
    if not LnD_Horseman.active() then return nil end
    local target = LnD_Horseman.target_ante()
    local saved = G.GAME.lnd_horseman
    if not saved or saved.ante ~= target then
        saved = { key = pseudorandom_element(HORSEMEN, pseudoseed("final_notice")), ante = target }
        G.GAME.lnd_horseman = saved
        if saved.key == "bl_lnd_war" and LND_war_roll_combo then
            G.GAME.lnd_war_combo = LND_war_roll_combo()
        else
            G.GAME.lnd_war_combo = nil
        end
    end
    return saved.key
end

local get_new_blind_ref = SMODS.get_new_blind
local get_new_boss_ref = get_new_boss

local function lnd_roll_base(type)
    if get_new_blind_ref then return get_new_blind_ref(type) end
    return get_new_boss_ref()
end

local function lnd_mark_boss_used(key)
    if SMODS.add_boss_to_used_table then
        SMODS.add_boss_to_used_table(key, "boss")
    elseif G.GAME.bosses_used then
        G.GAME.bosses_used[key] = (G.GAME.bosses_used[key] or 0) + 1
    end
end

local function lnd_new_boss(type)
    local mods = G.GAME and G.GAME.modifiers
    if not (mods and mods.lnd_liquidation) then return lnd_roll_base(type) end
    if type and string.lower(type) ~= "boss" then return lnd_roll_base(type) end

    local ante = G.GAME.round_resets.ante
    if ante >= 2 and ante % G.GAME.win_ante == 0 then
        local choice = LnD_Horseman.get()
        lnd_mark_boss_used(choice)
        return choice
    end

    local result = lnd_roll_base(type)
    local tries = 0
    while FN_SET[result] and tries < 20 do
        result = lnd_roll_base(type)
        tries = tries + 1
    end
    return result
end

if get_new_blind_ref then
    SMODS.get_new_blind = lnd_new_boss
end

if get_new_boss_ref then
    function get_new_boss()
        return lnd_new_boss("Boss")
    end
end

local function lnd_fix_boss()
    local mods = G.GAME and G.GAME.modifiers
    if not (mods and mods.lnd_liquidation) then return end
    local round = G.GAME.round_resets
    local choices = round and round.blind_choices
    if not choices then return end
    local ante = round.ante
    local win = G.GAME.win_ante or 16
    if ante >= 2 and ante % win == 0 then
        local key = LnD_Horseman.get()
        if key and choices.Boss ~= key then
            lnd_mark_boss_used(key)
            choices.Boss = key
        end
        return
    end
    local tries = 0
    while FN_SET[choices.Boss] and tries < 20 do
        choices.Boss = lnd_new_boss("Boss")
        tries = tries + 1
    end
end

if reset_blinds then
    local reset_blinds_ref = reset_blinds
    function reset_blinds(...)
        local ret = reset_blinds_ref(...)
        lnd_fix_boss()
        return ret
    end
end

local lnd_fix_start_run_ref = Game.start_run
function Game:start_run(args)
    local ret = lnd_fix_start_run_ref(self, args)
    lnd_fix_boss()
    return ret
end

local function fn_active()
    local mods = G.GAME and G.GAME.modifiers
    return mods and mods.lnd_liquidation
end

local function fn_blind_is_locked(blind)
    if not fn_active() then return false end
    local key = blind and blind.config and blind.config.blind and blind.config.blind.key
    return key and FN_SET[key] or false
end

local function fn_next_boss_is_locked()
    if not fn_active() then return false end
    local choices = G.GAME.round_resets and G.GAME.round_resets.blind_choices
    local key = choices and choices.Boss
    return key and FN_SET[key] or false
end

local function fn_next_boss_is_war()
    if not fn_active() then return false end
    local choices = G.GAME.round_resets and G.GAME.round_resets.blind_choices
    return choices and choices.Boss == "bl_lnd_war" or false
end

local blind_disable_ref = Blind.disable
function Blind:disable()
    if fn_blind_is_locked(self) then
        if not G.GAME.lnd_weakened then
            G.GAME.lnd_weakened = true
            local key = self.config and self.config.blind and self.config.blind.key
            if key == "bl_lnd_war" and LND_war_weaken then LND_war_weaken() end
        end
        return
    end
    return blind_disable_ref(self)
end

local reroll_boss_ref = G.FUNCS.reroll_boss
G.FUNCS.reroll_boss = function(e)
    if fn_next_boss_is_locked() then
        if fn_next_boss_is_war() and not G.from_boss_tag and LND_war_roll_combo then
            if LND_close_war_box then LND_close_war_box() end
            G.GAME.lnd_war_combo = LND_war_roll_combo()
            return reroll_boss_ref(e)
        end
        G.from_boss_tag = false
        return
    end
    return reroll_boss_ref(e)
end

local reroll_boss_button_ref = G.FUNCS.reroll_boss_button
G.FUNCS.reroll_boss_button = function(e)
    reroll_boss_button_ref(e)
    if fn_next_boss_is_locked() and not fn_next_boss_is_war() then
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    end
end