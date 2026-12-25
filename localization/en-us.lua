return {
    descriptions = {
        Mod = {
            loansndebts = {
                name = "{C:money}Loans{} n' {C:red}Debts{}",
                text = {
                    "{C:attention}Vanilla+{} Mod with new Jokers, Stakes, and much more",
                    "Recommended Steamodded version: {C:attention}26.1223.0{}",
                    "Recommended to play in combination with {C:attention}Extra Credit{}",
                    "and {C:attention}Card Sleeves{}",
                    "Have Fun :)"
                }
            }
        },
        Joker = {
            j_lnd_cheating = {
                name = "Cheating",
                text = {
                    "Scored cards are {C:attention}shuffled{} back",
                    "into your deck instead of being discarded"
                }
            },
            j_lnd_bagofsand = {
                name = "Bag of Sand",
                text = {
                    "Swaps your {C:chips}Chips{} and {C:mult}Mult{}"
                }
            },
            j_lnd_shark = {
                name = "Shark",
                text = {
                    "At start of round, destroys the",
                    "{C:attention}leftmost{} or {C:attention}rightmost{} Joker",
                    "and gains {C:chips}+#2#{} Chips",
                    "Destroys itself after {C:attention}#3#{} rounds",
                    "without destroying a Joker",
                    "{C:inactive}(Inactive rounds: #4#/#3#){}",
                    "{C:inactive}(Currently {C:chips}+#1#{C:inactive} Chips){}",
                }
            },
            j_lnd_outlaw = {
                name = "Outlaw",
                text = {    
                    "Each {C:attention}numbered{} card",
                    "held in hand gives {C:chips}+#1#{} Chips"
                }
            },
            j_lnd_ballet = {
                name = "Ballet",
                text = {
                    "Consecutive played {C:attention}poker hands{} gains {X:mult,C:white}X#2#{} Mult",
                    "{C:inactive}(Max of {X:mult,C:white}X5{C:inactive} Mult)",
                    "Resets to {X:mult,C:white}X#2#{} Mult if a {C:attention}different hand{} is played",
                    "{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)",
                    "{C:inactive}(Current poker hand: #3#)"
                }
            },
            j_lnd_selfpity = {
                name = "Self Pity",
                text = {
                    "This Joker gains {X:mult,C:white}X#1#{} Mult",
                    "for each unique card played",
                    "{C:inactive}(Currently {X:mult,C:white}X#2#{C:inactive} Mult)"
                }
            },
            j_lnd_floppydisk = {
                name = "Floppy Disk",
                text = {
                    "After {C:attention}#2#{} rounds,",
                    "the {C:attention}first{} scoring card",
                    "will convert all cards {C:attention}held in hand{}",
                    "into copies of the first scoring card",
                    "{C:inactive}(Currently {C:attention}#1#{C:inactive}/#2#)"
                }
            },
            j_lnd_kane = {  
                name = "Kane",
                text = {
                    "{C:mult}+#1#{} Mult",
                    "{C:green}#2# in #3#{} chance to {C:attention}flip",
                    "and turn into {C:dark_edition}Lynch{}"
                }
            },
            j_lnd_starfish = {
                name = "Starfish's Pet",
                text = {
                    "{X:mult,C:white}X#1#{} Mult. Moves to a {C:attention}random{}",
                    "Joker slot at the start of each",
                    "round and every Joker {C:red}cannot be moved{}",
                    "until the round is finished",
                },
            },
            j_lnd_ram = {
                name = "RAM",
                text = {
                    "{C:attention}Tracks{} previously gained {C:mult}Mult{}",
                    "and {C:red}halves{} it as {C:attention}additional{} {C:mult}Mult{} on final hand of round",
                    "{C:inactive}(Currently {C:mult}#1#{C:inactive} accumulated {C:mult}Mult{C:inactive})",
                    "{C:inactive}(resets at the end of round){}"
                }
            },
            j_lnd_lynch = {
                name = "Lynch",
                text = {
                    "{X:mult,C:white}X#2#{} ~ {X:mult,C:white}X#1#{} Mult",
                    "{C:green}#3# in #4#{} chance to {C:attention}flip",
                    "and turn into {C:enhanced}Kane{}",
                }
            },
            j_lnd_vinyl = {
                name = "Vinyl",
                text = {
                    "{C:attention}5{} album covers, each with",
                    "its own effect at end of round",
                    "{C:inactive}(Press {C:attention}Switch{C:inactive} to change cover)",
                },
            },
            j_lnd_vinyl_1 = {
                name = "Vinyl",
                text = {
                    "At end of round, create",
                    "{C:attention}#1#{} {C:dark_edition}Negative{} {C:planet}Planet{} cards",
                    "{C:inactive}(Press {C:attention}Switch{C:inactive} to switch sides)",
                    "{s:0.6}BT - Ima",
                },
            },
            j_lnd_vinyl_2 = {
                name = "Vinyl",
                text = {
                    "At end of round, gain",
                    "a random {C:attention}Booster Tag{}",
                    "{C:inactive}(Press {C:attention}Switch{C:inactive} to switch sides)",
                    "{s:0.6}Sparklehorse - Vivadixiesubmarinetransmissionplot",
                },
            },
            j_lnd_vinyl_3 = {
                name = "Vinyl",
                text = {
                    "At end of round, create",
                    "{C:attention}#1#{} {C:dark_edition}Negative{} {C:tarot}Tarot{} cards",
                    "{C:inactive}(Press {C:attention}Switch{C:inactive} to switch sides)",
                    "{s:0.6}Queens of the Stone Age - ...Like Clockwork",
                },
            },
            j_lnd_vinyl_4 = {
                name = "Vinyl",
                text = {
                    "At end of round, gain a",
                    "random non-{C:attention}Booster{} {C:attention}Tag{}",
                    "{C:inactive}(Press {C:attention}Switch{C:inactive} to switch sides)",
                    "{s:0.6}Kraftwerk - Trans Europa Express",
                },
            },
            j_lnd_vinyl_5 = {
                name = "Vinyl",
                text = {
                    "At end of round, create a",
                    "{C:dark_edition}Negative{} {C:spectral}Spectral{} card",
                    "{C:inactive}(Press {C:attention}Switch{C:inactive} to switch sides)",
                    "{s:0.6}Massive Attack - Heligoland",
                },
            },
            j_lnd_tuna = {
                name = "Tuna",
                text = {
                    "{X:mult,C:white}X#2#{} Mult",
                    "{X:attention,C:white}X2{} prices in the shop",
                }
            },
            j_lnd_savinggrace = {
                name = "Saving Grace",
                text = {
                    "On your {C:attention}final hand{}, if your score is under {C:attention}#3#%{}",
                    "of the required score, gives {X:mult,C:white}X#1#{} Mult",
                    "and takes {C:money}$#2#{}",
                    "{C:inactive}(Can put you in debt)"
                }
            },
            j_lnd_digital = {
                name = "Digital",
                text = {
                    "{C:green}Leech{} records your played hand",
                    "{C:blue}Seed{} scores your recorded hand once",
                },
            },
            j_lnd_disillusion = {
                name = "Disillusion",
                text = {
                    "{C:green}#1# in #2#{} chance to {C:attention}Copy{} the ability",
                    "of Jokers on the {C:attention}3rd{} and {C:attention}5th{} Slot"
                }
            },
            j_lnd_maize = {
                name = "Maize",
                text = {
                    "{C:chips}#4#{} Chips",
                    "{C:green}#1# in #2#{} chance for {X:mult,C:white}X#3#{} Mult"
                }
            },
            j_lnd_insurancefraud = {
                name = "Insurance Fraud",
                text = {
                    {"{C:money}-$#3#{} and {C:mult}+#2#{} Mult",
                    "every time {C:money}Money{} is earned",
                    "{C:inactive}(Currently {C:mult}#1#{C:inactive} Mult)"}
                }
            },
            j_lnd_skinnyfists = {
                name = "Skinny Fists",
                text = {
                    "{C:green}#3# in #4#{} chance for played",
                    "cards to give {C:mult}+#5#{} Mult",
                    "{C:green}#1# in #2#{} chance to {C:attention}increase{}",
                    "it by {C:mult}+#6#{} Mult",
                    "{C:green}#7# in #8#{} chance to {C:attention}increase{}",
                    "the previous increasement by {X:mult,C:white}X#9#{} Mult",
                }
            },
            j_lnd_tephra = {
                name = "Tephra",
                text = {
                    "{C:attention}Bonus Cards{} are considered as {C:attention}Mult Cards{}",
                    "{C:attention}Mult Cards{} are considered as {C:attention}Bonus Cards{}"
                }
            },
            j_lnd_creepy = {
                name = "Joker?",
                text = {
                    "{C:chips}+#1#{} Chips",
                    "{C:chips}#2#{} Chips if played hand",
                    "contains a {C:attention}#3#"
                }
            },
            j_lnd_questjoker_digital_quest = {  
                name = "Quest Joker",
                text = {
                    "{C:attention}Quest:{} Score the card tagged {C:attention}?{} {C:attention}20{} times",
                    "{C:inactive}(Restarts if that card is destroyed){}",
                    "{C:inactive}(Progress: #1#/#2#){}",
                    "Creates a {C:legendary}Legendary{} {C:money}Loans{} {C:attention}&{} {C:red}Debts{} Joker",
                    "when completed",
                }
            },
            j_lnd_questjoker_cassette_quest = {
                name = "Quest Joker",
                text = {
                    "{C:attention}Quest:{} Finish {C:attention}8{} rounds in a row with",
                    "equal {C:blue}hands{} and {C:red}discards{} left {C:inactive}(above 0){}",
                    "{C:inactive}(Progress: #1#/#2#){}",
                    "Creates a {C:legendary}Legendary{} {C:money}Loans{} {C:attention}&{} {C:red}Debts{} Joker",
                    "when completed",
                }
            },
            j_lnd_questjoker_vinyl_quest = {
                name = "Quest Joker",
                text = {
                    "{C:attention}Quest:{} Sell {C:attention}50{}",
                    "{C:tarot}Tarot{} or {C:planet}Planet{} cards",
                    "{C:inactive}(Progress: #1#/#2#){}",
                    "Creates a {C:legendary}Legendary{} {C:money}Loans{} {C:attention}&{} {C:red}Debts{} Joker",
                    "when completed",
                }
            },
            j_lnd_questjoker_streaming_quest = {
                name = "Quest Joker",
                text = {
                    "{C:attention}Quest:{} Destroy {C:attention}20{} Jokers within {C:attention}9{} rounds",
                    "At end of round, destroys up to",
                    "{C:attention}3{} Jokers to the right",
                    "{C:inactive}(Progress: #1#/#2#){}",
                    "Creates a {C:legendary}Legendary{} {C:money}Loans{} {C:attention}&{} {C:red}Debts{} Joker",
                    "when completed",
                }
            },
            j_lnd_questjoker_cd_quest = {
                name = "Quest Joker",
                text = {
                    "{C:attention}Quest:{} Strip {C:attention}100{} Enhancements & Seals",
                    "from scored cards while {C:attention}Strip{} is active",
                    "{C:inactive}(Progress: #1#/#2#){}",
                    "Creates a {C:legendary}Legendary{} {C:money}Loans{} {C:attention}&{} {C:red}Debts{} Joker",
                    "when completed",
                }
            },
            j_lnd_nosramus = {
                name = "Nosramus",
                text = {
                    "If {C:attention}first hand{} of round has only",
                    "{C:attention}1{} card, add {C:dark_edition}Negative{} to it",
                    "and {C:red,E:2}destroy{} a random card {C:attention}held in hand{}"
                }
            },
            j_lnd_fragmented = {
                name = "Fragmented Joker",
                text = {
                    "{C:attention}Balances{} Chips and Mult",
                    "for each scoring card and",
                    "then gives {C:chips}#1#{} Chips",
                    "and {C:mult}#2#{} Mult",
                }
            },
            j_lnd_alittleman = {
                name = "A Little Man",
                text = {
                    "The {C:attention}rightmost{} card in hand is",
                    "counted as an additional card in {C:attention}scoring{}",
                    "{C:inactive}(Held in hand abilities are still functional)"
                }
            },
            j_lnd_ripper = {
                name = "Ripper",
                text = {
                    "Pay {C:money}$#2#{} to gain {C:mult}+#3#{} Mult",
                    "for your next hand",
                    "Can be paid multiple times",
                    "{C:inactive}(Currently {C:mult}+#1#{C:inactive} Mult)"
                }
            },
            j_lnd_ahouse = {
                name = "A House",
                text = {
                    "If played hand contains a {C:attention}#2#{},",
                    "{C:attention}retrigger{} the first scoring card {C:attention}#1#{} times",
                    "and {C:red}debuffs{} every other card used in scoring"
                }
            },
            j_lnd_conformist = {
                name = "Conformist",
                text = {
                    "{C:mult}+#1#{} Mult",
                    "{C:green}#2# in #3#{} chance after each {C:blue}hand{}",
                    "to enhance {C:attention}10{} random cards",
                    "in your deck with random",
                    "{C:attention}Enhancements{} and/or {C:attention}Seals{}",
                    "{C:red}self destructs{} right after",
                },
            },
            j_lnd_wholeworldwindow = {
                name = "Whole World Window",
                text = {
                    "If {C:attention}first hand{} of round has {C:attention}5{} scoring cards,",
                    "{C:red,E:2}deletes them{} and gain {X:mult,C:white}X#2#{} Mult",
                    "{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)"
                }
            },
            j_lnd_walktheline = {
                name = "Walk the Line",
                text = {
                    "Earn {C:money}$#1#{} for each hand played",
                    "if its score is between {C:attention}#3#%{} and",
                    "{C:attention}#4#%{} of the blind's required score,",
                    "otherwise {C:red}-$#2#{}",
                }
            },
            j_lnd_sevenleafjoke = {
                name = "Seven-Leaf Joker",
                text = {
                    "Played {C:attention}Lucky Cards{} have a",
                    "{C:green}#1# in #2#{} chance to create a random {C:tarot}Tarot{}",
                    "{C:green}#3# in #4#{} chance to create a random {C:spectral}Spectral{}",
                    "{C:green}#5# in #6#{} chance to get a {C:dark_edition}Negative Tag{}",
                    "{C:green}#7# in #8#{} chance to create a {C:dark_edition}Negative {C:attention}Blueprint{}"
                }
            },
            j_lnd_cd = {
                name = "CD",
                text = {
                    "Allows one additional {C:spectral}Seal{} or {C:tarot}Enhancement{}",
                    "on playing cards",
                    "{C:inactive}(Applying the same one twice makes a Double)"
                }
            },
            j_lnd_cassette = {
                name = "Cassette",
                text = {
                    "{C:attention}+0.1{} to every {C:attention}+{} or {C:attention}X{} value per point",
                    "Gains {C:attention}1{} point per hand and cards played",
                    "Winds back {C:attention}1{} point per discard",
                    "Jams for {C:attention}#3#{} hands past {C:attention}#1#{}",
                    "{C:inactive}(Currently {C:attention}+#2#{C:inactive})",
                },
            },
            j_lnd_streaming = {
                name = "Streaming",
                text = {
                    "{C:attention}+1{} retrigger to all scoring cards",
                    "per Joker to the {C:attention}right{}",
                    "{C:attention}+1{} retrigger to all cards held in hand",
                    "per Joker to the {C:attention}left{}",
                    "{C:inactive}(Currently {C:attention}+#1#{C:inactive} scoring, {C:attention}+#2#{C:inactive} held)",
                },
            },
        },
        Blind = {
             bl_lnd_death = {
                name = "Death",
                text = {
                    "Blind grows x100 after each",
                    "hand that fails to win",
                },
            },
            bl_lnd_famine = {
                name = "Famine",
                text = {
                    "Half of everything is",
                    "destroyed after each hand",
                },
            },
            bl_lnd_war = {
                name = "War",
                text = {
                    "Combines 8 random",
                    "Boss Blinds",
                },
            },
            bl_lnd_war_fight = {
                name = "War",
                text = {
                    "Combines 8 random",
                    "Boss Blinds",
                },
            },
            bl_lnd_conquest = {
                name = "Conquest",
                text = {
                    "Each +Mult loses 50",
                    "Each XMult loses 0.75",
                },
            },
        },
        Stake = {
            stake_lnd_loans = {
                name = "Loans",
                text = {
                    "Rerolls are split into {C:attention}3{} types",
                    "{C:attention}Common{}: normal cost, {C:attention}3{} per shop",
                    "{C:attention}Uncommon{}: {C:money}$25{}, {C:money}+$15{} per use, {C:attention}2{} per shop",
                    "{C:attention}Rare{}: {C:money}$50{}, {C:attention}1{} per shop",
                    "{s:0.8}Applies all previous Stakes",
                },
            },
            stake_lnd_debts = {
                name = "Debts",
                text = {
                    "{C:attention}Perishables{} won't appear in the shop",
                    "Every Non-{C:attention}Eternal{} Joker is now leased",
                    "{C:inactive,s:0.8}({C:attention,s:0.8}Rental{C:inactive,s:0.8} and after 5 rounds, debuffed until a fee",
                    "{C:inactive,s:0.8}has been paid. Prices are different for each rarity)",
                    "{C:attention}Eternals{} costs double the price",
                    "{s:0.8}Applies all previous Stakes",
                },
            },
            stake_lnd_liquidation = {
                name = "Liquidation",
                text = {
                    "Run takes {C:attention}16{} antes to win",
                    "{s:0.8}Applies all previous Stakes",
                },
            },
        },
        Other = {
            lnd_loans_sticker = {
                name = "Loans Sticker",
                text = {
                    "Used this Joker",
                    "to win on {C:attention}Loans{}",
                },
            },
            lnd_debts_sticker = {
                name = "Debts Sticker",
                text = {
                    "Used this Joker",
                    "to win on {C:attention}Debts{}",
                },
            },
            lnd_liquidation_sticker = {
                name = "Liquidation Sticker",
                text = {
                    "Used this Joker",
                    "to win on",
                    "{C:attention}Liquidation{}",
                },
            },
            lnd_sublease_info = {
                name = "Subleased",
                text = {
                    "{C:attention}#1#{} rounds left on lease",
                    "Costs {C:attention}half{} price",
                },
            },
            lnd_sublease_expired = {
                name = "Lease Expired",
                text = {
                    "This Joker is {C:red}debuffed{}",
                    "until it is {C:attention}renewed{}",
                },
            },
            lnd_double_gold = {
                name = "Platinum Card",
                text = {
                    "{C:money}$3{} if this card is held in hand at end of round",
                    "{C:attention}+0.5{} interest cap per",
                    "{C:attention}Double Gold{} card in deck",
                },
            },
            lnd_double_glass = {
                name = "Crystal Card",
                text = {
                    "{X:mult,C:white}X3{} Mult",
                    "{C:green}1 in 2{} chance to break",
                },
            },
            lnd_double_steel = {
                name = "Tungsten Card",
                text = {
                    "{X:mult,C:white}X#1#{} Mult while held in hand",
                    "{X:mult,C:white}+X0.1{} for each {C:attention}Steel{} or {C:attention}Tungsten{}",
                    "card in your full deck"
                },
            },
            lnd_double_wild = {
                name = "Chaos Card",
                text = {
                    "Can be used as any suit",
                    "Counts as {C:attention}every rank{} for",
                    "{C:attention}Joker{} effects", 
                },
            },
            lnd_double_bonus = {
                name = "Bonaza Card",
                text = {
                    "{C:chips}+30{} extra chips",
                    "{C:chips}+5{} Chips for each {C:attention}Bonus Card{}",
                    "in your full deck",
                    "{C:inactive}(Currently {C:chips}+#1#{C:inactive} Chips)"
                },
            },
            lnd_double_lucky = {
                name = "Blessed Card",
                text = {
                    "{C:green}#1# in 5{} chance for {C:mult}+20{} Mult",
                    "{C:green}#1# in 15{} chance to win {C:money}$20{}",
                    "{C:green}#1# in #2#{} chance for {X:mult,C:white}X2{} Mult",
                    "{C:green}#3# in #4#{} chance to create a {C:tarot}Tarot{} card",
                    "{C:green}#5# in #6#{} chance to create a {C:spectral}Spectral{} card",
                    "{C:green}#7# in #8#{} chance to {C:attention}retrigger{} this card",
                    "{C:green}#9# in #10#{} chance for all of the above",
                },
            },
            lnd_double_mult = {
                name = "Overdrive Card",
                text = {
                    "{C:mult}+4{} Mult",
                    "Played card permanently gains",
                    "{C:mult}+#1#{} Mult when scored"
                },
            },
            lnd_double_stone = {
                name = "Obsidian",
                text = {
                    "{C:green}#1# in #2#{} chance to force the effect of a random",
                    "{C:blue}Blueprintable{} Joker when scored"
                },
            },
            lnd_double_gold_seal = {
                name = "Gilded Seal",
                text = {
                    "Adds your current {C:money}money{} as {C:mult}Mult{}",
                    "when played, before scoring",
                    "{C:inactive}(Currently {C:mult}+#1#{C:inactive} Mult)",
                    "Earn {C:money}$3{} when this card is played and scores"
                },
            },
            lnd_double_red_seal = {
                name = "Crimson Seal",
                text = {
                    "{C:attention}Replays{} the entirety of the card",
                },
            },
            lnd_double_purple_seal = {
                name = "Violet Seal",
                text = {
                    "{C:green}#1# in #2#{} chance to create a",
                    "{C:spectral}Spectral{} card when discarded",
                    "{C:inactive}(Must have room)",
                },
            },
            lnd_double_blue_seal = {
                name = "Cobalt Seal",
                text = {
                    "Upgrade last played hand in round 3 times",
                },
            },
        },
    },
    misc = {
            labels = {
                lnd_leased = "Leased",
            },
            dictionary = {
                k_lnd_jammed = "Jammed",
                k_lnd_tape_jam = "Jammed!",
                k_lnd_tape_reset = "Reset!",
                k_lnd_recorded = "Recorded!",
                k_lnd_seeding = "Seeding!",
                b_lnd_active = "(active!)",
                b_lnd_leech = "Leech",
                b_lnd_seed = "Seed",
                b_lnd_doubles          = "Doubles",
                lnd_doubles_empty      = "No Doubles discovered yet",
                b_lnd_doubles_locked   = "???",
                b_lnd_doubles_enh      = "Enhancements",
                b_lnd_doubles_seal     = "Seals",
                lnd_doubles_locked     = "There's something you haven't discovered...",
                lnd_war_unknown        = "???",
                lnd_horseman_warning_1 = "A HORSEMAN",
                lnd_horseman_warning_2 = "IS ARRIVING",
                lnd_war_ui_title       = "The blinds will be:",
                lnd_war_ui_view        = "View Blinds",
                lnd_war_debuff_psychic = "Must play 5 cards",
                lnd_war_debuff_mouth   = "Play only 1 hand type this round",
                lnd_war_debuff_eye     = "No repeat hand types this round",
                lnd_war_debuff_generic = "Hand not allowed",
            },
    },
}
