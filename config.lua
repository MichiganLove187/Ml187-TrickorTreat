Config = {}

Config.Enabled = true
Config.HalloweenSeason = true

-- House Settings
Config.Houses = {
    [1] = {
        doorLocation = vector4(100.95, -1912.11, 21.41, 330.67),
        npcSpawn = vector4(100.95, -1912.11, 21.41, 162.71),
        model = "a_m_m_eastsa_02"
    },
    [2] = {
        doorLocation = vector4(118.35, -1921.01, 21.32, 228.82),
        npcSpawn = vector4(118.08, -1920.79, 21.32, 49.78),
        model = "a_f_m_eastsa_01"
    },
    [3] = {
        doorLocation = vector4(126.75, -1930.02, 21.38, 199.7),
        npcSpawn = vector4(126.78, -1930.09, 21.38, 18.89),
        model = "a_m_m_hillbilly_01"
    },
    [4] = {
        doorLocation = vector4(114.34, -1961.2, 21.33, 200.13),
        npcSpawn = vector4(114.37, -1961.24, 21.33, 13.73),
        model = "a_f_m_tourist_01"
    },
    [5] = {
        doorLocation = vector4(85.89, -1959.7, 21.12, 239.38),
        npcSpawn = vector4(85.97, -1959.75, 21.12, 49.1),
        model = "a_m_m_og_boss_01"
    },
    [6] = {
        doorLocation = vector4(76.36, -1948.11, 21.17, 45.59),
        npcSpawn = vector4(76.29, -1948.1, 21.17, 233.68),
        model = "a_m_m_og_boss_01"
    },
    [7] = {
        doorLocation = vector4(56.55, -1922.81, 21.91, 136.2),
        npcSpawn = vector4(56.55, -1922.82, 21.91, 313.21),
        model = "a_m_m_og_boss_01"
    },
    [8] = {
        doorLocation = vector4(38.98, -1911.48, 21.95, 55.89),
        npcSpawn = vector4(38.96, -1911.5, 21.95, 222.25),
        model = "a_m_m_og_boss_01"
    },
    [9] = {
        doorLocation = vector4(54.38, -1873.09, 22.81, 313.97),
        npcSpawn = vector4(54.43, -1873.04, 22.81, 115.66),
        model = "a_m_m_og_boss_01"
    },
    [10] = {
        doorLocation = vector4(23.31, -1896.57, 22.97, 140.31),
        npcSpawn = vector4(23.24, -1896.69, 22.97, 318.11),
        model = "a_m_m_og_boss_01"
    },
    [11] = {
        doorLocation = vector4(46.11, -1864.22, 23.28, 311.07),
        npcSpawn = vector4(46.11, -1864.21, 23.28, 125.01),
        model = "a_m_m_og_boss_01"
    },
    [12] = {
        doorLocation = vector4(5.3, -1884.26, 23.7, 225.45),
        npcSpawn = vector4(5.33, -1884.26, 23.7, 52.74),
        model = "a_m_m_og_boss_01"
    },
    [13] = {
        doorLocation = vector4(29.99, -1854.7, 24.07, 221.71),
        npcSpawn = vector4(30.02, -1854.74, 24.07, 30.9),
        model = "a_m_m_og_boss_01"
    },
    [14] = {
        doorLocation = vector4(-4.74, -1872.13, 24.15, 225.9),
        npcSpawn = vector4(-4.7, -1872.18, 24.15, 29.37),
        model = "a_m_m_og_boss_01"
    },
    [15] = {
        doorLocation = vector4(-20.44, -1859.0, 25.41, 235.13),
        npcSpawn = vector4(-20.42, -1858.98, 25.41, 61.03),
        model = "a_m_m_og_boss_01"
    },
    [16] = {
        doorLocation = vector4(-34.23, -1847.03, 26.19, 47.39),
        npcSpawn = vector4(-34.26, -1847.03, 26.19, 227.03),
        model = "a_m_m_og_boss_01"
    }

}

-- Trick or Treat Settings
Config.Cooldown = 30000 -- 30 seconds cooldown between houses
Config.TrickChance = 0.4 -- 40% chance for trick
Config.MaxCandiesPerHouse = 3

