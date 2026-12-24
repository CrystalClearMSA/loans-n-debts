local SUBLEASE = {
    LEASE_ROUNDS = 5,
    ETERNAL_PRICE_MULT = 2.5,
    RENTAL_ON_LEASED_JOKERS = true,
    FEES = {
        [1] = { rent = 1, renew = 2 },
        [2] = { rent = 2, renew = 4 },
        [3] = { rent = 3, renew = 8 },
        [4] = { rent = 4, renew = 10 },
    },
    -- used for rarities that arent vanilla
    DEFAULT_FEE = { rent = 3, renew = 10 },
    --option to allow when renewing is allowed
    RENEW_ANYTIME = false,
}

local function active()
    return G.GAME and G.GAME.modifiers and G.GAME.modifiers.lnd_debts
end

local function is_leased(card)
    local ab = card and card.ability
    return active() and ab and ab.set == "Joker" and ab.lnd_lease_tally ~= nil and not ab.eternal
end

local function lease_expired(card)
    return is_leased(card) and card.ability.lnd_lease_tally <= 0
end

local function fee_for(card)
    local center = card.config and card.config.center
    return SUBLEASE.FEES[center and center.rarity] or SUBLEASE.DEFAULT_FEE
end

local function can_afford(cost)
    local d = (G.GAME.dollars or 0) - (G.GAME.bankrupt_at or 0)
    if to_big then return to_big(d) >= to_big(cost) end
    return d >= cost
end

local function renew_allowed()
    if SUBLEASE.RENEW_ANYTIME then return true end
    local S = G.STATES
    return G.STATE == S.SHOP or G.STATE == S.BLIND_SELECT or G.STATE == S.ROUND_EVAL
end

SMODS.Stake {
    key = "debts",
    applied_stakes = { "loans" },
    above_stake = "loans",
    colour = HEX("a86f32"),
    atlas = "LnDStakes",
    pos = { x = 0, y = 0 },
    sticker_atlas = "LnDStakeStickers",
    sticker_pos = { x = 0, y = 0 },

    modifiers = function()
        G.GAME.modifiers.lnd_debts = true
        G.GAME.modifiers.enable_perishables_in_shop = false
        G.GAME.modifiers.enable_rentals_in_shop = true
    end,
}

if not SMODS.lnd_sublease_create_patch then
    SMODS.lnd_sublease_create_patch = true
    local _create_card = create_card
    function create_card(...)
        local card = _create_card(...)
        if card and active() then
            local ab = card.ability
            if ab and ab.set == "Joker" then
                if ab.eternal then
                    card:set_cost()
                elseif ab.lnd_lease_tally == nil then
                    ab.lnd_lease_tally = SUBLEASE.LEASE_ROUNDS
                    if SUBLEASE.RENTAL_ON_LEASED_JOKERS and not ab.rental then
                        local ok, err = pcall(function()
                            if card.add_sticker then
                                card:add_sticker("rental", true)
                            elseif card.set_rental then
                                card:set_rental(true)
                            end
                        end)
                        if not ok then
                            sendWarnMessage("lnd sublease: rental sticker failed: " .. tostring(err), "lnd")
                        end
                    end
                    card:set_cost()
                end
            end
        end
        return card
    end
end

if not SMODS.lnd_sublease_cost_patch then
    SMODS.lnd_sublease_cost_patch = true
    local _set_cost = Card.set_cost
    function Card:set_cost(...)
        local ret = _set_cost(self, ...)
        local ab = self.ability
        local mult
        if active() and ab and ab.set == "Joker" then
            if ab.eternal then
                mult = SUBLEASE.ETERNAL_PRICE_MULT
            end
        end
        if mult then
            self.cost = math.max(1, math.floor(self.cost * mult))
            self.sell_cost = math.max(1, math.floor(self.cost / 2)) + (self.ability.extra_value or 0)
            self.sell_cost_label = self.facing == "back" and "?" or self.sell_cost
        end
        return ret
    end
end

local function with_rent(card, fn, ...)
    if not (active() and card and card.ability and card.ability.rental) then
        return fn(...)
    end
    local prev = G.GAME.rental_rate
    G.GAME.rental_rate = fee_for(card).rent
    local ok, a, b = pcall(fn, ...)
    G.GAME.rental_rate = prev
    if not ok then error(a) end
    return a, b
end

if not SMODS.lnd_sublease_rent_patch then
    SMODS.lnd_sublease_rent_patch = true

    if Card.calculate_rental then
        local _calc_rental = Card.calculate_rental
        function Card:calculate_rental(...)
            return with_rent(self, _calc_rental, self, ...)
        end
    end

    local rental = SMODS.Stickers and SMODS.Stickers.rental
    if rental then
        if rental.calculate then
            local _calc = rental.calculate
            rental.calculate = function(self, card, context)
                return with_rent(card, _calc, self, card, context)
            end
        end
        local _loc_vars = rental.loc_vars
        rental.loc_vars = function(self, info_queue, card)
            if active() and card and card.config then
                return { vars = { fee_for(card).rent } }
            end
            if _loc_vars then return _loc_vars(self, info_queue, card) end
            return { vars = { G.GAME and G.GAME.rental_rate or 3 } }
        end
    end
end

