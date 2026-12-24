local LIMIT = 30
local JAM_HANDS = 3

local to_big = to_big or function(x) return x end

local BOOSTED = {
    chips = true, h_chips = true, chip_mod = true,
    mult = true, h_mult = true, mult_mod = true,
    score = true, h_score = true,
    x_mult = true, Xmult = true, xmult = true, x_mult_mod = true, Xmult_mod = true, h_x_mult = true,
    x_chips = true, xchips = true, Xchip_mod = true, h_x_chips = true,
    xscore = true, x_score = true, h_xscore = true, h_x_score = true,
}

local MOD_MESSAGES = { Xmult_mod = "a_xmult", Xchip_mod = "a_xchips", mult_mod = "a_mult", chip_mod = "a_chips" }

local PLUS = {
    chips = true, h_chips = true, chip_mod = true,
    mult = true, h_mult = true, mult_mod = true,
    score = true, h_score = true,
}

local function boostable(key, amount)
    if PLUS[key] then return to_big(amount) > to_big(0) end
    return not (to_big(amount) == to_big(1))
end

local function resolve(card, seen)
    if not card or card.debuff or seen[card] then return nil end
    seen[card] = true
    local key = card.config.center.key
    if key == "j_lnd_cassette" then return card end
    local jokers = G.jokers.cards
    if key == "j_blueprint" then
        for i, joker in ipairs(jokers) do
            if joker == card then return resolve(jokers[i + 1], seen) end
        end
    elseif key == "j_brainstorm" then
        return resolve(jokers[1], seen)
    end
end

local function cassette_bonus()
    if not (G.jokers and G.jokers.cards) then return 0 end
    local best, copies = 0, 0
    for _, joker in ipairs(G.jokers.cards) do
        local target = resolve(joker, {})
        if target then
            if target ~= joker then
                copies = copies + 1
            else
                local ex = joker.ability.extra
                if (ex.jam or 0) == 0 then
                    best = math.max(best, math.min(ex.counter or 0, LIMIT) / 10)
                end
            end
        end
    end
    return best * (1 + copies)
end

local calculate_individual_effect_ref = SMODS.calculate_individual_effect
SMODS.calculate_individual_effect = function(effect, scored_card, key, amount, from_edition)
    if BOOSTED[key] and amount and boostable(key, amount) then
        local bonus = cassette_bonus()
        if bonus > 0 then
            local boosted = amount + bonus
            local message_key = MOD_MESSAGES[key]
            if message_key and effect.message == localize{ type = "variable", key = message_key, vars = { amount } } then
                effect.message = localize{ type = "variable", key = message_key, vars = { boosted } }
            end
            amount = boosted
        end
    end
    return calculate_individual_effect_ref(effect, scored_card, key, amount, from_edition)
end

local function tape_bar(counter, jam)
    local jammed = jam > 0
    local value = jammed and jam or math.min(counter, LIMIT)
    local max = jammed and JAM_HANDS or LIMIT
    local fill = (jammed or counter >= 25) and G.C.RED or counter >= 19 and G.C.ORANGE or G.C.GREEN
    local label = jammed and (localize("k_lnd_jammed") .. " " .. jam .. "/" .. JAM_HANDS) or (counter .. "/" .. LIMIT)
    return {
        {
            n = G.UIT.C,
            config = {
                align = "cm", minw = 2.8, minh = 0.4, r = 0.1, colour = G.C.BLACK,
                progress_bar = {
                    max = max, ref_table = { value = value }, ref_value = "value",
                    empty_col = G.C.BLACK, filled_col = fill,
                },
            },
            nodes = {
                { n = G.UIT.T, config = { text = label, scale = 0.32, colour = G.C.UI.TEXT_LIGHT, shadow = true } },
            },
        },
    }
end

SMODS.Joker {
    key = "cassette",
    blueprint_compat = true,
    in_pool = function(self, args) return false end,
    rarity = 4,
    cost = 20,
    pos = { x = 6, y = 2 },
    soul_pos = { x = 0, y = 4 },
    atlas = "LnDJokers",
    config = { extra = { counter = 0, jam = 0 } },

    loc_vars = function(self, info_queue, card)
        local ex = card.ability.extra
        local counter = ex.counter or 0
        local jam = ex.jam or 0
        return {
            vars = { LIMIT, jam > 0 and 0 or math.min(counter, LIMIT) / 10, JAM_HANDS },
            main_start = tape_bar(counter, jam),
        }
    end,

    calculate = function(self, card, context)
        if context.blueprint then return end
        local ex = card.ability.extra
        ex.counter = ex.counter or 0
        ex.jam = ex.jam or 0

        if context.pre_discard and not context.hook then
            if ex.jam == 0 and ex.counter > 0 then
                ex.counter = ex.counter - 1
            end
        end

        if context.after then
            if ex.jam > 0 then
                ex.jam = ex.jam - 1
                if ex.jam == 0 then
                    ex.counter = 0
                    return { message = localize("k_lnd_tape_reset"), colour = G.C.FILTER }
                end
            else
                ex.counter = ex.counter + 1 + #context.full_hand
                if ex.counter > LIMIT then
                    ex.jam = JAM_HANDS
                    return { message = localize("k_lnd_tape_jam"), colour = G.C.RED }
                end
            end
        end
    end
}
