local LOANS = {
    CAP = { common = 3, uncommon = 2, rare = 1 },
    UNCOMMON_BASE = 25,
    UNCOMMON_STEP = 15,
    RARE_COST = 50,
    VANILLA_BASE = 5,
}

local running = false

local function active()
    return G.GAME and G.GAME.modifiers and G.GAME.modifiers.lnd_loans
end

local function state()
    local g = G.GAME
    g.lnd_loans = g.lnd_loans or {
        used = { common = 0, uncommon = 0, rare = 0 },
        paid_uncommon = 0,
        d6_used = false,
        kind = nil,
    }
    return g.lnd_loans
end

local function discount()
    local rr = G.GAME.round_resets
    local base = math.min(G.GAME.base_reroll_cost or LOANS.VANILLA_BASE, (rr and rr.reroll_cost) or LOANS.VANILLA_BASE)
    return math.max(0, LOANS.VANILLA_BASE - base)
end

local function can_afford(cost)
    if cost <= 0 then return true end
    local floor = G.GAME.bankrupt_at or 0
    if to_big then
        return to_big(G.GAME.dollars) - to_big(floor) >= to_big(cost)
    end
    return G.GAME.dollars - floor >= cost
end

local function quote(kind)
    local st = state()
    local cr = G.GAME.current_round
    local pool = cr.free_rerolls or 0
    local q = { kind = kind, cost = 0, ok = false, counts = true, step = false, d6 = false, chaos = false, capped = false }
    local cap_hit = st.used[kind] >= LOANS.CAP[kind]
    if kind == "rare" then
        q.cost = math.max(0, LOANS.RARE_COST - discount())
        q.capped = cap_hit
    elseif pool > 0 then
        q.chaos = true
        q.counts = false
    elseif kind == "common" then
        q.cost = cr.reroll_cost or 0
        q.capped = cap_hit
    else
        local rr = G.GAME.round_resets
        local d6 = rr and rr.temp_reroll_cost ~= nil
        if d6 and not st.d6_used then
            q.d6 = true
        else
            q.step = true
            q.cost = math.max(0, LOANS.UNCOMMON_BASE + LOANS.UNCOMMON_STEP * st.paid_uncommon - discount())
        end
        q.capped = cap_hit
    end
    q.ok = (not q.capped) and can_afford(q.cost)
    return q
end

local pool_cache = {}

local function joker_pool_has(rarity)
    local ok, res = pcall(function()
        return SMODS.size_of_pool(SMODS.get_clean_pool("Joker", rarity)) > 0
    end)
    if ok then return res and true or false end
    return true
end

local function pool_has(kind)
    if kind == "common" then return true end
    local now = G.TIMERS and G.TIMERS.REAL or 0
    local c = pool_cache[kind]
    if c and now - c.t < 0.5 then return c.v end
    local ok, res = pcall(function()
        if joker_pool_has(kind == "rare" and "Rare" or "Uncommon") then return true end
        return kind == "uncommon" and (G.GAME.spectral_rate or 0) > 0
    end)
    local v = true
    if ok then v = res and true or false end
    pool_cache[kind] = { t = now, v = v }
    return v
end

local reroll_shop_ref = G.FUNCS.reroll_shop

