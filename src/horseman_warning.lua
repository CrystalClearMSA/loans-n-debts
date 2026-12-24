local FIGHT_VOLUME = 0.6
local FIGHT_STATES = nil
local current = 0
local vanilla_prev = 0
local last_dt = 0.016

local function fight_states()
    if FIGHT_STATES then return FIGHT_STATES end
    FIGHT_STATES = {
        [G.STATES.SELECTING_HAND] = true,
        [G.STATES.HAND_PLAYED] = true,
        [G.STATES.DRAW_TO_HAND] = true,
        [G.STATES.PLAY_TAROT] = true,
        [G.STATES.NEW_ROUND] = true,
    }
    return FIGHT_STATES
end

local function organ_target()
    if not (G and G.GAME and G.STAGE == G.STAGES.RUN and G.STATES) then return 0 end
    if not LnD_Horseman.active() then return 0 end
    local level = LnD_Horseman.level()
    if level <= 0 then return 0 end
    if G.STATE == G.STATES.BLIND_SELECT then
        LnD_Horseman.get()
        return level
    end
    if level >= 1 and fight_states()[G.STATE] then
        local blind = G.GAME.blind
        local key = blind and blind.config and blind.config.blind and blind.config.blind.key
        if LnD_Horseman.is_horseman(key) then return FIGHT_VOLUME end
    end
    return 0
end

local patched_organ = nil

local function patch_organ()
    local sounds = G.ARGS and G.ARGS.ambient_sounds
    local organ = sounds and sounds.ambientOrgan1
    if not organ or organ == patched_organ then return end
    patched_organ = organ
    if organ.lnd_patched then return end
    local original = organ.volfunc
    organ.lnd_patched = true
    organ.volfunc = function(prev)
        vanilla_prev = to_number(original(vanilla_prev))
        if current == 0 and not LnD_Horseman.active() then return vanilla_prev end
        local factor = (G.SETTINGS.SOUND.music_volume + 100) / 200
        local goal = organ_target() * factor
        current = current + (goal - current) * math.min(1, 2 * last_dt)
        if current < 0.001 then current = 0 end
        return math.max(vanilla_prev, current)
    end
end

local modulate_sound_ref = modulate_sound
function modulate_sound(dt)
    last_dt = dt
    patch_organ()
    return modulate_sound_ref(dt)
end

local TEXT_FIRST_GAP = 4
local GLOW_BOOST = 2.5
local NAME_SCALE = 1.1
local TEXT_SCALE = 0.6
local TEXT_ALPHA = 0.45
local PROMPT_HIDDEN_Y = -15
local SCREEN_GLOW = false
local HALO_SCALES = { 1.07, 1.16 }
local HALO_ALPHAS = { 0.22, 0.12 }

local COLOURS = {
    bl_lnd_war = { 1, 0.16, 0.16 },
    bl_lnd_famine = { 0.17, 1, 0.35 },
    bl_lnd_conquest = { 1, 0.77, 0 },
    bl_lnd_death = { 1, 1, 1 },
}

local text_box
local text_col
local text_sig
local halo_boxes = {}
local halo_cols = {}
local haze_i, text_i = 0, 0
local last_key, last_mode = nil, "warn"

local function visual_targets()
    if not (G and G.GAME and G.STAGE == G.STAGES.RUN and G.STATES) then return nil end
    if not LnD_Horseman.active() then return nil end
    local gap = LnD_Horseman.gap()
    if not gap or gap > TEXT_FIRST_GAP then return nil end
    if G.STATE == G.STATES.BLIND_SELECT then
        local key = LnD_Horseman.get()
        return key, LnD_Horseman.glow_level(), 1, (gap == 0) and "name" or "warn"
    end
    if gap == 0 and fight_states()[G.STATE] then
        local blind = G.GAME.blind
        local key = blind and blind.config and blind.config.blind and blind.config.blind.key
        if LnD_Horseman.is_horseman(key) then return key, FIGHT_VOLUME, 0, "warn" end
    end
    return nil
