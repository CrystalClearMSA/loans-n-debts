SMODS.Joker {
    key = "disillusion",
    blueprint_compat = true,
    rarity = 3,
    cost = 10,
    atlas = "LnDJokers",
    pos = { x = 7, y = 0 },
    config = { extra = { odds = 3 } },

    loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "lnd_maize")
        local blablabla = {
            vars = { numerator, denominator }
        }

        if card.area and card.area == G.jokers then
            local j3 = G.jokers.cards[3]
            local j5 = G.jokers.cards[5]

            local compat3 = j3 and j3 ~= card and j3.config.center.blueprint_compat
            local compat5 = j5 and j5 ~= card and j5.config.center.blueprint_compat

            local function compat_box(compatible, label)
                return {
                    n = G.UIT.C,
                    config = { align = "bm", minh = 0.4 },
                    nodes = {
                        {
                            n = G.UIT.C,
                            config = {
                                align = "m",
                                colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8)
                                    or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8),
                                r = 0.05,
                                padding = 0.06
                            },
                            nodes = {
                                {
                                    n = G.UIT.T,
                                    config = {
                                        text = " " .. label .. ": " ..
                                            localize("k_" .. (compatible and "compatible" or "incompatible")) .. " ",
                                        colour = G.C.UI.TEXT_LIGHT,
                                        scale = 0.32 * 0.8
                                    }
                                }
                            }
                        }
                    }
                }
            end

            blablabla.main_end = {
                compat_box(compat3, "Slot 3"),
                compat_box(compat5, "Slot 5")
            }
        end

        return blablabla
    end,

    calculate = function(self, card, context)
        local ret = nil

        local j3 = G.jokers.cards[3]
        if j3 and j3 ~= card then
            local r = SMODS.blueprint_effect(card, j3, context)
            if r then ret = r end
        end

        local j5 = G.jokers.cards[5]
        if j5 and j5 ~= card then
            local r = SMODS.blueprint_effect(card, j5, context)
            if r then ret = r end
        end

        if ret then
            ret.colour = G.C.GREEN
        end

        return ret
    end
}