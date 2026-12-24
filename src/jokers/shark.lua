SMODS.Joker {
    key = "shark",
    blueprint_compat = true,
    rarity = 2,
    cost = 6,
    pos = { x = 0, y = 0 },
    atlas = "LnDJokers",
    config = { extra = {
        chips = 0,
        chip_mod = 25,
        idle = 0,
        idle_limit = 2,
        ate = false,
    } },

    loc_vars = function(self, info_queue, card)
        local ex = card.ability.extra
        return { vars = { ex.chips, ex.chip_mod, ex.idle_limit, ex.idle } }
    end,

    calculate = function(self, card, context)
        local ex = card.ability.extra
        if context.setting_blind and not context.blueprint then
            ex.ate = false

            local others = {}
            for _, j in ipairs(G.jokers.cards) do
                if j ~= card then others[#others + 1] = j end
            end

            local function eligible(j)
                return j and not SMODS.is_eternal(j, card) and not j.getting_sliced
            end

            local candidates = {}
            if eligible(others[1]) then candidates[#candidates + 1] = others[1] end
            if #others > 1 and eligible(others[#others]) then
                candidates[#candidates + 1] = others[#others]
            end

            local target = candidates[1]
            if #candidates == 2 then
                local left = SMODS.pseudorandom_probability(card, "lnd_shark_side", 1, 2, "lnd_shark", true)
                target = left and candidates[1] or candidates[2]
            end

            if target then
                target.getting_sliced = true
                ex.ate = true
                ex.idle = 0

                G.E_MANAGER:add_event(Event({
                    func = function()
                        card:juice_up(0.8, 0.8)
                        target:start_dissolve({ HEX("57ecab") }, nil, 1.6)
                        play_sound("slice1", 0.96 + math.random() * 0.08)
                        SMODS.scale_card(card, {
                            ref_table = ex,
                            ref_value = "chips",
                            scalar_value = "chip_mod",
                            scaling_message = { message = "Chomp!", colour = G.C.CHIPS },
                        })
                        return true
                    end,
                }))
            end
        end 

        if context.end_of_round and context.main_eval and not context.blueprint and not context.game_over then
            if not ex.ate then
                ex.idle = ex.idle + 1
            end

            if ex.idle >= ex.idle_limit then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMODS.destroy_cards(card)
                        return true
                    end,
                }))
                return {
                    message = "Starved!",
                    colour = G.C.RED,
                }
            end
        end

        if context.joker_main then
            return { chips = ex.chips }
        end
    end,
}