end

local function destroy_text()
    if text_box then text_box:remove() text_box = nil end
    for _, box in ipairs(halo_boxes) do box:remove() end
    halo_boxes = {}
    halo_cols = {}
    text_col = nil
    text_sig = nil
end

local function make_box(anchor, strings, scale, col)
    local lines = {}
    for _, str in ipairs(strings) do
        lines[#lines + 1] = { n = G.UIT.R, config = { align = "cm" }, nodes = {
            { n = G.UIT.T, config = { text = str, colour = col, scale = scale, shadow = false } },
        } }
    end
    return UIBox {
        definition = { n = G.UIT.ROOT, config = { align = "cm", padding = 0.05, colour = G.C.CLEAR }, nodes = lines },
        config = { align = "cm", offset = { x = 0, y = 0 }, major = anchor, bond = "Weak" },
    }
end

local function build_text(key, mode)
    destroy_text()
    local anchor = G.HUD and G.HUD:get_UIE_by_ID("row_blind")
    if not anchor then return end
    local base = COLOURS[key] or COLOURS.bl_lnd_death
    local scale = (mode == "name") and NAME_SCALE or TEXT_SCALE
    local strings
    if mode == "name" then
        strings = { string.upper(localize { type = "name_text", set = "Blind", key = key }) }
    else
        strings = { localize("lnd_horseman_warning_1"), localize("lnd_horseman_warning_2") }
    end
    for i = #HALO_SCALES, 1, -1 do
        local col = { base[1], base[2], base[3], 0 }
        halo_cols[i] = col
        halo_boxes[#halo_boxes + 1] = make_box(anchor, strings, scale * HALO_SCALES[i], col)
    end
    text_col = { base[1], base[2], base[3], 0 }
    text_box = make_box(anchor, strings, scale, text_col)
    text_sig = key .. "|" .. mode
end

local function hide_prompt()
    local box = G.blind_prompt_box
    local offset = box and box.alignment and box.alignment.offset
    if offset and offset.y ~= PROMPT_HIDDEN_Y then
        offset.y = PROMPT_HIDDEN_Y
    end
end

local function warning_update(dt)
    if haze_i == 0 and text_i == 0 and not LnD_Horseman.active() then return end
    local key, glow, text, mode = visual_targets()
    local glow_target = key and glow or 0
    local text_target = key and text or 0
    if key then
        last_key = key
        if text > 0 then last_mode = mode end
    end
    local rate = math.min(1, 2 * dt)
    haze_i = haze_i + (glow_target - haze_i) * rate
    text_i = text_i + (text_target - text_i) * rate
    if glow_target == 0 and haze_i < 0.004 then haze_i = 0 end
    if text_target == 0 and text_i < 0.004 then text_i = 0 end
    if text_i == 0 then destroy_text() end
    if not last_key then return end
    if text_i > 0 then
        if text_sig ~= (last_key .. "|" .. last_mode) or not text_box then build_text(last_key, last_mode) end
        if text_col then text_col[4] = TEXT_ALPHA * text_i end
        local pulse = 0.85 + 0.15 * math.sin(G.TIMERS.REAL * 1.6)
        local strength = math.min(1, haze_i) * pulse * text_i
        for i, col in ipairs(halo_cols) do col[4] = HALO_ALPHAS[i] * strength end
    end
    if text_target > 0 then hide_prompt() end
end

SMODS.ScreenShader {
    key = "horseman_vignette",
    path = "horseman_vignette.fs",
    order = 50,
    should_apply = function(self)
        return SCREEN_GLOW and haze_i > 0 and last_key ~= nil
    end,
    send_vars = function(self)
        local c = COLOURS[last_key] or COLOURS.bl_lnd_death
        return { intensity = haze_i * GLOW_BOOST, tint = { c[1], c[2], c[3] } }
    end,
}

local game_update_ref = Game.update
function Game:update(dt)
    game_update_ref(self, dt)
    warning_update(dt)
end
