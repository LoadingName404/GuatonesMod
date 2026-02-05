if not SERVER then return end

-- =========================================================
-- 1. WORKSHOP GLOBAL (siempre se descarga)
-- =========================================================

local WORKSHOP_GLOBAL = {
    -- Skins / modelos base
    "3501432330","3107587624","3408136509","3164461915","3225472843","2832603003","3043216530","3271190159","3330547360","3589588791","685967716","3261994452","2983548118","2599659126","3442916489","3339300694","2744431358","2821092011","3602175446","3503944873","2909806494","3306508949","3163908850","3164587126","3633925831","3361691203","3036535599","3090820811","3036509178","3567801669","3195219743","2041975232","2847054853","3463569784","3606486740","2860449150","2467013402","1705770256","3242632701","2790767563","3431254772","3369774144","3448004915","3494100922","3513739317","2819001127","3496579434","783517400","2122451054","2090112399","2102460252","2139142182","3043596483","3249363824","3399243706","3404610863","3409488818","3487036569","3487161618","3526905987","3539828363","3656286258","3657004897","3659582996",
    -- Addons para evitar errores
    "1987521428", --mighty foot engaged
    "2916561591", --[wOS] DynaBase - Dynamic Animation Manager
    "3656974264", --VManip Server Patch
    "2155841271", --[VManip] Contextual Animations
    "3567487307", --[ActMod] More Emotes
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
    ["stopitslender"] = {
        "171728689",
    },

    ["prop_hunt"] = {
        "1754658833",
    },

    ["thehidden"] = {
        "443458575",
    },

    ["zombiesurvival"] = {
        "105462463",
    },

    ["guesswho"] = {
        "480998235",
    },
}

local gm = engine.ActiveGamemode()
local listaGM = WORKSHOP_POR_GAMEMODE[gm]

if listaGM then
    for _, id in ipairs(listaGM) do
        resource.AddWorkshop(id)
    end
end
