if not SERVER then return end

util.AddNetworkString("GM_ExecCommands")

--Si bien los ajustes generales se repiten para todos los gamemodes, NO hay que colocarlos en server.cfg, ya que necesitan distintos valores dependiendo de que gamemode se esta jugando

-- Configuración por gamemode
local gmCommands = {
    deathrun = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "proximity_deadtalk 1",
        "sv_gravity 800",
        "sv_airaccelerate 0",

        --exclusivo del gm
        "deathrun_round_limit 10",
    },

    guesswho = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 35",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    murder = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "mu_language spanish",
    },

    prop_hunt = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    sandbox = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 35",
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
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    terrortown = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 35",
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
        "mf_mindamage 0",
        "mf_maxdamage 35",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    trashcompactor = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    youtoucheditlast = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 35",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    zombiesurvival = {
        --ajustes generales
        "mf_mindamage 0",
        "mf_maxdamage 35",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "zs_roundlimit 7",
        "zs_timelimit 30",
    },
}

local function ApplyGamemodeCommands()
    local gm = engine.ActiveGamemode()
    local cmds = gmCommands[gm]

    if not cmds then
        print("[GM Commands] No hay configuración para:", gm)
        return
    end

    print("[GM Commands] Aplicando configuración para:", gm)

    for _, cmd in ipairs(cmds) do
        local args = string.Explode(" ", cmd)
        local convar = table.remove(args, 1)
        RunConsoleCommand(convar, unpack(args))
    end
end

hook.Add("Initialize", "GM_ApplyCommands_OnInit", ApplyGamemodeCommands)
hook.Add("OnGamemodeLoaded", "GM_ApplyCommands_OnGamemodeLoad", ApplyGamemodeCommands)
