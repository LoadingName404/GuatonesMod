if not SERVER then return end

-- Configuración
local LoadingURLs = {
    -- Por gamemode
    deathrun = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/deathrun/default.jpg",
    },

    guesswho = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/guesswho/default.jpg",
    },

    murder = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/murder/default.jpg",
    },

    prop_hunt = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/prop_hunt/default.jpg",
    },

    sandbox = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/sandbox/default.jpg",

        gm_construct = "https://fastdl.guatonesmod.cl/loadingurl/sandbox/gm_construct.jpg",
        gm_flatgrass = "https://fastdl.guatonesmod.cl/loadingurl/sandbox/gm_flatgrass.jpg",
        gm_deschool = "https://fastdl.guatonesmod.cl/loadingurl/sandbox/gm_deschool.jpg",

    },

    stopitslender = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/stopitslender/default.jpg",
    },

    terrortown = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/terrortown/default.jpg",

        ttt_clue_se = "https://fastdl.guatonesmod.cl/loadingurl/terrortown/ttt_clue_se.jpg",
        ttt_paradise_resoirt = "https://fastdl.guatonesmod.cl/loadingurl/terrortown/ttt_paradise_resort.jpg",
        ttt_minecraft_b5 = "https://fastdl.guatonesmod.cl/loadingurl/terrortown/ttt_minecraft_b5.jpg",
    },

    thehidden = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/thehidden/default.jpg",
    },

    trashcompactor = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/trashcompactor/default.jpg",
    },

    youtoucheditlast = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/youtoucheditlast/default.jpg",
    },

    zombiesurvival = {
        default = "https://fastdl.guatonesmod.cl/loadingurl/zombiesurvival/default.jpg",
    },


}

-- Fallback global
local FALLBACK_URL = "https://fastdl.guatonesmod.cl/GunsNRoses/DSC00231_upscayl_1x_upscayl-standard-4x.png"

local function SetLoadingURL()
    local gamemode = engine.ActiveGamemode()
    local map = game.GetMap()

    local url = FALLBACK_URL

    if LoadingURLs[gamemode] then
        url = LoadingURLs[gamemode].default or url

        if LoadingURLs[gamemode][map] then
            url = LoadingURLs[gamemode][map]
        end
    end

    RunConsoleCommand("sv_loadingurl", url)
    print("[LoadingURL] Gamemode:", gamemode, "Map:", map)
    print("[LoadingURL] URL:", url)
end

-- Se ejecuta cuando el mapa ya está inicializado
hook.Add("InitPostEntity", "SetDynamicLoadingURL", SetLoadingURL)

-- Seguridad extra para cambios de mapa
hook.Add("PostCleanupMap", "SetDynamicLoadingURL_Cleanup", SetLoadingURL)