if not SMODS.lnd_sublease_debuff_patch then
    SMODS.lnd_sublease_debuff_patch = true
    local _set_debuff = Card.set_debuff
    function Card:set_debuff(should_debuff, ...)
        if lease_expired(self) then should_debuff = true end
        return _set_debuff(self, should_debuff, ...)
    end
end

local function tick_leases()
    if not (active() and G.jokers) then return end
    for _, card in ipairs(G.jokers.cards) do
        if is_leased(card) and card.ability.lnd_lease_tally > 0 then
            card.ability.lnd_lease_tally = card.ability.lnd_lease_tally - 1
            if card.ability.lnd_lease_tally <= 0 then
                card:set_debuff(true)
                G.E_MANAGER:add_event(Event({ func = function()
                    card:juice_up(0.5, 0.5)
                    card_eval_status_text(card, "extra", nil, nil, nil,
                        { message = "Lease expired!", colour = G.C.RED })
                    return true
                end }))
            end
        end
    end
end

if not SMODS.lnd_sublease_round_patch then
    SMODS.lnd_sublease_round_patch = true
    local _end_round = end_round
    function end_round(...)
        local ret = _end_round(...)
        local ok, err = pcall(tick_leases)
        if not ok then sendWarnMessage("lnd sublease: lease tick failed: " .. tostring(err), "lnd") end
        return ret
    end
end

if not SMODS.lnd_sublease_tooltip_patch then
    SMODS.lnd_sublease_tooltip_patch = true
    local _gen_ui = Card.generate_UIBox_ability_table
    function Card:generate_UIBox_ability_table(vars_only, ...)
        local ret = _gen_ui(self, vars_only, ...)
        if not vars_only and type(ret) == "table" and ret.info and is_leased(self) then
            local key = lease_expired(self) and "lnd_sublease_expired" or "lnd_sublease_info"
            local vars = { self.ability.lnd_lease_tally }
            local ok, err = pcall(generate_card_ui, { set = "Other", key = key, vars = vars }, ret, vars)
            if not ok then sendWarnMessage("lnd sublease: tooltip failed: " .. tostring(err), "lnd") end
        end
        return ret
    end
end

local function renew_row(card)
    return { n = G.UIT.R, config = { align = "cl" }, nodes = {
        { n = G.UIT.C, config = {
            ref_table = card, align = "cr", padding = 0.1, r = 0.08, minw = 1.25,
            hover = true, shadow = true, colour = G.C.UI.BACKGROUND_INACTIVE,
            one_press = true, button = "lnd_renew_card", func = "lnd_can_renew",
        }, nodes = {
            { n = G.UIT.B, config = { w = 0.1, h = 0.6 } },
            { n = G.UIT.C, config = { align = "tm" }, nodes = {
                { n = G.UIT.R, config = { align = "cm", maxw = 1.25 }, nodes = {
                    { n = G.UIT.T, config = { text = "Renew", colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true } },
                } },
                { n = G.UIT.R, config = { align = "cm" }, nodes = {
                    { n = G.UIT.T, config = { text = "$", colour = G.C.WHITE, scale = 0.4, shadow = true } },
                    { n = G.UIT.T, config = { ref_table = card, ref_value = "lnd_renew_cost", colour = G.C.WHITE, scale = 0.55, shadow = true } },
                } },
            } },
        } },
    } }
end

if G.UIDEF and G.UIDEF.use_and_sell_buttons and not SMODS.lnd_sublease_ui_patch then
    SMODS.lnd_sublease_ui_patch = true
    local _use_and_sell = G.UIDEF.use_and_sell_buttons
    function G.UIDEF.use_and_sell_buttons(card)
        local ret = _use_and_sell(card)
        if card and card.area == G.jokers and lease_expired(card) then
            local ok, err = pcall(function()
                local list = ret.nodes[1].nodes
                card.lnd_renew_cost = fee_for(card).renew
                list[#list + 1] = renew_row(card)
            end)
            if not ok then sendWarnMessage("lnd sublease: renew button failed: " .. tostring(err), "lnd") end
        end
        return ret
    end
end

G.FUNCS.lnd_can_renew = function(e)
    local card = e.config.ref_table
    local cost = card and card.lnd_renew_cost or 0
    if card and lease_expired(card) and renew_allowed() and can_afford(cost) then
        e.config.colour = G.C.GOLD
        e.config.button = "lnd_renew_card"
    else
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    end
end

G.FUNCS.lnd_renew_card = function(e)
    local card = e.config.ref_table
    local cost = card and card.lnd_renew_cost or 0
    if not (card and lease_expired(card) and renew_allowed() and can_afford(cost)) then return end

    ease_dollars(-cost)
    card.ability.lnd_lease_tally = SUBLEASE.LEASE_ROUNDS

    if SMODS.recalc_debuff then
        SMODS.recalc_debuff(card)
    else
        card:set_debuff(false)
        if G.GAME.blind and G.GAME.blind.debuff_card then G.GAME.blind:debuff_card(card) end
    end

    if card.area and card.area.remove_from_highlighted then card.area:remove_from_highlighted(card) end
    card:juice_up(0.5, 0.5)
    play_sound("coin1")
    card_eval_status_text(card, "extra", nil, nil, nil, { message = "Renewed!", colour = G.C.MONEY })
end