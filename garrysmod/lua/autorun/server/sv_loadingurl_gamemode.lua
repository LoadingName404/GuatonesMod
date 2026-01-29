if not SERVER then return end

local BASE_URL = "https://loadingurl.guatonesmod.cl"

local function SetLoadingURL()
    local gamemode = engine.ActiveGamemode()
    local map = game.GetMap()

    -- URL principal por mapa
    local url_map = string.format("%s/%s/%s", BASE_URL, gamemode, map)
    local url_gm_default = string.format("%s/%s/default", BASE_URL, gamemode)
    local url_global_default = string.format("%s/default", BASE_URL)

    -- Por defecto asumimos mapa
    local final_url = url_map

    -- Seteamos primero mapa
    RunConsoleCommand("sv_loadingurl", final_url)

    print("[LoadingURL] Intentando mapa:", final_url)
    print("[LoadingURL] Fallback GM:", url_gm_default)
    print("[LoadingURL] Fallback global:", url_global_default)
end

hook.Add("InitPostEntity", "SetDynamicLoadingURL", SetLoadingURL)
hook.Add("PostCleanupMap", "SetDynamicLoadingURL_Cleanup", SetLoadingURL)
