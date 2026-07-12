if not SERVER then return end

-- =====================================================
-- Sistema de Configuración Automática por Gamemode y Mapa
-- =====================================================

local alreadyApplied = false

-- =====================================================
-- Configuración por Gamemode
-- =====================================================

local gmCommands = {

    cinema_modded = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 1",
        "mf_enabled 0",
        "vault_enabled 0",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    deathrun = {
        --"gib_aq_enable 1", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 30",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 800",
        "sv_airaccelerate 0",

        --exclusivo del gm
        "deathrun_round_limit 7",
    },

    driveandseek = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 1",
        "dph_sv_dynamicheight 0",
        "push_enabled 0",
        "mf_enabled 0",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "vault_enabled 0",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "proximity_mute 1",
        "proximity_radius 12000",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    extremefootballthrowdown = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 1",
        "dph_sv_dynamicheight 0",
        "push_enabled 1",
        "mf_enabled 0",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    hideandseek = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    hlrally = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 1",
        "mf_enabled 0",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "vault_enabled 0",
        "proximity_enabled 0",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    melonbomber = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "dph_sv_dynamicheight 0",
        "push_enabled 0",
        "mf_enabled 0",
        "vault_enabled 0",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
        "mb_round_limit 7",
    },

    murder = {
        --"gib_aq_enable 1", desactivado por motivos de optimización
        "d_walldamage_enabled 1",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 0",
        "mp_falldamage 1",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
        "mu_language spanish",
    },

    prop_hunt = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 0",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 10",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    sandbox = {
        --"gib_aq_enable 1", desactivado por motivos de optimización
        "d_walldamage_enabled 1",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 50",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
        "sbox_noclip 0",
        "sbox_godmode 1",
        "sbox_playershurtplayers 1",
    },

    stopitslender = {
        --"gib_aq_enable 1", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 1",
        "mf_enabled 0",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 0",
        "sv_gravity 600",
        "sv_airaccelerate 10",
        "slender_round_limit 6",
        "slender_queue 1",
    },

    terrortown = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 1",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 32",
        "vault_enabled 1",
        --"proximity_enabled 1", desactivado por codigo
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

        --ajustes de karma
        "ttt_karma 1",
        "ttt_karma_strict 1",
        "ttt_karma_ratio 0.0015",
        "ttt_karma_starting 900",
        "ttt_karma_max 1100",
        "ttt_karma_kill_penalty 35",
        "ttt_karma_round_increment 15",
        "ttt_karma_clean_bonus 25",
        "ttt_karma_low_ban_minutes 15",
        "ttt_karma_persist 0",
        "ttt_karma_low_amount 450",
        "ttt_karma_traitorkill_bonus 40",

        "ttt_haste_minutes_per_death 0.3",
        "ttt_haste_starting_minutes 3",

        --Weapons
        --"ttt_rp_railgun_enabled 0", Unknown command
        --"ttt_rp_pocket_enabled 0",  Unknown command
    },

    thehidden = {
        --ajustes generales
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 30",
        "vault_enabled 1",
        --"proximity_enabled 1", desactivado por codigo
        --"proximity_deadtalk 0", desactivado por codigo
        "sv_gravity 600",
        "sv_airaccelerate 10",
    },

    trashcompactor = {
        --ajustes generales
        --"gib_aq_enable 1", desactivado por motivos de optimización
        "d_walldamage_enabled 1",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 32",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "tc_roundlimit 7",
    },

    youtoucheditlast = {
        --ajustes generales
        --"gib_aq_enable 1", desactivado por motivos de optimización
        "d_walldamage_enabled 1",
        "push_enabled 1",
        "mf_enabled 1",
        "mf_mindamage 0",
        "mf_maxdamage 30",
        "vault_enabled 1",
        "proximity_enabled 1",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",

        --exclusivo del gm
        "ytil_bombmintime 15",
        "ytil_bombmaxtime 90",
        "ytil_bombshowtime 1",
        "ytil_startgametype 2",
    },

    zombiesurvival = {
        --"gib_aq_enable 0", desactivado por motivos de optimización
        "d_walldamage_enabled 0",
        "push_enabled 0", --Inutil debido a que en este mod se traspasan entre todos.
        "mf_enabled 0", --Imposible balancear esta weá.
        "mf_doorkick 0",
        "mf_doorrespawn 0",
        "mf_mindamage 50",
        "mf_maxdamage 100",
        "vault_enabled 0", --Se vive bugeando cuando agarras objetos.
        "proximity_enabled 0",
        "proximity_deadtalk 1",
        "sv_gravity 600",
        "sv_airaccelerate 10",
        "zs_roundlimit 4",
        "zs_timelimit 30",
    },
}

-- =====================================================
-- Configuración por Mapa
-- =====================================================

local mapCommands = {
--Extreme Football Throwdown
    eft_gauntlet_v1 = { "eft_scorelimit 3" },
    eft_genesis_v2  = { "eft_scorelimit 1" },
    eft_hexa_v5     = { "eft_scorelimit 3" },
    eft_legoland_v1 = { "eft_scorelimit 1" },
    eft_oasis_v2    = { "eft_scorelimit 2" },
    eft_soccer_b4   = { "eft_scorelimit 7" },

--Trouble in Terrorist Town
    gm_oxxo_redux = { "ttt_karma_low_amount 0" },
    ttt_aircraft_v3 = { "ttt_spec_prop_force 110" },

--Universal Bullet Penetration
    ttt_teenroom_2025_los         = { "ubp_penetration_multiplier 0.1" },
    ttt_grovestreet_extended_v2   = { "ubp_penetration_multiplier 3.6" },
    ttt_tokyodistrict             = { "ubp_penetration_multiplier 0.4" },
}

-- =====================================================
-- Ejecutar comandos
-- =====================================================

local function RunCommandList(cmds, sourceName, sourceType)

    if not cmds then return end

    print("[GM Commands] Aplicando configuración de " .. sourceType .. ": " .. sourceName)

    for _, cmd in ipairs(cmds) do
        game.ConsoleCommand(cmd .. "\n")
    end
end

local function ApplyGamemodeAndMapCommands()

    if alreadyApplied then return end
    alreadyApplied = true

    local gm  = engine.ActiveGamemode()
    local map = game.GetMap()

    -- Gamemode
    RunCommandList(gmCommands[gm], gm, "gamemode")

    -- Mapa
    RunCommandList(mapCommands[map], map, "mapa")

    print("[GM Commands] Configuración aplicada correctamente.")
end

-- =====================================================
-- Hook seguro
-- =====================================================

hook.Add("Initialize", "GM_ApplyCommands_OnInit", function()
    timer.Simple(0, ApplyGamemodeAndMapCommands)
end)
