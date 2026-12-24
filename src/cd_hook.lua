SMODS.lnd_cd = SMODS.lnd_cd or {}
local LND = SMODS.lnd_cd

if SMODS.current_mod then
    local of = SMODS.current_mod.optional_features
    if type(of) == "table" then
        of.quantum_enhancements = true
    elseif of == nil then
        SMODS.current_mod.optional_features = { quantum_enhancements = true }
    end
end

if SMODS.current_mod then
    SMODS.current_mod.set_ability_reset_keys = function()
        return { "lnd_back_enh", "lnd_enh_oldest", "lnd_double_enh" }
    end
end

local BACK_SEAL_Y = 0.25

local DOUBLE_ENH = {
    m_steel = "lnd_double_steel",
    m_gold  = "lnd_double_gold",
    m_wild  = "lnd_double_wild",
    m_bonus = "lnd_double_bonus",
    m_lucky = "lnd_double_lucky",
    m_mult  = "lnd_double_mult",
    m_glass = "lnd_double_glass",
    m_stone = "lnd_double_stone",
}
local DOUBLE_SEAL = {
    Gold   = "lnd_double_gold_seal",
    Red    = "lnd_double_red_seal",
    Purple = "lnd_double_purple_seal",
    Blue   = "lnd_double_blue_seal",
}

local DOUBLE_SPRITE = {
    m_bonus = { x = 0, y = 0 },
    m_lucky = { x = 1, y = 0 },
    m_wild  = { x = 2, y = 0 },
    m_glass = { x = 3, y = 0 },
    m_steel = { x = 4, y = 0 },
    m_stone = { x = 5, y = 0 },
    m_gold  = { x = 6, y = 0 },
    m_mult  = { x = 0, y = 1 },
}

local DOUBLE_SEAL_SPRITE = {
    Gold   = { x = 0, y = 0 },
    Purple = { x = 1, y = 0 },
    Red    = { x = 2, y = 0 },
    Blue   = { x = 3, y = 0 },
}

local SPLIT_INDEX = {
    m_bonus = 0,
    m_mult  = 1,
    m_wild  = 2,
    m_lucky = 3,
    m_glass = 4,
    m_steel = 5,
    m_stone = 6,
    m_gold  = 7,
}

local DOUBLE_STEEL_STEP  = 0.1
local DOUBLE_BONUS_CHIPS = 5
local DOUBLE_MULT_PERMA  = 4
local DOUBLE_PURPLE_ODDS = 3
local DOUBLE_BLUE_LEVELS = 3

local GLASS_DOUBLE_XMULT    = 3
local GLASS_DOUBLE_BREAK_ON = 2
local GOLD_DOUBLE_INTEREST  = 0.5

local function has_loc(key)
    local O = G.localization and G.localization.descriptions
        and G.localization.descriptions.Other
    return O ~= nil and key ~= nil and O[key] ~= nil
end

local frame_id = 0
local active_frame, active_val = -1, false

local copying = false
local function cd_active()
    if copying then return false end
    if active_frame == frame_id then return active_val end
    active_frame = frame_id
    local v = false
    local cards = G.jokers and G.jokers.cards
    if cards then
        for i = 1, #cards do
            local j = cards[i]
            if not j.debuff and j.config.center.key == "j_lnd_cd" then v = true; break end
        end
    end
    active_val = v
    return v
end

LND.discover = function(key)
    local mod = SMODS.Mods and SMODS.Mods.loansndebts
    local cfg = mod and mod.config
    if not (key and cfg) then return end
    cfg.doubles_found = cfg.doubles_found or {}
    if cfg.doubles_found[key] then return end
    cfg.doubles_found[key] = true
    if SMODS.save_mod_config then pcall(SMODS.save_mod_config, mod) end
end

LND.is_primary = function(card)
    local cards = G.jokers and G.jokers.cards
    if not cards then return true end
    for i = 1, #cards do
        local j = cards[i]
        if not j.debuff and j.config.center.key == "j_lnd_cd" then return j == card end
    end
    return true
end

local function is_enh_center(center)
    return center and center.set == "Enhanced" and center.key ~= "c_base"
end

LND.is_enh_center = is_enh_center

local function front_enh_key(card)
    local c = card.config and card.config.center
    return is_enh_center(c) and c.key or nil
end

local function is_double_enh(card)
    local ab = card.ability
    local key = ab and ab.lnd_double_enh
    return key and key == front_enh_key(card) and DOUBLE_ENH[key] and true or false
end

local function is_double_seal(card)
    local ab = card.ability
    local key = ab and ab.lnd_double_seal
    return key and key == card.seal and DOUBLE_SEAL[key] and true or false
end

local EXCLUSIVE_DOUBLES = true
local SAME_NAME_PAIRS = { m_gold = "Gold" }

local function doubles_conflict(enh_key, seal_key)
    if not (enh_key and seal_key) then return false end
    if EXCLUSIVE_DOUBLES then return true end
    return SAME_NAME_PAIRS[enh_key] == seal_key
end

local function apply_double_stats(card, key)
    local a = card.ability
    if key == "m_glass" then
        a.x_mult = GLASS_DOUBLE_XMULT
        if a.Xmult ~= nil then a.Xmult = GLASS_DOUBLE_XMULT end
        a.extra = GLASS_DOUBLE_BREAK_ON
    end
end

LND.double_enh = DOUBLE_ENH
LND.double_seal = DOUBLE_SEAL
LND.apply_double_stats = apply_double_stats

local function stack_feedback(card, silent)
    if silent then return end
    G.E_MANAGER:add_event(Event({
        trigger = "after", delay = 0.3,
        func = function()
            card:juice_up(0.3, 0.3)
            play_sound("gold_seal", 1.2, 0.4)
            return true
        end
    }))
end