local function do_reroll(kind, e)
    if not (active() and reroll_shop_ref) then return end
    if G.CONTROLLER and G.CONTROLLER.locks and G.CONTROLLER.locks.shop_reroll then return end
    local st = state()
    local q = quote(kind)
    if not q.ok or not pool_has(kind) then return end
    local cr = G.GAME.current_round
    local snap_inc, snap_free = cr.reroll_cost_increase, cr.free_rerolls
    if kind ~= "common" then st.snap = { inc = snap_inc, free = snap_free } end
    if q.counts then st.used[kind] = st.used[kind] + 1 end
    if q.step then st.paid_uncommon = st.paid_uncommon + 1 end
    if q.d6 then st.d6_used = true end
    st.kind = kind
    if kind ~= "common" then cr.reroll_cost = q.cost end
    if kind == "rare" then cr.free_rerolls = 0 end
    running = true
    local ok, err = pcall(reroll_shop_ref, e)
    running = false
    if not ok then sendWarnMessage("lnd loans: reroll failed: " .. tostring(err), "lnd") end
    G.E_MANAGER:add_event(Event({
        func = function()
            st.kind = nil
            st.snap = nil
            if kind ~= "common" then
                cr.reroll_cost_increase = snap_inc
                if kind == "rare" then cr.free_rerolls = snap_free end
                if calculate_reroll_cost then calculate_reroll_cost(true) end
            end
            return true
        end,
    }))
end

if reroll_shop_ref and not SMODS.lnd_loans_reroll_patch then
    SMODS.lnd_loans_reroll_patch = true
    G.FUNCS.reroll_shop = function(e)
        if active() and not running then return do_reroll("common", e) end
        return reroll_shop_ref(e)
    end
end

local can_reroll_ref = G.FUNCS.can_reroll
if can_reroll_ref and not SMODS.lnd_loans_can_patch then
    SMODS.lnd_loans_can_patch = true
    G.FUNCS.can_reroll = function(e)
        can_reroll_ref(e)
        if active() and not quote("common").ok then
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            e.config.button = nil
        end
    end
end

G.FUNCS.lnd_loan_reroll = function(kind)
    do_reroll(kind)
end

G.FUNCS.lnd_loan_status = function()
    if not active() then return "loans inactive" end
    local out = {}
    for _, k in ipairs({ "common", "uncommon", "rare" }) do
        local q = quote(k)
        out[#out + 1] = k .. " cost=" .. tostring(q.cost) .. " used=" .. state().used[k] .. "/" .. LOANS.CAP[k]
            .. " ok=" .. tostring(q.ok) .. (q.chaos and " chaos" or "") .. (q.d6 and " d6" or "")
    end
    return table.concat(out, " | ")
end

SMODS.current_mod.calculate = function(self, context)
    if context.initial_scoring_step and SMODS.lnd_cd and SMODS.lnd_cd.on_initial then
        SMODS.lnd_cd.on_initial(nil, context)
    end
    if not active() then return end
    local st = state()
    if context.starting_shop then
        st.used = { common = 0, uncommon = 0, rare = 0 }
        st.paid_uncommon = 0
        st.d6_used = false
        st.kind = nil
        return
    end
    if context.create_shop_card and st.kind then
        if st.kind == "rare" then
            return { shop_create_flags = { set = "Joker", rarity = "Rare" } }
        end
        if st.kind == "uncommon" then
            local j = G.GAME.joker_rate or 0
            local s = G.GAME.spectral_rate or 0
            local ante = G.GAME.round_resets and G.GAME.round_resets.ante or 1
            if s > 0 and (not joker_pool_has("Uncommon") or pseudorandom("lnd_uncommon" .. ante) * (j + s) > j) then
                return { shop_create_flags = { set = "Spectral" } }
            end
            return { shop_create_flags = { set = "Joker", rarity = "Uncommon" } }
        end
    end
end

if Game and Game.start_run and not SMODS.lnd_loans_load_patch then
    SMODS.lnd_loans_load_patch = true
    local start_run_ref = Game.start_run
    function Game:start_run(args)
        start_run_ref(self, args)
        if active() then
            local st = state()
            if st.kind then
                local cr = G.GAME.current_round
                if st.snap then
                    cr.reroll_cost_increase = st.snap.inc
                    cr.free_rerolls = st.snap.free
                end
                st.kind = nil
                st.snap = nil
                if calculate_reroll_cost then calculate_reroll_cost(true) end
            end
        end
    end
end

SMODS.lnd_loans_api = {
    LOANS = LOANS,
    state = state,
    quote = quote,
    pool_has = pool_has,
    active = active,
}
