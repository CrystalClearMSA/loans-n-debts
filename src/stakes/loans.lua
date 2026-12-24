SMODS.Stake {
    key = "loans",
    applied_stakes = { "gold" },
    above_stake = "gold",
    prefix_config = { applied_stakes = { mod = false }, above_stake = { mod = false } },
    colour = HEX("5b8c5a"),
    atlas = "LnDStakes",
    pos = { x = 2, y = 0 },
    sticker_atlas = "LnDStakeStickers",
    sticker_pos = { x = 2, y = 0 },
    modifiers = function()
        G.GAME.modifiers.lnd_loans = true
    end,
}