-- Candy Types
Config.Candies = {
    ["regular_candy"] = { name = "Regular Candy", value = 1, chance = 0.5 },
    ["chocolate_bar"] = { name = "Chocolate Bar", value = 2, chance = 0.3 },
    ["special_candy"] = { name = "Special Candy", value = 5, chance = 0.15 },
    ["golden_candy"] = { name = "Golden Candy", value = 10, chance = 0.05 }
}

-- Trick Types
Config.Tricks = {
    ["clown_attack"] = { 
        name = "Killer Clown Attack", 
        chance = 0.2,
        clowns = {
            { model = "s_m_y_clown_01", weapon = "weapon_pistol" },
            { model = "s_m_y_clown_01", weapon = "weapon_smg" }
        }
    },
    ["jumpscare_ghost"] = {
        name = "Ghost Jump Scare",
        chance = 0.15,
        model = "u_m_y_imporage",
        screenEffect = "DeathFailOut",
        spawnBehindPlayer = true
    },
    ["jumpscare_scream"] = {
        name = "Scream Jump Scare",
        chance = 0.15,
        screenEffect = "DrugsMichaelAliensFight",
        flashEffect = true
    },
    ["sudden_clown"] = {
        name = "Sudden Clown Appearance",
        chance = 0.1,
        model = "s_m_y_clown_01",
        spawnInFace = true
    },
    ["bad_candy"] = { 
        name = "Bad Candy", 
        chance = 0.15,
        healthLoss = 30,
        message = "That candy was poisoned! You feel sick..."
    },
    ["spooky_effect"] = { 
        name = "Spooky Visual Effect", 
        chance = 0.1,
        effect = "DrugsMichaelAliensFight",
        duration = 30000
    },
    ["police_report"] = { 
        name = "False Police Report", 
        chance = 0.1,
        wantedLevel = 2
    },
    ["item_loss"] = { 
        name = "Item Theft", 
        chance = 0.05,
        message = "A spooky ghost stole some of your cash!",
        cashLoss = 500
    }
}

-- Candy Shop NPC
Config.CandyShop = {
    npcLocation = vector4(213.37, -809.91, 31.01, 327.56),
    npcModel = "u_m_y_zombie_01",
    npcName = "Spooky Sam"
}

-- Candy Shop Rewards
Config.Rewards = {
    {
        name = "Small Halloween Bag",
        cost = 250,
        items = {
            { name = "weapon_t1911", label = "1911", amount = 1 },
            { name = "pistol_ammo", label = "Pistol Ammo", amount = 15 },
            { name = "drug_meth", label = "Meth", amount = 350 },
            { name = "mw_key", label = "Money Wash Key", amount = 1 }
        }
    },
    {
        name = "Medium Halloween Bag",
        cost = 500,
        items = {
            { name = "weapon_tec9s", label = "Tec 9", amount = 15},
            { name = "smg_ammo", label = "SMG Ammo", amount = 15 },
            { name = "lean", label = "Lean", amount = 350 },
            { name = "mw_key", label = "Money Wash Key", amount = 1 }
        }
    },
    {
        name = "Large Halloween Bag",
        cost = 750,
        items = {
            { name = "weapon_m500", label = "Shotgun m 500", amount = 1 },
            { name = "shotgun_ammo", label = "Shotgun Ammo", amount = 20 },
            { name = "cokebaggy", label = "Bag of Coke", amount = 350 },
            { name = "mw_key", label = "Money Wash Key", amount = 1 }
        }
    },
    {
        name = "Ultimate Halloween Bag",
        cost = 1000,
        items = {
            { name = "weapon_redm4a1", label = "Red M4A1", amount = 1 },
            { name = "rifle_ammo", label = "Rifle Ammo", amount = 25 },
            { name = "blacktarheroin", label = "Black Tar Heroin", amount = 350 },
            { name = "mw_key", label = "Money Wash Key", amount = 1 }
        }
    }
}

Config.Messages = {
    knock_door = "Knocking on door...",
    receiving_treat = "Trick or Treat! Receiving candy...",
    tricked = "TRICKED! Something spooky happens...",
    cooldown = "You need to wait before trick or treating again!",
    no_houses = "No houses available for trick or treating!"
}