if not SERVER then return end

-- Configuración
local LoadingURLs = {
    -- Por gamemode
    deathrun = {
        default = "https://loadingurl.guatonesmod.cl/deathrun/default",
        
        deathrun_chozo_ruins_ws = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_chozo_ruins_ws",
        deathrun_helix_b8 = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_helix_b8",
        deathrun_iceworld_final = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_iceworld_final",
        deathrun_marioworld_finalob = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_marioworld_finalob",
        deathrun_poolrooms_v6 = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_poolrooms_v6",
        deathrun_portal = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_portal",
        deathrun_prison_break_fixed = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_prison_break_fixed",
        deathrun_simpsons_finalfix = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_simpsons_finalfix",
        deathrun_undertale = "https://loadingurl.guatonesmod.cl/deathrun/deathrun_undertale",
        dr_minecraft_v1_2 = "https://loadingurl.guatonesmod.cl/deathrun/dr_minecraft_v1_2",
        dr_psykopat2_v2 = "https://loadingurl.guatonesmod.cl/deathrun/dr_psykopat2_v2",
        dr_psykopat_fix = "https://loadingurl.guatonesmod.cl/deathrun/dr_psykopat_fix",
    },

    guesswho = {
        default = "https://loadingurl.guatonesmod.cl/guesswho/default",
    },

    murder = {
        default = "https://loadingurl.guatonesmod.cl/murder/default",
    },

    prop_hunt = {
        default = "https://loadingurl.guatonesmod.cl/prop_hunt/default",
    },

    sandbox = {
        default = "https://loadingurl.guatonesmod.cl/sandbox/default",

        gm_construct = "https://loadingurl.guatonesmod.cl/sandbox/gm_construct",
        gm_flatgrass = "https://loadingurl.guatonesmod.cl/sandbox/gm_flatgrass",
        gm_deschool = "https://loadingurl.guatonesmod.cl/sandbox/gm_deschool",

    },

    stopitslender = {
        default = "https://loadingurl.guatonesmod.cl/stopitslender/default",
    },

    terrortown = {
        default = "https://loadingurl.guatonesmod.cl/terrortown/default",

        cs_assault = "https://loadingurl.guatonesmod.cl/terrortown/cs_assault",
        cs_compound = "https://loadingurl.guatonesmod.cl/terrortown/cs_compound",
        cs_havana = "https://loadingurl.guatonesmod.cl/terrortown/cs_havana",
        cs_italy = "https://loadingurl.guatonesmod.cl/terrortown/cs_italy",
        cs_militia = "https://loadingurl.guatonesmod.cl/terrortown/cs_militia",
        cs_office = "https://loadingurl.guatonesmod.cl/terrortown/cs_office",
        de_aztec = "https://loadingurl.guatonesmod.cl/terrortown/de_aztec",
        de_cbble = "https://loadingurl.guatonesmod.cl/terrortown/de_cbble",
        de_chateau = "https://loadingurl.guatonesmod.cl/terrortown/de_chateau",
        de_dust = "https://loadingurl.guatonesmod.cl/terrortown/de_dust",
        de_dust2 = "https://loadingurl.guatonesmod.cl/terrortown/de_dust2",
        de_inferno = "https://loadingurl.guatonesmod.cl/terrortown/de_inferno",
        de_nuke = "https://loadingurl.guatonesmod.cl/terrortown/de_nuke",
        de_piranesi = "https://loadingurl.guatonesmod.cl/terrortown/de_piranesi",
        de_port = "https://loadingurl.guatonesmod.cl/terrortown/de_port",
        de_prodigy = "https://loadingurl.guatonesmod.cl/terrortown/de_prodigy",
        de_tides = "https://loadingurl.guatonesmod.cl/terrortown/de_tides",
        de_train = "https://loadingurl.guatonesmod.cl/terrortown/de_train",

        gm_oxxo_redux = "https://loadingurl.guatonesmod.cl/terrortown/gm_oxxo_redux",

        ttt_67thway_v6 = "https://loadingurl.guatonesmod.cl/terrortown/ttt_67thway_v6",
        ttt_airship_toppat = "https://loadingurl.guatonesmod.cl/terrortown/ttt_airship_toppat",
        ttt_bikinibottom_v1c = "https://loadingurl.guatonesmod.cl/terrortown/ttt_bikinibottom_v1c",
        ttt_chaves_reborn = "https://loadingurl.guatonesmod.cl/terrortown/ttt_chaves_reborn",
        ttt_clue_se = "https://loadingurl.guatonesmod.cl/terrortown/ttt_clue_se",
        ttt_crossroads = "https://loadingurl.guatonesmod.cl/terrortown/ttt_crossroads",
        ttt_diescraper = "https://loadingurl.guatonesmod.cl/terrortown/ttt_diescraper",
        ttt_dolls = "https://loadingurl.guatonesmod.cl/terrortown/ttt_dolls",
        ttt_dolphins = "https://loadingurl.guatonesmod.cl/terrortown/ttt_dolphins",
        ttt_grovestreet_extended_v2 = "https://loadingurl.guatonesmod.cl/terrortown/ttt_grovestreet_extended_v2",
        ttt_just_a_completely_normal_office = "https://loadingurl.guatonesmod.cl/terrortown/ttt_just_a_completely_normal_office",
        ttt_minecraft_b5 = "https://loadingurl.guatonesmod.cl/terrortown/ttt_minecraft_b5",
        ttt_paradise_resort = "https://loadingurl.guatonesmod.cl/terrortown/ttt_paradise_resort",
        ttt_pcworld95_final = "https://loadingurl.guatonesmod.cl/terrortown/ttt_pcworld95_final",
        ttt_rooftops_2016_v1 = "https://loadingurl.guatonesmod.cl/terrortown/ttt_rooftops_2016_v1",
        ttt_simpsons_b2 = "https://loadingurl.guatonesmod.cl/terrortown/ttt_simpsons_b2",
        ttt_tokyodistrict = "https://loadingurl.guatonesmod.cl/terrortown/ttt_tokyodistrict",
        ttt_torre_entel = "https://loadingurl.guatonesmod.cl/terrortown/ttt_torre_entel",
        ttt_villageisland_mc = "https://loadingurl.guatonesmod.cl/terrortown/ttt_villageisland_mc",
    },

    thehidden = {
        default = "https://loadingurl.guatonesmod.cl/thehidden/default",
    },

    trashcompactor = {
        default = "https://loadingurl.guatonesmod.cl/trashcompactor/default",
    },

    youtoucheditlast = {
        default = "https://loadingurl.guatonesmod.cl/youtoucheditlast/default",
    },

    zombiesurvival = {
        default = "https://loadingurl.guatonesmod.cl/zombiesurvival/default",

        ze_crashbandicoot_v2 = "https://loadingurl.guatonesmod.cl/zombiesurvival/ze_crashbandicoot_v2",
        ze_death_star_escape_v4_3 = "https://loadingurl.guatonesmod.cl/zombiesurvival/ze_death_star_escape_v4_3",
        ze_isla_nublar_v3 = "https://loadingurl.guatonesmod.cl/zombiesurvival/ze_isla_nublar_v3",
        ze_italy_town_v3 = "https://loadingurl.guatonesmod.cl/zombiesurvival/ze_italy_town_v3",
        ze_ut2004_convoy_v4 = "https://loadingurl.guatonesmod.cl/zombiesurvival/ze_ut2004_convoy_v4",

        zs_hades3 = "https://loadingurl.guatonesmod.cl/zombiesurvival/zs_hades3",
        zs_krusty_krab_large_v5 = "https://loadingurl.guatonesmod.cl/zombiesurvival/zs_krusty_krab_large_v5",
        zs_snowy_castle = "https://loadingurl.guatonesmod.cl/zombiesurvival/zs_snowy_castle"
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
