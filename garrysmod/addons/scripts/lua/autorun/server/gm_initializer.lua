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

    -- ── Trouble in Terrorist Town ────────────────────────────
    terrortown = {
        "afk_killer.lua",            -- kill al AFK durante la ronda (TTT)
        "discord_ttt_logs.lua",         -- logs de ronda a Discord
        "modo_sapo.lua",                -- modo sapo al quedar pocos vivos
        "ttt_karma_progressive_ban.lua",-- ban progresivo por karma
    },

    -- ── Murder ───────────────────────────────────────────────
    murder = {
        "sv_mu_ps2_identity.lua",       -- skins/nombres de PS2 en Murder
        -- "afk_killer.lua",            -- kill al AFK durante la ronda (Murder)
    },

    -- ── Zombie Survival ──────────────────────────────────────
    zombiesurvival = {
        -- "afk_killer.lua",            -- kill al AFK durante la ronda (ZS)
    },

    -- Agrega más gamemodes aquí según vayas necesitando:
    --
    -- deathrun    = { "mi_script_deathrun.lua" },
    -- prop_hunt   = { "mi_script_ph.lua" },
    -- sandbox     = { "mi_script_sb.lua" },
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
    local path = BASE_PATH .. "/" .. gm .. "/" .. filename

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