local function merge_effects(a, b)
    if not a then return b end
    if not b then return a end
    if a.repetitions or b.repetitions then
        local out = a.repetitions and a or b
        out.repetitions = (a.repetitions or 0) + (b.repetitions or 0)
        return out
    end
    local tail = a
    while type(tail.extra) == "table" do tail = tail.extra end
    if tail.extra == nil then tail.extra = b end
    return a
end

local function with_back_seal(card, fn)
    local ab = card.ability
    local front_seal, front_cfg = card.seal, ab.seal
    card.seal = ab.lnd_back_seal
    ab.seal = ab.lnd_back_seal_ab
    local ok, ret = pcall(fn)
    ab.lnd_back_seal_ab = ab.seal
    card.seal = front_seal
    ab.seal = front_cfg
    if not ok then error(ret) end
    return ret
end


local function log_once(tag, err)
    SMODS.lnd_logged = SMODS.lnd_logged or {}
    if SMODS.lnd_logged[tag] then return end
    SMODS.lnd_logged[tag] = true
    sendWarnMessage("lnd cd: " .. tag .. " failed: " .. tostring(err), "lnd")
end

local function roll(card, seed, odds)
    if SMODS.pseudorandom_probability then
        return SMODS.pseudorandom_probability(card, seed, 1, odds)
    end
    return pseudorandom(seed) < ((G.GAME.probabilities and G.GAME.probabilities.normal) or 1) / odds
end

local function prob_vars(card, odds, seed)
    local ok, n, d = pcall(function()
        if SMODS.get_probability_vars then return SMODS.get_probability_vars(card, 1, odds, seed) end
        return (G.GAME.probabilities.normal or 1), odds
    end)
    if ok and n then return n, d or odds end
    return 1, odds
end

local function money_now()
    local d = ((G.GAME and G.GAME.dollars) or 0) + ((G.GAME and G.GAME.dollar_buffer) or 0)
    if to_big then
        if to_big(d) <= to_big(0) then return 0 end
    elseif d <= 0 then
        return 0
    end
    return d
end

local function round2(x) return math.floor((x or 0) * 100 + 0.5) / 100 end

local function has_enh_fast(c, key)
    local center = c.config and c.config.center
    if center and center.key == key then return true end
    local ab = c.ability
    return (ab and ab.lnd_back_enh == key) or false
end

local count_cache, count_frame = {}, -1
local function count_deck(key)
    if count_frame ~= frame_id then count_cache, count_frame = {}, frame_id end
    local n = count_cache[key]
    if n then return n end
    n = 0
    local pc = G.playing_cards
    if pc then
        for i = 1, #pc do
            if has_enh_fast(pc[i], key) then n = n + 1 end
        end
    end
    count_cache[key] = n
    return n
end

local function tungsten_x()
    return round2(1.5 + DOUBLE_STEEL_STEP * count_deck("m_steel"))
end

local BLESSED = setmetatable({}, { __mode = "k" })

