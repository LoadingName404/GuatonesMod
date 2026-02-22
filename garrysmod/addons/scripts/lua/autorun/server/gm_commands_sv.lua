if not SERVER then return end

util.AddNetworkString("GM_ExecCommands")

--Si bien los ajustes generales se repiten para todos los gamemodes, NO hay que colocarlos en server.cfg, ya que necesitan distintos valores dependiendo de que gamemode se esta jugando

-- Configuración por gamemode
local gmCommands = {
    deathrun = {
        --ajustes generales
        "gib_aq_enable 1",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 0",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 30",
        "vault_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 800",
        "sv_airaccelerate 0",

        --exclusivo del gm
        "deathrun_round_limit 5",
    },

    extremefootballthrowdown = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 1",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 0",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "vault_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    guesswho = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 0",
        "mf_enabled 0",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    hideandseek = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    melonbomber = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 0",
        "mf_enabled 0",
        "vault_enabled 0",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "mb_round_limit 7",
    },

    murder = {
        --ajustes generales
        "gib_aq_enable 1",
        "d_walldamage_enabled 1",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "mu_language spanish",
    },

    prop_hunt = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 0",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 10",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    sandbox = {
        --ajustes generales
        "gib_aq_enable 1",
        "d_walldamage_enabled 1",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 50",
        "vault_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivos del gm
        "sbox_noclip 0",
        "sbox_godmode 1",
        "sbox_playershurtplayers 1",
    },

    stopitslender = {
        --ajustes generales
        "gib_aq_enable 1",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 0",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    stopitslenderprxe = {
        --ajustes generales
        "gib_aq_enable 1",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 0",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "slender_surprisemode 1",
        
    },

    terrortown = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 1",
        "dph_sv_crouchjump_fix 1",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 32",
        "vault_enabled 1",
        --"proximity_deadtalk 0", desactivado por codigo
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "ttt_time_limit_minutes 30",
        "ttt_language Español",
        "ttt_lang_serverdefault Español",
        "ttt_locational_voice 1",
        "ttt_postround_dm 1",
        "ttt_playercolor_mode 2",

        ----karma
        "ttt_karma 1",
        "ttt_karma_strict 1",
        "ttt_karma_ratio 0.0015",
        "ttt_karma_starting 900",
        "ttt_karma_max 1100",
        "ttt_karma_kill_penalty 35",
        "ttt_karma_round_increment 5",
        "ttt_karma_clean_bonus 25",
        "ttt_karma_low_ban_minutes 15",
        "ttt_karma_persist 0",
        "ttt_karma_strict 1",
    },

    thehidden = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 30",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    trashcompactor = {
        --ajustes generales
        "gib_aq_enable 1",
        "d_walldamage_enabled 1",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 32",
        "vault_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    youtoucheditlast = {
        --ajustes generales
        "gib_aq_enable 1",
        "d_walldamage_enabled 1",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 30",
        "vault_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    zombiesurvival = {
        --ajustes generales
        "gib_aq_enable 0",
        "d_walldamage_enabled 0",
        "dph_sv_crouchjump_fix 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 16",
        "mf_maxdamage 32",
        "vault_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "zs_roundlimit 7",
        "zs_timelimit 30",
    },
}

-- NUEVO: Configuración por mapa
local mapCommands = {
    eft_genesis_v2 = {
        "eft_scorelimit 1",
    },

    eft_oasis_v2 = {
        "eft_scorelimit 2",
    },

    eft_soccer_b4 = {
        "eft_scorelimit 7",
    },
}

-- función para ejecutar comandos
local function RunCommandList(cmds, sourceName, sourceType)

    if not cmds then return end

    print("[GM Commands] Aplicando configuración de "..sourceType..": "..sourceName)

    for _, cmd in ipairs(cmds) do

        local args = string.Explode(" ", cmd)
        local convar = table.remove(args, 1)

        RunConsoleCommand(convar, unpack(args))

    end

end

local function ApplyGamemodeAndMapCommands()

    local gm = engine.ActiveGamemode()
    local map = game.GetMap()

    local gmCmds = gmCommands[gm]
    local mapCmds = mapCommands[map]

    if not gmCmds then
        print("[GM Commands] No hay configuración para gamemode:", gm)
    else
        RunCommandList(gmCmds, gm, "gamemode")
    end

    if not mapCmds then
        print("[GM Commands] No hay configuración para mapa:", map)
    else
        RunCommandList(mapCmds, map, "mapa")
    end

end

hook.Add("Initialize", "GM_ApplyCommands_OnInit", ApplyGamemodeAndMapCommands)
hook.Add("OnGamemodeLoaded", "GM_ApplyCommands_OnGamemodeLoad", ApplyGamemodeAndMapCommands)
