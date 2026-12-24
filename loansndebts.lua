local joker_list = {
    "shark",
    "alittleman",
    "ahouse",
    "wholeworldwindow",
    "tuna",
    "outlaw",
    "selfpity",
    "maize",
    "floppydisk",
    "ballet",
    "starfish",
    "kane",
    "lynch",
    "ripper",
    "creepy",
    "savinggrace",
    "cheating",
    "bagofsand",
    "tephra",
    "insurancefraud",
    "disillusion",
    "ram",
    "nosramus",
    "walktheline",
    "questjoker",
    "vinyl",
    "cassette",
    "cd",
    "digital",
    "streaming",
}

local stakes_list = {
    "loans",
    "debts",
    "liquidation"
}

local blinds_list = {
    "death",
    "conquest",
    "war",
    "famine"
}

assert(SMODS.load_file("src/textures.lua"))()
SMODS.Joker:take_ownership("throwback", { config = { extra = 0.5 } }, true)
assert(SMODS.load_file("src/cd_hook.lua"))()
assert(SMODS.load_file("src/doubles_collection.lua"))()


for _, joker in ipairs(joker_list) do
    local joker_path = "src/jokers/" .. joker .. ".lua"
    assert(SMODS.load_file(joker_path))()
end

for _, stake in ipairs(stakes_list) do
    local stake_path = "src/stakes/" .. stake .. ".lua"
    assert(SMODS.load_file(stake_path))()
end

assert(SMODS.load_file("src/loans_logic.lua"))()
assert(SMODS.load_file("src/loans_ui.lua"))()
assert(SMODS.load_file("src/horseman_warning.lua"))()

for _, blind in ipairs(blinds_list) do
    local blind_path = "src/blinds/" .. blind .. ".lua"
    assert(SMODS.load_file(blind_path))()
end 