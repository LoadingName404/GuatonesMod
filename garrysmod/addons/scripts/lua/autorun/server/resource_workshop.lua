if not SERVER then return end

-- =========================================================
-- 1. WORKSHOP GLOBAL (siempre se descarga)
-- =========================================================

local WORKSHOP_GLOBAL = {
    -- Skins / modelos base
    --"3501432330","3107587624","3408136509","3164461915","3225472843","2832603003","3271190159","3330547360","3589588791","685967716","3261994452","2983548118","2599659126","3442916489","3339300694","2744431358","2821092011","3602175446","2909806494","3306508949","3163908850","3164587126","3633925831","3361691203","3036535599","3090820811","3036509178","3567801669","3195219743","2041975232","2847054853","3463569784","3606486740","2860449150","1705770256","3242632701","2790767563","3431254772","3369774144","3448004915","3494100922","3513739317","2819001127","3496579434","783517400","2122451054","2090112399","2102460252","2139142182","3043596483","3249363824","3399243706","3404610863","3487036569","3487161618","3526905987","3539828363","3656286258","3657004897","3616379468","295788137","1681808428","3034065408","2974703699","3119929943","2948284335","3141051106","3130831796","3105293995","3662722338","2773228789","2171675725","3308382517","3638730160","713965272","2738643862","3495178291","2041292605","3335944303","3266622156","3563000647","3488280661","1661477634","1815401058","1709820496","1702626453","3386550524",
    "3681947708","727277546","3689641554","3609824423","3488469457","284338248",
    
    -- Addons para evitar errores
    "3662320579", --MRFE
    "3664682064", --Advanced Vaulting
    "3670984537", --SVGibs
    "2916561591", --[wOS] DynaBase - Dynamic Animation Manager
    "3656974264", --VManip Server Patch
    "2155841271", --[VManip] Contextual Animations
    "3683632559", --[TTT] Classic Weapons Remake

    --Emotes (el lua del ActMod ya trae para instalarse junto al AM4, pero se deja aqui tambien como fallback)
    "2538387266", -- ActMod
    "2615656036", -- Base Anim-AM4
    "3567487307", --More Emotes
    "3661114195", --5x30
    "3576055105", --Ultimate Animation Pack
    "3621324076", --ARTIST EMOTE PACK!
    "3683359035", --ARTIST EMOTE PACK 2!
    "3682041393", --Expansion pack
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

    ["hideandseek"] = {
        "266512527",
    },

    ["hlrally"] = {
        "771487490",
        "482124254",
        "458317267",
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

    ["stopitslender"] = {
        "171728689",
    },

    ["thehidden"] = {
        "443458575",
    },

    ["trashcompactor"] = {
        "495998201",
    },

    ["youtoucheditlast"] = {
        "447829341",
    },

    ["zombiesurvival"] = {
        "105462463",
    },
}

local gm = engine.ActiveGamemode()
local listaGM = WORKSHOP_POR_GAMEMODE[gm]

if listaGM then
    for _, id in ipairs(listaGM) do
        resource.AddWorkshop(id)
    end
end
