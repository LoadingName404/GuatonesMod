-- ============================================================
--  gm_initializer.lua  |  autorun/
--  Inicializador central por gamemode
--  Carga los módulos que corresponden al gamemode activo
--
--  IMPORTANTE: este archivo se ejecuta en AMBOS realms (server
--  y client), porque los módulos "client" y "shared" necesitan
--  que el cliente también los reciba y los incluya. NO le pongas
--  un "if not SERVER then return end" arriba o romperás eso, ni
--  lo muevas a autorun/server/ (ahí el cliente nunca lo corre).
-- ============================================================

-- ============================================================
--  MAPA DE SCRIPTS POR GAMEMODE
--  Claves = nombre del gamemode (engine.ActiveGamemode())
--  Valores = tabla con 3 listas de archivos (relativos a
--            lua/gamemode_scripts/<gm>/):
--    server = solo se incluyen y ejecutan en el servidor.
--             Nunca se envían al cliente.
--    client = se ENVÍAN desde el servidor (AddCSLuaFile) pero
--             solo se incluyen/ejecutan en el cliente.
--    shared = se envían desde el servidor y se incluyen/
--             ejecutan en AMBOS realms (server y client).
-- ============================================================

local GM_SCRIPTS = {

    -- ── Cinema ───────────────────────────────────────────────
    cinema_modded = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },
    },

    -- ── DeathRun ─────────────────────────────────────────────
    deathrun = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },
    },

    -- ── DR5VE & SEEK ─────────────────────────────────────────
    driveandseek = {},

    -- ── Extreme Football Throwdown ───────────────────────────
    extremefootballthrowdown = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },
    },

    -- ── Half-Life: Rally ─────────────────────────────────────
    hlrally = {
        shared = {
            --simfphys
            "default/simfphys/simfphys_extra.lua",
            "default/simfphys/simfphys_init.lua",
            "default/simfphys/simfphys_prewar.lua",
        },
    },

    -- ── Lidar ────────────────────────────────────────────────
    lidar = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },
    },

    -- ── MelonBomber ──────────────────────────────────────────
    melonbomber = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },
    },

    -- ── Murder ───────────────────────────────────────────────
    murder = {
        server = { "murder/sv_mu_ps2_identity.lua" },
    },

    -- ── Prop Hunt ────────────────────────────────────────────
    prop_hunt = {},

    -- ── SandBox ──────────────────────────────────────────────
    sandbox = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },

        shared = {
            --simfphys
            "default/simfphys/simfphys_extra.lua",
            "default/simfphys/simfphys_init.lua",
            "default/simfphys/simfphys_prewar.lua",
        },
    },

    -- ── Trouble in Terrorist Town ────────────────────────────
    terrortown = {
        server = {
            "terrortown/actmod_ttt_fix.lua",
            "terrortown/afk_killer.lua",
            "terrortown/discord_ttt_logs.lua",
            "terrortown/modo_sapo.lua",
            "terrortown/ttt_karma_progressive_ban.lua",
        },
    },

    -- ── The Hidden ───────────────────────────────────────────
    thehidden = {},

    -- ── Trash Compactor ──────────────────────────────────────
    trashcompactor = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },
    },

    -- ── You Touched It Last ──────────────────────────────────
    youtoucheditlast = {
        server = { "default/proximity-voice-chat/sv_proximity.lua" },
        client = { "default/proximity-voice-chat/cl_proximity.lua" },
    },

    -- ── Zombie Survival ──────────────────────────────────────
    zombiesurvival = {
        shared = {
            "zombiesurvival/d3bot.lua",
        },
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

if not scripts then
    -- Gamemode sin módulos específicos, nada que cargar
    return
end

local serverFiles = scripts.server or {}
local clientFiles = scripts.client or {}
local sharedFiles = scripts.shared or {}

local total = #serverFiles + #clientFiles + #sharedFiles
if total == 0 then
    return
end

if SERVER then
    print(string.format("[GM_Init] Gamemode: %s | Cargando %d módulo(s)...", gm, total))
end

local loaded  = 0
local skipped = 0

local function loadFile(filename, sendToClient, runHere)
    local path = BASE_PATH .. "/" .. filename

    if SERVER and sendToClient then
        AddCSLuaFile(path)
    end

    if not runHere then return end

    -- include() lanza error si el archivo no existe; protegemos con pcall
    local ok, err = pcall(include, path)

    if ok then
        if SERVER then
            print(string.format("  [OK]   %s", path))
        end
        loaded = loaded + 1
    else
        if SERVER then
            print(string.format("  [ERR]  %s  →  %s", path, tostring(err)))
        end
        skipped = skipped + 1
    end
end

-- server: nunca se envía al cliente, solo se incluye en el servidor
for _, filename in ipairs(serverFiles) do
    loadFile(filename, false, SERVER)
end

-- client: se envía desde el servidor, solo se incluye en el cliente
for _, filename in ipairs(clientFiles) do
    loadFile(filename, true, CLIENT)
end

-- shared: se envía desde el servidor, se incluye en ambos realms
for _, filename in ipairs(sharedFiles) do
    loadFile(filename, true, true)
end

if SERVER then
    print(string.format("[GM_Init] Listo — %d cargado(s), %d error(es).", loaded, skipped))
end