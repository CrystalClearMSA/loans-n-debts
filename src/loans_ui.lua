local api = SMODS.lnd_loans_api
if not api then return end

local KINDS = {
    { key = "common", name = "Common", tint = function() return G.C.RARITY and G.C.RARITY[1] or G.C.BLUE end },
    { key = "uncommon", name = "Uncommon", tint = function() return G.C.RARITY and G.C.RARITY[2] or G.C.GREEN end },
    { key = "rare", name = "Rare", tint = function() return G.C.RARITY and G.C.RARITY[3] or G.C.RED end },
}

local LABEL = { common = { t = "" }, uncommon = { t = "" }, rare = { t = "" } }

local NAMES = { common = "Common", uncommon = "Uncommon", rare = "Rare" }

local function label_for(kind, q)
    local cap = api.LOANS.CAP[kind]
    local left = math.max(0, cap - api.state().used[kind])
    return "$" .. tostring(q.cost) .. "  " .. left .. "/" .. cap
end

local function build_button(def)
    local inner = {
        { n = G.UIT.C, config = { align = "cl", minw = 1.3 }, nodes = {
            { n = G.UIT.T, config = { text = NAMES[def.key], scale = 0.32, colour = G.C.WHITE, shadow = true } },
        } },
        { n = G.UIT.C, config = { align = "cr", minw = 1.1 }, nodes = {
            { n = G.UIT.T, config = { ref_table = LABEL[def.key], ref_value = "t", scale = 0.32, colour = G.C.WHITE, shadow = true } },
        } },
    }
    local wrapper = { n = G.UIT.R, config = { align = "cm", padding = 0.01 }, nodes = inner }
    if def.key == "common" then
        wrapper.config.focus_args = { button = "x", orientation = "cr" }
        wrapper.config.func = "set_button_pip"
    end
    LABEL[def.key].t = label_for(def.key, api.quote(def.key))
    return {
        n = G.UIT.R,
        config = {
            id = "lnd_reroll_" .. def.key,
            align = "cm",
            minw = 2.8,
            minh = 0.48,
            r = 0.12,
            colour = def.tint(),
            button = "lnd_loan_reroll_btn",
            func = "lnd_can_loan_reroll",
            ref_table = { kind = def.key },
            hover = true,
            shadow = true,
        },
        nodes = { wrapper },
    }
end

local function build_column()
    local nodes = {}
    for _, def in ipairs(KINDS) do nodes[#nodes + 1] = build_button(def) end
    return { n = G.UIT.R, config = { align = "cm", padding = 0.04 }, nodes = nodes }
end

local function replace_reroll(node)
    if type(node) ~= "table" or type(node.nodes) ~= "table" then return false end
    for i, child in ipairs(node.nodes) do
        if type(child) == "table" and child.config and child.config.button == "reroll_shop" then
            node.nodes[i] = build_column()
            return true
        end
        if replace_reroll(child) then return true end
    end
    return false
end

G.FUNCS.lnd_loan_reroll_btn = function(e)
    G.FUNCS.lnd_loan_reroll(e.config.ref_table.kind)
end

G.FUNCS.lnd_can_loan_reroll = function(e)
    local kind = e.config.ref_table.kind
    local q = api.quote(kind)
    LABEL[kind].t = label_for(kind, q)
    local def
    for _, d in ipairs(KINDS) do if d.key == kind then def = d end end
    if q.ok and api.pool_has(kind) then
        e.config.colour = def.tint()
        e.config.button = "lnd_loan_reroll_btn"
    else
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    end
end

if G.UIDEF and G.UIDEF.shop and not SMODS.lnd_loans_ui_patch then
    SMODS.lnd_loans_ui_patch = true
    local shop_ref = G.UIDEF.shop
    G.UIDEF.shop = function(...)
        local t = shop_ref(...)
        if api.active() then
            local ok, err = pcall(replace_reroll, t)
            if not ok then sendWarnMessage("lnd loans: shop ui failed: " .. tostring(err), "lnd") end
        end
        return t
    end
end
