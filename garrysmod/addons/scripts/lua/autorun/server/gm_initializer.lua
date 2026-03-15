-- ============================================================
--  gm_initializer.lua  |  autorun/server/
--  Inicializador central por gamemode
--  Carga los módulos que corresponden al gamemode activo
-- ============================================================
if not SERVER then return end

-- ============================================================
--  MAPA DE SCRIPTS POR GAMEMODE
--  Claves = nombre del gamemode (engine.ActiveGamemode())
--  Valores = lista de archivos en lua/gamemode_scripts/<gm>/
-- ============================================================

local GM_SCRIPTS = {

    -- ── Cinema ───────────────────────────────────────────────
    cinema_modded = {
        "default/proximity.lua",
    },

    -- ── DeathRun ─────────────────────────────────────────────
    deathrun = {
        "default/proximity.lua",
    },

    -- ── DR5VE & SEEK ─────────────────────────────────────────
    driveandseek = {},

    -- ── Extreme Football Throwdown ───────────────────────────
    extremefootballthrowdown = {
        "default/proximity.lua",
    },

    -- ── Hide and Seek ────────────────────────────────────────
    hideandseek = {
        "default/proximity.lua",
    },

    -- ── Half-Life: Rally ─────────────────────────────────────
    hlrally = {},

    -- ── MelonBomber ──────────────────────────────────────────
    melonbomber = {
        "default/proximity.lua",
    },

    -- ── Murder ───────────────────────────────────────────────
    murder = {
        "default/proximity.lua",
        "murder/sv_mu_ps2_identity.lua",
    },

    -- ── Prop Hunt ────────────────────────────────────────────
    prop_hunt = {
        "default/proximity.lua",
    },

    -- ── SandBox ──────────────────────────────────────────────
    sandbox = {
        "default/proximity.lua",
    },

    -- ── Stop it Slender! ─────────────────────────────────────
    stopitslender = {
        "default/proximity.lua",
    },
    
    -- ── Trouble in Terrorist Town ────────────────────────────
    terrortown = {
        "terrortown/actmod_ttt_fix.lua",
        "terrortown/afk_killer.lua",
        "terrortown/discord_ttt_logs.lua",
        "terrortown/modo_sapo.lua",
        "terrortown/ttt_karma_progressive_ban.lua",
    },

    -- ── The Hidden ───────────────────────────────────────────
    thehidden = {},

    -- ── Trash Compactor ──────────────────────────────────────
    trashcompactor = {
        "default/proximity.lua",
    },

    -- ── You Touched It Last ──────────────────────────────────
    youtoucheditlast = {
        "default/proximity.lua",
    },

    -- ── Zombie Survival ──────────────────────────────────────
    zombiesurvival = {
        "default/proximity.lua",
    },
}

-- ============================================================
--  RUTA BASE donde viven los scripts por gamemode
--  Estructura esperada:
--    garrysmod/lua/gamemode_scripts/<gamemode>/<archivo>.lua
-- ============================================================
local BASE_PATH = "guatonesmod/gamemode_scripts"

-- ============================================================
--  CARGA
-- ============================================================

local gm = engine.ActiveGamemode()

local scripts = GM_SCRIPTS[gm]
if not scripts or #scripts == 0 then
    -- Gamemode sin módulos específicos, nada que cargar
    return
end

print(string.format("[GM_Init] Gamemode: %s | Cargando %d módulo(s)...", gm, #scripts))

local loaded   = 0
local skipped  = 0

for _, filename in ipairs(scripts) do
    local path = BASE_PATH .. "/" .. filename

    -- include() lanza error si el archivo no existe; protegemos con pcall
    local ok, err = pcall(include, path)

    if ok then
        AddCSLuaFile(path) -- también lo enviamos al cliente si lo necesita
        print(string.format("  [OK]   %s", path))
        loaded = loaded + 1
    else
        print(string.format("  [ERR]  %s  →  %s", path, tostring(err)))
        skipped = skipped + 1
    end
end

print(string.format("[GM_Init] Listo — %d cargado(s), %d error(es).", loaded, skipped))