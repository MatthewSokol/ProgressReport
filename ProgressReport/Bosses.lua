-- The last boss of each dungeon and raid, by the name the game shows (English). Killing it counts as
-- clearing that instance. Every boss killed in a raid also counts as a raid kill, listed or not.
local _, ns = ...

ns.LAST_BOSSES = {
  -- Dungeons
  ["Bazzalan"] = { "Ragefire Chasm", "party" },
  ["Mutanus the Devourer"] = { "Wailing Caverns", "party" },
  ["Edwin VanCleef"] = { "The Deadmines", "party" },
  ["Archmage Arugal"] = { "Shadowfang Keep", "party" },
  ["Aku'mai"] = { "Blackfathom Deeps", "party" },
  ["Bazil Thredd"] = { "The Stockade", "party" },
  ["Mekgineer Thermaplugg"] = { "Gnomeregan", "party" },
  ["Charlga Razorflank"] = { "Razorfen Kraul", "party" },
  ["Bloodmage Thalnos"] = { "Scarlet Monastery: Graveyard", "party" },
  ["Arcanist Doan"] = { "Scarlet Monastery: Library", "party" },
  ["Herod"] = { "Scarlet Monastery: Armory", "party" },
  ["High Inquisitor Whitemane"] = { "Scarlet Monastery: Cathedral", "party" },
  ["Amnennar the Coldbringer"] = { "Razorfen Downs", "party" },
  ["Archaedas"] = { "Uldaman", "party" },
  ["Chief Ukorz Sandscalp"] = { "Zul'Farrak", "party" },
  ["Princess Theradras"] = { "Maraudon", "party" },
  ["Shade of Eranikus"] = { "Sunken Temple", "party" },
  ["Emperor Dagran Thaurissan"] = { "Blackrock Depths", "party" },
  ["Overlord Wyrmthalak"] = { "Lower Blackrock Spire", "party" },
  ["General Drakkisath"] = { "Upper Blackrock Spire", "party" },
  ["Alzzin the Wildshaper"] = { "Dire Maul: East", "party" },
  ["Prince Tortheldrin"] = { "Dire Maul: West", "party" },
  ["King Gordok"] = { "Dire Maul: North", "party" },
  ["Balnazzar"] = { "Stratholme: Live", "party" },
  ["Baron Rivendare"] = { "Stratholme: Undead", "party" },
  ["Darkmaster Gandling"] = { "Scholomance", "party" },
  -- Raids
  ["Ragnaros"] = { "Molten Core", "raid" },
  ["Onyxia"] = { "Onyxia's Lair", "raid" },
  ["Nefarian"] = { "Blackwing Lair", "raid" },
  ["Hakkar"] = { "Zul'Gurub", "raid" },
  ["Ossirian the Unscarred"] = { "Ruins of Ahn'Qiraj", "raid" },
  ["C'Thun"] = { "Temple of Ahn'Qiraj", "raid" },
  ["Kel'Thuzad"] = { "Naxxramas", "raid" },
}

-- Outdoor raid bosses: a kill counts as a raid kill (they have no instance to clear).
ns.WORLD_BOSSES = {
  ["Azuregos"] = true, ["Lord Kazzak"] = true, ["Ysondre"] = true,
  ["Lethon"] = true, ["Emeriss"] = true, ["Taerar"] = true,
}

-- Icons for each kind of win (all from the original game, so every client has them).
ns.ICONS = {
  level = "Interface\\Icons\\Spell_Holy_HolyBolt",
  max = "Interface\\Icons\\Spell_Holy_PowerInfusion",
  clear = "Interface\\Icons\\INV_Misc_Key_03",
  raid = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
  skill = "Interface\\Icons\\INV_Misc_Gear_01",
  gold = "Interface\\Icons\\INV_Misc_Coin_01",
  rep = "Interface\\Icons\\INV_Shirt_GuildTabard_01",
  snap = "Interface\\Icons\\INV_Misc_Spyglass_02",
  quest = "Interface\\Icons\\INV_Misc_Note_01",
  attune = "Interface\\Icons\\INV_Misc_Key_14",
}