local function create_consumable(set, message, colour, card)
    if not (G.consumeables
        and #G.consumeables.cards + (G.GAME.consumeable_buffer or 0) < G.consumeables.config.card_limit) then
        return
    end
    G.GAME.consumeable_buffer = (G.GAME.consumeable_buffer or 0) + 1
    G.E_MANAGER:add_event(Event({ trigger = "before", delay = 0.0, func = function()
        SMODS.add_card({ set = set, area = G.consumeables, key_append = "lnd_dl" })
        G.GAME.consumeable_buffer = 0
        return true
    end }))
    return { message = localize(message), colour = colour, card = card }
end

LND.is_every_rank = function(card)
    return is_double_enh(card) and card.ability.lnd_double_enh == "m_wild"
end

local DOUBLE_ENH_CALC = {}
LND.on_before = function(joker, ctx) end

LND.on_initial = function(joker, ctx)
    local money = money_now()
    if not ((to_big and to_big(money) > to_big(0)) or (not to_big and money > 0)) then return end
    for _, c in ipairs(ctx.full_hand or {}) do
        if not c.debuff and is_double_seal(c) and c.seal == "Gold" then
            SMODS.calculate_effect({ mult = money }, c)
        end
    end
end

LND.on_individual = function(joker, ctx) end

DOUBLE_ENH_CALC.m_bonus = function(card, ctx)
    if ctx.cardarea ~= G.play then return end
    local n = count_deck("m_bonus")
    if n <= 0 then return end
    return { chips = DOUBLE_BONUS_CHIPS * n, card = card }
end

DOUBLE_ENH_CALC.m_lucky = function(card, ctx)
    if ctx.cardarea ~= G.play then return end
    local state = BLESSED[card]
    local all = state and state.active
    local eff
    if all or roll(card, "lnd_dl_xmult", 20) then
        eff = merge_effects(eff, { x_mult = 2, card = card })
    end
    if all or roll(card, "lnd_dl_spectral", 40) then
        eff = merge_effects(eff, create_consumable("Spectral", "k_plus_spectral", G.C.SECONDARY_SET.Spectral, card))
    end
    if all or roll(card, "lnd_dl_tarot", 25) then
        eff = merge_effects(eff, create_consumable("Tarot", "k_plus_tarot", G.C.SECONDARY_SET.Tarot, card))
    end
    return eff
end

local function blessed_repetition(card, ctx)
    if ctx.cardarea ~= G.play then return end
    local state = BLESSED[card]
    if (state and state.active) or roll(card, "lnd_dl_rep", 50) then
        return { repetitions = 1, message = localize("k_again_ex"), card = card }
    end
end

DOUBLE_ENH_CALC.m_mult = function(card, ctx)
    if ctx.cardarea ~= G.play then return end
    card.ability.perma_mult = (card.ability.perma_mult or 0) + DOUBLE_MULT_PERMA
    return { message = localize("k_upgrade_ex"), colour = G.C.MULT, card = card }
end

local STONE_IDS = { 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2 }
local STONE_SUITS = { "Spades", "Hearts", "Clubs", "Diamonds" }
local ID_TO_VALUE = { [14] = "Ace", [13] = "King", [12] = "Queen", [11] = "Jack" }

local function spoof_card(card, id, suit, fn)
    local base = card.base
    local sb = base and { suit = base.suit, value = base.value, id = base.id }
    local sg, sf, ss = rawget(card, "get_id"), rawget(card, "is_face"), rawget(card, "is_suit")
    card.get_id = function() return id end
    card.is_face = function() return id >= 11 and id <= 13 end
    card.is_suit = function(_, s) return s == suit end
    if base then base.suit, base.value, base.id = suit, ID_TO_VALUE[id] or tostring(id), id end
    local ok, ret = pcall(fn)
    card.get_id, card.is_face, card.is_suit = sg, sf, ss
    if base then base.suit, base.value, base.id = sb.suit, sb.value, sb.id end
    if not ok then error(ret) end
    return ret
end

local function with_forced_odds(fn)
    local orig = SMODS.pseudorandom_probability
    if orig then SMODS.pseudorandom_probability = function() return true end end
    local ok, ret = pcall(fn)
    if orig then SMODS.pseudorandom_probability = orig end
    if not ok then error(ret) end
    return ret
end

local function force_joker_effect(j, card, ctx)
    local function call(extra)
        local jctx = {
            full_hand = ctx.full_hand, scoring_hand = ctx.scoring_hand,
            scoring_name = ctx.scoring_name, poker_hands = ctx.poker_hands,
            blueprint = 1, blueprint_card = card,
        }
        for k, v in pairs(extra) do jctx[k] = v end
        local ok, eff = pcall(j.calculate_joker, j, jctx)
        if ok and type(eff) == "table" and next(eff) then return eff end
    end
    return with_forced_odds(function()
        local eff = call({ cardarea = G.jokers, joker_main = true })
        if eff then return eff end
        for _, suit in ipairs(STONE_SUITS) do
            for _, id in ipairs(STONE_IDS) do
                eff = spoof_card(card, id, suit, function()
                    return call({ cardarea = G.play, individual = true, other_card = card })
                end)
                if eff then return eff end
            end
        end
        local hand = ctx.scoring_hand or { card }
        local ph = setmetatable({}, { __index = function() return { hand } end })
        for name in pairs(G.GAME.hands or {}) do
            eff = call({ cardarea = G.jokers, joker_main = true, scoring_name = name, poker_hands = ph })
            if eff then return eff end
        end
    end)
end

local function force_retrigger(j, card, ctx)
    local function call()
        local jctx = {
            full_hand = ctx.full_hand, scoring_hand = ctx.scoring_hand,
            scoring_name = ctx.scoring_name, poker_hands = ctx.poker_hands,
            cardarea = G.play, repetition = true, other_card = card,
            blueprint = 1, blueprint_card = card,
        }
        local ok, eff = pcall(j.calculate_joker, j, jctx)
        if ok and type(eff) == "table" and (tonumber(eff.repetitions) or 0) > 0 then
            return eff.repetitions
        end
    end
    return with_forced_odds(function()
        local reps = call()
        if reps then return reps end
        for _, suit in ipairs(STONE_SUITS) do
            for _, id in ipairs(STONE_IDS) do
                reps = spoof_card(card, id, suit, call)
                if reps then return reps end
            end
        end
    end)
end

local function stone_pool(card)
    local pool = {}
    for _, j in ipairs(G.jokers.cards) do
        if not j.debuff and j ~= card and j.config.center.blueprint_compat then pool[#pool + 1] = j end
    end
    return pool
end

DOUBLE_ENH_CALC.m_stone = function(card, ctx)
    if ctx.cardarea ~= G.play then return end
    if not (G.jokers and roll(card, "lnd_dstone", 10)) then return end
    local pool = stone_pool(card)
    if #pool == 0 then return end
    local j = pseudorandom_element(pool, pseudoseed("lnd_dstone_pick"))
    local eff = force_joker_effect(j, card, ctx)
    if eff then
        eff.card = card
        return eff
    end
end

local function stone_repetition(card, ctx)
    if ctx.cardarea ~= G.play or not G.jokers then return end
    if not roll(card, "lnd_dstone_rep", 10) then return end
    local pool = stone_pool(card)
    if #pool == 0 then return end
    local j = pseudorandom_element(pool, pseudoseed("lnd_dstone_rpick"))
    local reps = force_retrigger(j, card, ctx)
    if reps then
        return { repetitions = reps, message = localize("k_again_ex"), card = card }
    end
end

local function double_enh_effect(card, ctx)
    if not is_double_enh(card) then return end
    local key = card.ability.lnd_double_enh
    if ctx.repetition then
        if key == "m_stone" then return stone_repetition(card, ctx) end
        if key == "m_lucky" then return blessed_repetition(card, ctx) end
        return
    end
    local fn = DOUBLE_ENH_CALC[key]
    if fn then return fn(card, ctx) end
end

local function blue_via_calculate()
    local s = G.P_SEALS and G.P_SEALS.Blue
    return s ~= nil and type(s.calculate) == "function"
end

local function double_blue_upgrade(card)
    local hand = G.GAME and G.GAME.last_hand_played
    if not (hand and G.GAME.hands and G.GAME.hands[hand]) then return false end
    level_up_hand(card, hand, true, DOUBLE_BLUE_LEVELS)
    card_eval_status_text(card, "extra", nil, nil, nil,
        { message = localize("k_level_up_ex"), colour = G.C.SECONDARY_SET.Planet })
    return true
end

local function double_seal_effect(card, ctx)
    local seal = card.seal
    if seal == "Red" then
        if ctx.repetition then return nil, true end
    elseif seal == "Purple" then
        if ctx.discard and (ctx.other_card == nil or ctx.other_card == card)
            and G.consumeables
            and #G.consumeables.cards + (G.GAME.consumeable_buffer or 0) < G.consumeables.config.card_limit
            and roll(card, "lnd_dpurple", DOUBLE_PURPLE_ODDS) then
            G.GAME.consumeable_buffer = (G.GAME.consumeable_buffer or 0) + 1
            G.E_MANAGER:add_event(Event({ trigger = "before", delay = 0.0, func = function()
                SMODS.add_card({ set = "Spectral", area = G.consumeables, key_append = "lnd_dp" })
                G.GAME.consumeable_buffer = 0
                return true
            end }))
            return { message = localize("k_plus_spectral"), colour = G.C.SECONDARY_SET.Spectral, card = card }, true
        end
    elseif seal == "Blue" then
        if blue_via_calculate() and ctx.playing_card_end_of_round and card.area == G.hand then
            ctx.lnd_db_seen = ctx.lnd_db_seen or {}
            if ctx.lnd_db_seen[card] then return nil, true end
            ctx.lnd_db_seen[card] = true
            if double_blue_upgrade(card) then return {}, true end
            return nil, true
        end
    end
end

local function double_vars(card, key)
    local ab = card.ability
    if key == "lnd_double_steel" then
        return { tungsten_x() }
    elseif key == "lnd_double_bonus" then
        return { DOUBLE_BONUS_CHIPS * count_deck("m_bonus") }
    elseif key == "lnd_double_lucky" then
        local v = {}
        for _, odds in ipairs({ 20, 25, 40, 50, 100 }) do
            local n, d = prob_vars(card, odds, "lnd_dl")
            table.insert(v, n)
            table.insert(v, d)
        end
        return v
    elseif key == "lnd_double_mult" then
        return { DOUBLE_MULT_PERMA }
    elseif key == "lnd_double_stone" then
        local n, d = prob_vars(card, 10, "lnd_dstone")
        return { n, d }
    elseif key == "lnd_double_purple_seal" then
        local n, d = prob_vars(card, DOUBLE_PURPLE_ODDS, "lnd_dpurple")
        return { n, d }
    elseif key == "lnd_double_gold_seal" then
        return { (G.GAME and money_now()) or 0 }
    end
end

local function add_double_tooltip(card, key, ret)
    if not has_loc(key) then return end
    local ok, vars = pcall(double_vars, card, key)
    if not ok then vars = nil end
    generate_card_ui({ set = "Other", key = key, vars = vars }, ret, vars)
end

SMODS.lnd_orig = SMODS.lnd_orig or {}
for name, fn in pairs({
    set_ability    = Card.set_ability,
    set_seal       = Card.set_seal,
    calculate_seal = Card.calculate_seal,
    get_p_dollars  = Card.get_p_dollars,
    draw           = Card.draw,
    calculate_enhancement = Card.calculate_enhancement,
}) do
    SMODS.lnd_orig[name] = SMODS.lnd_orig[name] or fn
end
local ORIG = SMODS.lnd_orig

local SEAL_KEYS = { "lnd_back_seal", "lnd_back_seal_ab", "lnd_seal_oldest", "lnd_double_seal" }
local function orig_set_ability_keep_seals(self, center, initial, delay_sprites)
    local ab = self.ability
    if initial or not ab or not self.seal then
        return ORIG.set_ability(self, center, initial, delay_sprites)
    end
    local keep
    for i = 1, #SEAL_KEYS do
        local v = ab[SEAL_KEYS[i]]
        if v ~= nil then keep = keep or {}; keep[SEAL_KEYS[i]] = v end
    end
    local r = ORIG.set_ability(self, center, initial, delay_sprites)
    if keep and self.ability then
        for k, v in pairs(keep) do self.ability[k] = v end
    end
    return r
end

function Card:set_ability(center, initial, delay_sprites)
    if type(center) == "string" then center = G.P_CENTERS[center] end
    local ab = self.ability

    local function raw()
        local saved = {}
        if ab then
            for k, v in pairs(ab) do
                if type(k) == "string" and k:sub(1, 4) == "lnd_" then saved[k] = v end
            end
        end
        ORIG.set_ability(self, center, initial, delay_sprites)
        return saved
    end

    if initial or not ab or not center or not cd_active()
        or not is_enh_center(center)
        or (ab.set ~= "Default" and ab.set ~= "Enhanced") then
        return orig_set_ability_keep_seals(self, center, initial, delay_sprites)
    end

    local front = front_enh_key(self)
    if not front then
        return orig_set_ability_keep_seals(self, center, initial, delay_sprites)
    end

    local back, incoming = ab.lnd_back_enh, center.key

    if DOUBLE_ENH[incoming] and (incoming == front or incoming == back) then
        if ab.lnd_double_enh == incoming and incoming == front then return end
        if is_double_seal(self) and doubles_conflict(incoming, self.seal) then return end
        local a = ab
        if incoming ~= front then
            local saved = raw()
            for k, v in pairs(saved) do self.ability[k] = v end
            a = self.ability
        end
        a.lnd_back_enh, a.lnd_enh_oldest = nil, nil
        a.lnd_double_enh = incoming
        LND.discover(DOUBLE_ENH[incoming])
        apply_double_stats(self, incoming)
        return
    end

    if incoming == front or incoming == back then return end

    if not back then
        ab.lnd_back_enh = incoming
        ab.lnd_enh_oldest = "front"
        return
    end

    if ab.lnd_enh_oldest == "back" then
        ab.lnd_back_enh = incoming
        ab.lnd_enh_oldest = "front"
        return
    end

    local saved = raw()
    for k, v in pairs(saved) do self.ability[k] = v end
    self.ability.lnd_back_enh = back
    self.ability.lnd_enh_oldest = "back"
end

function Card:set_seal(seal, silent, immediate, ...)
    local ab = self.ability

    if ab and not seal then
        ab.lnd_back_seal, ab.lnd_back_seal_ab, ab.lnd_seal_oldest = nil, nil, nil
        ab.lnd_double_seal = nil
    end

    if ab and seal and G.P_SEALS[seal] and self.seal and not silent and not cd_active() then
        ab.lnd_back_seal, ab.lnd_back_seal_ab, ab.lnd_seal_oldest = nil, nil, nil
        ab.lnd_double_seal = nil
    end

    if not (ab and seal and G.P_SEALS[seal] and self.seal and cd_active()) then
        return ORIG.set_seal(self, seal, silent, immediate, ...)
    end

    local back = ab.lnd_back_seal

    if DOUBLE_SEAL[seal] and (seal == self.seal or seal == back) then
        if ab.lnd_double_seal == seal and seal == self.seal then return end
        if is_double_enh(self) and doubles_conflict(ab.lnd_double_enh, seal) then return end
        if seal ~= self.seal then ORIG.set_seal(self, seal, silent, immediate, ...) end
        local a = self.ability
        a.lnd_back_seal, a.lnd_back_seal_ab, a.lnd_seal_oldest = nil, nil, nil
        a.lnd_double_seal = seal
        LND.discover(DOUBLE_SEAL[seal])
        stack_feedback(self, silent)
        return
    end

    if seal == self.seal or seal == back then return end
    local cfg = copy_table(G.P_SEALS[seal].config or {})

    if not back then
        ab.lnd_back_seal, ab.lnd_back_seal_ab, ab.lnd_seal_oldest = seal, cfg, "front"
        stack_feedback(self, silent)
        return
    end

    if ab.lnd_seal_oldest == "back" then
        ab.lnd_back_seal, ab.lnd_back_seal_ab, ab.lnd_seal_oldest = seal, cfg, "front"
        stack_feedback(self, silent)
        return
    end

    ORIG.set_seal(self, seal, silent, immediate, ...)
    ab.lnd_seal_oldest = "back"
end

SMODS.lnd_orig.copy_card = SMODS.lnd_orig.copy_card or copy_card
function copy_card(other, new_card, ...)
    if not new_card then return SMODS.lnd_orig.copy_card(other, new_card, ...) end
    local ab = new_card.ability
    if ab then
        ab.lnd_back_enh, ab.lnd_enh_oldest, ab.lnd_double_enh = nil, nil, nil
        for i = 1, #SEAL_KEYS do ab[SEAL_KEYS[i]] = nil end
    end
    local was = copying
    copying = true
    local ok, res = pcall(SMODS.lnd_orig.copy_card, other, new_card, ...)
    copying = was
    if not ok then error(res) end
    return res
end

local function calc_seal_base(self, context, ...)
    local ab = self.ability
    if self.debuff or not (ab and ab.lnd_back_seal and ab.lnd_back_seal ~= self.seal and self.seal) then
        return ORIG.calculate_seal(self, context, ...)
    end

    local args = { ... }
    local function run(which)
        if which == "front" then
            return ORIG.calculate_seal(self, context, unpack(args))
        end
        return with_back_seal(self, function()
            return ORIG.calculate_seal(self, context, unpack(args))
        end)
    end

    local front, back = self.seal, ab.lnd_back_seal
    local runs = { "front", "back" }

    local function doubles(seal) return seal == "Purple" end
    if front == "Red" and doubles(back) then
        runs[#runs + 1] = "back"
    elseif back == "Red" and doubles(front) then
        runs[#runs + 1] = "front"
    end

    local eff
    for _, which in ipairs(runs) do
        eff = merge_effects(eff, run(which))
    end
    return eff
end

function Card:calculate_seal(context, ...)
    local ab = self.ability
    if ab and ab.lnd_double_seal and type(context) == "table" and not self.debuff
        and is_double_seal(self) then
        local ok, eff, skip = pcall(double_seal_effect, self, context)
        if not ok then
            log_once("double seal", eff)
            eff, skip = nil, nil
        end
        if skip then return eff end
        return merge_effects(calc_seal_base(self, context, ...), eff)
    end
    return calc_seal_base(self, context, ...)
end

if ORIG.calculate_enhancement then
    function Card:calculate_enhancement(context, ...)
        local sab = self.ability
        if sab and sab.lnd_double_enh == "m_steel" and not self.debuff and is_double_enh(self) then
            sab.h_x_mult = tungsten_x()
        end
        local ret, extra_ret = ORIG.calculate_enhancement(self, context, ...)
        if type(context) ~= "table" or self.debuff
            or not (context.main_scoring or (context.repetition and context.cardarea == G.play)) then
            return ret, extra_ret
        end
        local ab = self.ability
        if not (ab and ab.lnd_double_enh) then
            return ret, extra_ret
        end
        local ok, eff = pcall(double_enh_effect, self, context)
        if not ok then
            log_once("double enhancement", eff)
            return ret, extra_ret
        end
        if eff then ret = merge_effects(ret, eff) end
        return ret, extra_ret
    end
end

function Card:get_p_dollars(...)
    local ret = ORIG.get_p_dollars(self, ...)
    local ab = self.ability
    if self.debuff or not (ab and ab.lnd_back_seal == "Gold" and self.seal ~= "Gold" and self.seal) then
        return ret
    end
    G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + 3
    G.E_MANAGER:add_event(Event({ func = function()
        G.GAME.dollar_buffer = 0
        return true
    end }))
    return (tonumber(ret) or 0) + 3
end

SMODS.lnd_orig.eor = SMODS.lnd_orig.eor or Card.get_end_of_round_effect
if SMODS.lnd_orig.eor then
    function Card:get_end_of_round_effect(context, ...)
        local ret
        if (not blue_via_calculate()) and not self.debuff
            and is_double_seal(self) and self.seal == "Blue" then
            local saved_seal = self.seal
            self.seal = nil
            local ok, res = pcall(SMODS.lnd_orig.eor, self, context, ...)
            self.seal = saved_seal  
            if not ok then error(res) end
            ret = res
            if double_blue_upgrade(self) then
                ret = type(ret) == "table" and ret or {}
                ret.effect = true
            end
        else
            ret = SMODS.lnd_orig.eor(self, context, ...)
        end
        local ab = self.ability
        if self.debuff or not (ab and ab.lnd_back_seal and ab.lnd_back_seal ~= self.seal and self.seal) then
            return ret
        end

        local front, back = self.seal, ab.lnd_back_seal
        local blues = (front == "Blue" and 1 or 0) + (back == "Blue" and 1 or 0)
        if blues == 0 then return ret end

        local extra_runs = blues - (front == "Blue" and 1 or 0)
        for _ = 1, extra_runs do
            local saved_seal, saved_cfg, saved_h = self.seal, ab.seal, ab.h_dollars
            self.seal = "Blue"
            ab.seal = copy_table(G.P_SEALS.Blue and G.P_SEALS.Blue.config or {})
            ab.h_dollars = 0
            local ok, res = pcall(SMODS.lnd_orig.eor, self, context, ...)
            self.seal, ab.seal, ab.h_dollars = saved_seal, saved_cfg, saved_h
            if not ok then error(res) end
            if type(res) == "table" and next(res) then
                ret = type(ret) == "table" and ret or {}
                ret.effect = true
            end
        end
        return ret
    end
end


local function recalc_interest_cap()
    if not (G.GAME and G.GAME.interest_cap and G.playing_cards) then return end
    local n = 0
    local pc = G.playing_cards
    for i = 1, #pc do
        local ab = pc[i].ability
        if ab and ab.lnd_double_enh == "m_gold" and is_double_enh(pc[i]) then n = n + 1 end
    end
    local want = n * GOLD_DOUBLE_INTEREST * 5
    local have = G.GAME.lnd_interest_applied or 0
    if want ~= have then
        G.GAME.interest_cap = G.GAME.interest_cap - have + want
        G.GAME.lnd_interest_applied = want
    end
end

SMODS.lnd_orig.game_update = SMODS.lnd_orig.game_update or Game.update
local interest_timer = 0
function Game:update(dt, ...)
    frame_id = frame_id + 1
    SMODS.lnd_orig.game_update(self, dt, ...)
    interest_timer = interest_timer + (tonumber(dt) or 0)
    if interest_timer >= 0.5 then
        interest_timer = 0
        pcall(recalc_interest_cap)
    end
end

local VANILLA_ENH_VARS = {
    m_bonus = function(_, cfg) return { cfg.bonus } end,
    m_mult = function(_, cfg) return { cfg.mult } end,
    m_wild = function() return {} end,
    m_glass = function(card, cfg)
        local n, d = SMODS.get_probability_vars(card, 1, cfg.extra, "glass")
        return { cfg.Xmult, n, d }
    end,
    m_steel = function(_, cfg) return { cfg.h_x_mult } end,
    m_stone = function(_, cfg) return { cfg.bonus } end,
    m_gold = function(_, cfg) return { cfg.h_dollars } end,
    m_lucky = function(card, cfg)
        local n1, d1 = SMODS.get_probability_vars(card, 1, 5, "lucky_mult")
        local n2, d2 = SMODS.get_probability_vars(card, 1, 15, "lucky_money")
        return { n1, cfg.mult, d1, cfg.p_dollars, d2, n2 }
    end,
}

local function add_enh_box(card, key, ret)
    local center = G.P_CENTERS[key]
    local box, queue = {}, {}
    local vars_fn = VANILLA_ENH_VARS[key]
    if vars_fn then
        localize({ type = "descriptions", set = "Enhanced", key = key, nodes = box, vars = vars_fn(card, center.config) })
        if key == "m_bonus" and #box == 0 then
            localize({ type = "other", key = "card_extra_chips", nodes = box, vars = { center.config.bonus } })
        end
        box.name = localize({ type = "name_text", set = "Enhanced", key = key })
        if SMODS.info_queue_desc_from_rows then
            local title = {}
            localize({ type = "name", set = "Enhanced", key = key, nodes = title, fixed_scale = 0.63, no_pop_in = true,
                no_shadow = true, y_offset = 0, no_spacing = true, no_bump = true })
            box.name_styled = SMODS.info_queue_desc_from_rows(title, true)
            box.name_styled.config.align = "cm"
        end
        ret.info[#ret.info + 1] = box
    elseif type(center.generate_ui) == "function" then
        ret.info[#ret.info + 1] = box
        center:generate_ui(queue, nil, box, {}, ret)
        for _, v in ipairs(queue) do
            generate_card_ui(v, ret)
        end
    else
        generate_card_ui(center, ret)
    end
end

local function add_back_seal_box(card, ret)
    local ab = card.ability
    local front, back = card.seal, ab.lnd_back_seal
    if not (front and back and back ~= front) or is_double_seal(card) then return end
    local center = G.P_SEALS[back]
    if not (center and type(center.generate_ui) == "function") then return end
    local box, queue = {}, {}
    with_back_seal(card, function() center:generate_ui(queue, card, box, {}, ret) end)
    local front_name = localize({ type = "name_text", set = "Other", key = front:lower() .. "_seal" })
    local at = #ret.info + 1
    for i, v in ipairs(ret.info) do
        if v.name == front_name then
            at = ab.lnd_seal_oldest == "back" and i or i + 1
            break
        end
    end
    table.insert(ret.info, at, box)
    for _, v in ipairs(queue) do
        generate_card_ui(v, ret)
    end
end

local function split_back_key(card)
    local back = card.ability.lnd_back_enh
    local front = front_enh_key(card)
    if front and back and back ~= front and is_enh_center(G.P_CENTERS[back]) and not is_double_enh(card) then
        return back, front
    end
end

SMODS.lnd_orig.chip_mult = SMODS.lnd_orig.chip_mult or Card.get_chip_mult
function Card:get_chip_mult(...)
    if self.area == G.play and not self.debuff and is_double_enh(self)
        and self.ability.lnd_double_enh == "m_lucky" then
        local token = tostring(G.GAME.round) .. ":" .. tostring(G.GAME.hands_played)
        local state = BLESSED[self]
        if not state or state.token ~= token then
            state = { token = token, passes = 0, hit = roll(self, "lnd_dl_all", 100) }
            BLESSED[self] = state
        end
        state.passes = state.passes + 1
        state.active = state.hit and state.passes == 1
    elseif BLESSED[self] then
        BLESSED[self].active = false
    end
    return SMODS.lnd_orig.chip_mult(self, ...)
end

if SMODS.pseudorandom_probability then
    SMODS.lnd_orig.probability = SMODS.lnd_orig.probability or SMODS.pseudorandom_probability
    function SMODS.pseudorandom_probability(obj, seed, ...)
        local state = obj and BLESSED[obj]
        if state and state.active and (seed == "lucky_mult" or seed == "lucky_money") then
            return true
        end
        return SMODS.lnd_orig.probability(obj, seed, ...)
    end
end

SMODS.lnd_orig.gen_ability_ui = SMODS.lnd_orig.gen_ability_ui or Card.generate_UIBox_ability_table
function Card:generate_UIBox_ability_table(vars_only, ...)
    local ret, back, front
    if not vars_only and self.ability and self.config and G.P_CENTERS.c_base then
        back, front = split_back_key(self)
        if back or is_double_enh(self) then
            local real_center, real_set = self.config.center, self.ability.set
            local real_bonus = self.ability.bonus
            local real_nominal = self.base and self.base.nominal
            if back then
                self.ability.bonus = (real_bonus or 0) - (real_center.config.bonus or 0)
                if real_center.replace_base_card and real_nominal then self.base.nominal = 0 end
            end
            self.config.center, self.ability.set = G.P_CENTERS.c_base, "Default"
            local ok, res = pcall(SMODS.lnd_orig.gen_ability_ui, self, vars_only, ...)
            self.config.center, self.ability.set = real_center, real_set
            self.ability.bonus = real_bonus
            if real_nominal then self.base.nominal = real_nominal end
            if ok then ret = res end
        end
    end
    ret = ret or SMODS.lnd_orig.gen_ability_ui(self, vars_only, ...)
    if vars_only or type(ret) ~= "table" or not ret.info or not self.ability then
        return ret
    end
    if back then
        local older, newer = front, back
        if self.ability.lnd_enh_oldest == "back" then older, newer = back, front end
        for _, key in ipairs({ older, newer }) do
            local count = #ret.info
            local ok, err = pcall(add_enh_box, self, key, ret)
            if not ok then
                while #ret.info > count do table.remove(ret.info) end
                log_once("split_tooltip", err)
            end
        end
    end
    local seals_ok, seals_err = pcall(add_back_seal_box, self, ret)
    if not seals_ok then log_once("seal_tooltip", seals_err) end
    if is_double_enh(self) then
        local key = DOUBLE_ENH[self.ability.lnd_double_enh]
        add_double_tooltip(self, key, ret)
    end
    if is_double_seal(self) then
        local key = DOUBLE_SEAL[self.ability.lnd_double_seal]
        add_double_tooltip(self, key, ret)
    end
    return ret
end

local function split_pos(card)
    local ab = card.ability
    local front = front_enh_key(card)
    local back = ab and ab.lnd_back_enh
    if not (front and back) or back == front then return nil end
    local older, newer = front, back
    if ab.lnd_enh_oldest == "back" then older, newer = back, front end
    local x, y = SPLIT_INDEX[newer], SPLIT_INDEX[older]
    if x and y then return { x = x, y = y } end
end

local function sync_enh_sprite(card)
    local spr = card.children and card.children.center
    local doubles = G.ASSET_ATLAS and G.ASSET_ATLAS["lnd_LnDDoubles"]
    local splits = G.ASSET_ATLAS and G.ASSET_ATLAS["lnd_LnDSplits"]
    if not (spr and doubles and splits) then return end
    local ab = card.ability
    if ab and not card.lnd_preview and cd_active() then
        if is_double_enh(card) then LND.discover(DOUBLE_ENH[ab.lnd_double_enh]) end
        if is_double_seal(card) then LND.discover(DOUBLE_SEAL[ab.lnd_double_seal]) end
    end
    local atlas, want = doubles, ab and is_double_enh(card) and DOUBLE_SPRITE[ab.lnd_double_enh] or nil
    if not want then atlas, want = splits, split_pos(card) end
    if want then
        local pos = spr.sprite_pos
        if spr.atlas ~= atlas or not pos or pos.x ~= want.x or pos.y ~= want.y then
            spr.atlas = atlas
            spr:set_sprite_pos(want)
        end
        card.lnd_enh_sprite_on = true
    elseif card.lnd_enh_sprite_on or spr.atlas == doubles or spr.atlas == splits then
        local center = card.config.center
        spr.atlas = G.ASSET_ATLAS[center.atlas or "centers"] or spr.atlas
        spr:set_sprite_pos(center.pos or { x = 0, y = 0 })
        card.lnd_enh_sprite_on = nil
    end
end

local function get_double_seal_sprite(key)
    local atlas = G.ASSET_ATLAS and G.ASSET_ATLAS["lnd_LnDDoubleSeal"]
    local pos = DOUBLE_SEAL_SPRITE[key]
    if not (atlas and pos) then return nil end
    G.lnd_double_seal_sprites = G.lnd_double_seal_sprites or {}
    local spr = G.lnd_double_seal_sprites[key]
    if not spr or spr.atlas ~= atlas then
        spr = Sprite(0, 0, G.CARD_W, G.CARD_H, atlas, pos)
        G.lnd_double_seal_sprites[key] = spr
    end
    return spr
end

function Card:draw(layer, ...)
    local ab = self.ability
    if ab and (ab.lnd_double_enh or ab.lnd_back_enh or self.lnd_enh_sprite_on) then
        local ok, err = pcall(sync_enh_sprite, self)
        if not ok then log_once("enhancement sprite", err) end
    end
    if ab and ab.lnd_double_seal and is_double_seal(self) and get_double_seal_sprite(self.seal) then
        local saved_seal = self.seal
        self.lnd_drawing_double_seal = saved_seal
        self.seal = nil
        local ok, res = pcall(ORIG.draw, self, layer, ...)
        self.seal = saved_seal
        self.lnd_drawing_double_seal = nil
        if not ok then error(res) end
        return res
    end
    return ORIG.draw(self, layer, ...)
end

if not SMODS.lnd_drawsteps_registered then
    SMODS.DrawStep {
        key = "lnd_back_seal",
        order = 31,
        func = function(self, layer)
            local ab = self.ability
            if not (ab and self.children and self.children.center) then return end
            if ab.delay_seal then return end

            local double_key = self.lnd_drawing_double_seal
                or (is_double_seal(self) and self.seal)
                or nil
            if double_key then
                local spr = get_double_seal_sprite(double_key)
                if not spr then return end
                spr.role.draw_major = self
                spr:draw_shader("dissolve", nil, nil, nil, self.children.center)
                if double_key == "Gold" then
                    spr:draw_shader("voucher", nil, self.ARGS and self.ARGS.send_to_shader, nil, self.children.center)
                end
                return
            end

            local key = ab.lnd_back_seal
            if not key or not self.seal or key == self.seal then return end
            if not (G.shared_seals and G.shared_seals[key]) then return end

            local spr = G.shared_seals[key]
            spr.role.draw_major = self
            spr:draw_shader("dissolve", nil, nil, nil, self.children.center, nil, nil, 0, BACK_SEAL_Y)
            if key == "Gold" then
                spr:draw_shader("voucher", nil, self.ARGS.send_to_shader, nil, self.children.center, nil, nil, 0, BACK_SEAL_Y)
            end
        end,
        conditions = { vortex = false, facing = "front" }
    }

    SMODS.lnd_drawsteps_registered = true
end

if SMODS.score_card and not ORIG.score_card then
    ORIG.score_card = SMODS.score_card
    function SMODS.score_card(card, context, ...)
        local ret = ORIG.score_card(card, context, ...)
        if card and not card.debuff and type(context) == "table"
            and (context.cardarea == G.play or context.cardarea == G.hand)
            and is_double_seal(card) and card.seal == "Red" then
            local args = { ... }
            local ok, err = pcall(function()
                SMODS.calculate_effect({ message = "Replayed!!", colour = G.C.DARK_EDITION }, card)
                ORIG.score_card(card, context, unpack(args))
            end)
            if not ok then log_once("double red replay", err) end
        end
        return ret
    end
end

if SMODS.get_enhancements and not ORIG.get_enhancements then
    ORIG.get_enhancements = SMODS.get_enhancements
    function SMODS.get_enhancements(card, extra_only, ...)
        local ret = ORIG.get_enhancements(card, extra_only, ...)
        if type(ret) == "table" then
            for k in pairs(ret) do
                if G.P_CENTERS[k] == nil then ret[k] = nil end
            end
            local ab = card and card.ability
            local back = ab and ab.lnd_back_enh
            if back and G.P_CENTERS[back] and not (extra_only and back == card.config.center.key) then
                ret[back] = true
            end
        end
        return ret
    end
end

local DW_VALUE = { [14] = "Ace", [13] = "King", [12] = "Queen", [11] = "Jack" }
local function dw_real_key(joker)
    local key = joker.config.center.key
    local pos = 0
    for i, v in ipairs(G.jokers.cards) do
        if v == joker then pos = i end
    end
    local count = 0
    while (key == "j_blueprint" or key == "j_brainstorm") and count <= #G.jokers.cards do
        if key == "j_blueprint" then
            pos = pos + 1
        else
            pos = 1
        end
        local nxt = G.jokers.cards[pos]
        key = nxt and nxt.config.center.key or "NULL"
        count = count + 1
    end
    return key
end

local function dw_valid_trigger(card, joker)
    if not card or not card.base then return false end
    local key = dw_real_key(joker)
    if key == "j_8_ball" then return card:get_id() == 8
    elseif key == "j_hit_the_road" then return card:get_id() == 11
    elseif key == "j_business" or key == "j_reserved_parking" then return card:is_face()
    elseif key == "j_bloodstone" then return card:is_suit("Hearts")
    end
    return false
end

local dw_busy = false

if Card.calculate_joker and not ORIG.calculate_joker then
    ORIG.calculate_joker = Card.calculate_joker
    function Card:calculate_joker(context)
        if dw_busy or type(context) ~= "table" or context.check_enhancement or context.blueprint then
            return ORIG.calculate_joker(self, context)
        end
        local oc = context.other_card
        if not (oc and oc.base and not oc.debuff and oc.ability and oc.ability.lnd_double_enh == "m_wild"
            and G.jokers and LND.is_every_rank(oc)) then
            return ORIG.calculate_joker(self, context)
        end

        dw_busy = true
        local ok, ret, post = pcall(function()
            local r, p = ORIG.calculate_joker(self, context)
            if r or p or dw_valid_trigger(oc, self) then return r, p end

            local base = oc.base
            local orig_id, orig_value = base.id, base.value
            for rank = 2, 14 do
                if rank ~= orig_id then
                    base.id, base.value = rank, DW_VALUE[rank] or tostring(rank)
                    local ok2, r2, p2 = pcall(ORIG.calculate_joker, self, context)
                    local hit = ok2 and (r2 or p2 or dw_valid_trigger(oc, self))
                    base.id, base.value = orig_id, orig_value
                    if not ok2 then error(r2) end
                    if hit then return r2, p2 end
                end
            end
            return r, p
        end)
        dw_busy = false
        if not ok then error(ret) end
        return ret, post
    end
end