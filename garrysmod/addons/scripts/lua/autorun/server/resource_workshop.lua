if not SERVER then return end

-- =========================================================
-- 1. WORKSHOP GLOBAL (siempre se descarga)
-- =========================================================

local WORKSHOP_GLOBAL = {
    -- Skins / modelos base
    "3681947708", --Pack PlayerModels para GuatonesMod
    
    -- Addons para evitar errores
    "3670984537", --SVGibs
    "2916561591", --[wOS] DynaBase - Dynamic Animation Manager
    "3776004554", --FPBody
    "3656974264", --VManip Server Patch
    "2155841271", --[VManip] Contextual Animations
    "3728779375", --GuatonesMod ActMod - Content
    "3682041393", --Expansion pack
    "3567487307", --More Emotes
}

for _, id in ipairs(WORKSHOP_GLOBAL) do
    resource.AddWorkshop(id)
end


-- =========================================================
-- 2. WORKSHOP POR MAPA
-- =========================================================

local WORKSHOP_POR_MAPA = {
    ["freddys"] = {
        "300674206",
    },

    ["cinema_theatron"] = {
        "119060917",
    },
}

local mapaActual = game.GetMap()
local listaMapa = WORKSHOP_POR_MAPA[mapaActual]

if listaMapa then
    for _, id in ipairs(listaMapa) do
        resource.AddWorkshop(id)
    end
end


-- =========================================================
-- 3. WORKSHOP POR GAMEMODE
-- =========================================================

local WORKSHOP_POR_GAMEMODE = {
    ["cinema_modded"] = {
        "2419005587",
    },

    ["driveandseek"] = {
        "3253497094",
    },

    ["extremefootballthrowdown"] = {
        "104625632",
    },

    ["hlrally"] = {
        "771487490", --[simfphys] LUA Vehicles - Base
        "482124254", --Williams FW14 F1 [simfphys Update 2017-07-09]
        "458317267", --1986 Lotus 98T F1 [simfphys Update 2017-07-16]
    },

    ["lidar"] = {
        "2813176307",
    },

    ["melonbomber"] = {
        "237537750",
    },

    ["murder"] = {
        "187073946",
    },

    ["prop_hunt"] = {
        "1754658833",
    },

    ["terrortown"] = {
        "3683632559", --[TTT] Classic Weapons Remake
        "3645559575", --TTT Weapon Collection en Español
        "3741378144", --TTT SCP Weapons Collection en Español
        "3746290364", --[TTT] Spectator Deathmatch
    },

    ["thehidden"] = {
        "443458575",
    },

    ["trashcompactor"] = {
        "495998201",
    },

    ["sledbuild"] = {
        "3807385276",
    },

    ["youtoucheditlast"] = {
        "447829341",
    },

    ["zombiesurvival"] = {
        "105462463",
        "2558107929", --ZS New Viewmodels By Fresco
    },
}

local gm = engine.ActiveGamemode()
local listaGM = WORKSHOP_POR_GAMEMODE[gm]

if listaGM then
    for _, id in ipairs(listaGM) do
        resource.AddWorkshop(id)
    end
end
