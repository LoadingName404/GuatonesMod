AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")
AddCSLuaFile("obj_player_extend.lua")
AddCSLuaFile("cl_halos.lua")

include("shared.lua")
include("options_server.lua")

-- ============================================================
-- Resource files
-- ============================================================
local a,b = file.Find("materials/models/slenderman/*.*" , "GAME")
for _, filename in pairs(a) do resource.AddFile("materials/models/slenderman/"..string.lower(filename)) end
local a,b = file.Find("materials/models/jason278/slender/sheets/*.*" , "GAME")
for _, filename in pairs(a) do resource.AddFile("materials/models/jason278/slender/sheets/"..string.lower(filename)) end
local a,b = file.Find("models/slenderman/*.*" , "GAME")
for _, filename in pairs(a) do resource.AddFile("models/slenderman/"..string.lower(filename)) end
local a,b = file.Find("models/slender/*.*" , "GAME")
for _, filename in pairs(a) do resource.AddFile("models/slender/"..string.lower(filename)) end

GM.IncludeAvalaibleMaps = util.tobool(CreateConVar("slender_includemaps", 1, FCVAR_ARCHIVE + FCVAR_NOTIFY, "Should server look up for other 'slender_' maps?"):GetInt())
cvars.AddChangeCallback("slender_includemaps", function(cvar, oldvalue, newvalue) GAMEMODE.IncludeAvalaibleMaps = util.tobool(newvalue) end)

GM.VersusMode = util.tobool(CreateConVar("slender_versusmode", 1, FCVAR_ARCHIVE + FCVAR_NOTIFY, "Allow players to become slenderman at round start."):GetInt())
cvars.AddChangeCallback("slender_versusmode", function(cvar, oldvalue, newvalue) GAMEMODE.VersusMode = util.tobool(newvalue) end)

-- ============================================================
-- SISTEMA DE COLA DE SLENDER
-- Igual al queue de TrashCompactor. Con slender_queue 1 activo,
-- los jugadores se añaden con "!queue" en el chat.
-- Si la cola está vacía se elige aleatoriamente (excluyendo al anterior).
-- ============================================================
GM.SlenderQueue     = {}     -- lista ordenada de jugadores en espera
GM.PrevSlender      = nil    -- ultimo slender (para no repetir en modo aleatorio)
util.AddNetworkString("SL_SlenderQueue")

CreateConVar("slender_queue", 0, FCVAR_ARCHIVE + FCVAR_NOTIFY,
    "1 = usar cola de espera para elegir slender. 0 = eleccion aleatoria.")

local function SyncSlenderQueue()
    net.Start("SL_SlenderQueue")
        net.WriteBool(GetConVarNumber("slender_queue") == 1)
        net.WriteUInt(#GAMEMODE.SlenderQueue, 8)
        for _, pl in ipairs(GAMEMODE.SlenderQueue) do
            net.WriteEntity(IsValid(pl) and pl or Entity(0))
        end
    net.Broadcast()
end

local function AddToSlenderQueue(sender, ply)
    -- Ya está en la cola?
    for _, v in ipairs(GAMEMODE.SlenderQueue) do
        if v == ply then
            sender:ChatPrint("[Slender] Ya estás en la cola de espera (posición "
                ..table.KeyFromValue(GAMEMODE.SlenderQueue, ply)..").")
            return
        end
    end
    table.insert(GAMEMODE.SlenderQueue, ply)
    for _, v in ipairs(player.GetAll()) do
        v:ChatPrint("[Slender] " .. ply:Nick() .. " se unió a la cola (#"..#GAMEMODE.SlenderQueue..").")
        v:ChatPrint("[Slender] Escribe !queue para unirte a la cola.")
    end
    SyncSlenderQueue()
end

local function RemoveFromSlenderQueue(sender, ply)
    local new = {}
    for _, v in ipairs(GAMEMODE.SlenderQueue) do
        if v ~= ply then table.insert(new, v) end
    end
    GAMEMODE.SlenderQueue = new
    sender:ChatPrint("[Slender] " .. ply:Nick() .. " fue removido de la cola.")
    SyncSlenderQueue()
end

-- Limpiar desconectados de la cola cada Think
local _queueCleanNext = 0
hook.Add("Think", "SL_CleanSlenderQueue", function()
    if CurTime() < _queueCleanNext then return end
    _queueCleanNext = CurTime() + 5
    local new = {}
    for _, v in ipairs(GAMEMODE.SlenderQueue) do
        if IsValid(v) then table.insert(new, v) end
    end
    if #new ~= #GAMEMODE.SlenderQueue then
        GAMEMODE.SlenderQueue = new
        SyncSlenderQueue()
    end
end)

resource.AddWorkshop("171728689")
resource.AddWorkshop("142020889")
resource.AddWorkshop("172051449")
resource.AddWorkshop("179792391")
resource.AddWorkshop("173885481")

resource.AddFile("sound/onetwo.wav")
resource.AddFile("sound/threefour.wav")
resource.AddFile("sound/fivesix.wav")
resource.AddFile("sound/seven.wav")

local a,b = file.Find("sound/camera_static/*.*" , "GAME")
for _, filename in pairs(a) do resource.AddFile("sound/camera_static/"..string.lower(filename)) end

-- ============================================================
-- ROUND STATES
-- ============================================================
ROUND_WAIT   = 1
ROUND_PREP   = 2
ROUND_ACTIVE = 3
ROUND_POST   = 4

GM.RoundState = ROUND_WAIT

local PREP_TIME  = 15
local POST_TIME  = 10

-- ============================================================
-- LIMITES DE RONDA Y TIEMPO
-- ============================================================
local cvar_roundlimit = CreateConVar("slender_round_limit", 0, FCVAR_ARCHIVE + FCVAR_NOTIFY,
    "Limite de rondas por mapa. 0 = sin limite.")
local cvar_timelimit  = CreateConVar("slender_time_limit",  0, FCVAR_ARCHIVE + FCVAR_NOTIFY,
    "Limite de tiempo del mapa en minutos. 0 = sin limite.")

GM.RoundCount     = 0
GM.MapStartTime   = 0

util.AddNetworkString("SL_LimitInfo")  -- para mostrar contador en cliente

local function SyncLimitInfo()
    local roundLimit = cvar_roundlimit:GetInt()
    local timeLimit  = cvar_timelimit:GetInt()
    net.Start("SL_LimitInfo")
        net.WriteUInt(GAMEMODE.RoundCount, 16)
        net.WriteUInt(roundLimit, 16)
        net.WriteFloat(GAMEMODE.MapStartTime)
        net.WriteFloat(timeLimit * 60)
    net.Broadcast()
end

local function CheckLimits()
    local roundLimit = cvar_roundlimit:GetInt()
    local timeLimit  = cvar_timelimit:GetInt()

    -- Chequeo de limite de tiempo
    if timeLimit > 0 and GAMEMODE.MapStartTime > 0 then
        local elapsed = CurTime() - GAMEMODE.MapStartTime
        if elapsed >= timeLimit * 60 then
            SL_Log("Limite de TIEMPO alcanzado ("..timeLimit.." min). Iniciando MapVote.", "warn")
            if MapVote and MapVote.Start then
                for _, v in ipairs(player.GetAll()) do
                    v:ChatPrint("Se alcanzó el límite de tiempo ("..timeLimit.." min). Iniciando votación de mapa...")
                end
                timer.Simple(5, function() PMapVote.Start() end)
            else
                RunConsoleCommand("changelevel", game.GetMap())
            end
            return true
        end
    end

    -- Chequeo de limite de rondas
    if roundLimit > 0 and GAMEMODE.RoundCount >= roundLimit then
        SL_Log("Limite de RONDAS alcanzado ("..roundLimit.."). Iniciando MapVote.", "warn")
        if MapVote and MapVote.Start then
            for _, v in ipairs(player.GetAll()) do
                v:ChatPrint("Se alcanzó el límite de rondas ("..roundLimit.."). Iniciando votación de mapa...")
            end
            timer.Simple(5, function() MapVote.Start() end)
        else
            RunConsoleCommand("changelevel", game.GetMap())
        end
        return true
    end

    return false
end

util.AddNetworkString("SL_RoundState")
util.AddNetworkString("SL_RoundResult")
-- Red de slenders: enviamos tabla de entity indexes a todos los clientes
util.AddNetworkString("SL_SlenderList")

-- Lista global de slenders (player + bot entity indexes)
GM.SlenderList = {}

function GM:SyncSlenderList()
    -- Construir lista: players TEAM_SLENDER + slendy bots
    self.SlenderList = {}
    for _, pl in ipairs(team.GetPlayers(TEAM_SLENDER)) do
        if IsValid(pl) then
            table.insert(self.SlenderList, pl:EntIndex())
        end
    end
    for _, bot in ipairs(ents.FindByClass("slendy")) do
        if IsValid(bot) then
            table.insert(self.SlenderList, bot:EntIndex())
        end
    end

    -- Mantener DTEntity(2) con el primero (compatibilidad con código viejo)
    local first = IsValid(team.GetPlayers(TEAM_SLENDER)[1]) and team.GetPlayers(TEAM_SLENDER)[1]
        or (IsValid(ents.FindByClass("slendy")[1]) and ents.FindByClass("slendy")[1])
        or NULL
    game.GetWorld():SetDTEntity(2, first)

    -- Enviar lista completa a clientes
    net.Start("SL_SlenderList")
        net.WriteUInt(#self.SlenderList, 8)
        for _, idx in ipairs(self.SlenderList) do
            net.WriteUInt(idx, 16)
        end
    net.Broadcast()
end

function GM:SetRoundState(state)
    self.RoundState = state
    net.Start("SL_RoundState")
        net.WriteUInt(state, 4)
    net.Broadcast()
end

function GM:GetRoundState() return self.RoundState end

-- ============================================================
-- SLENDER COUNT por cantidad de humanos
-- ============================================================
function GM:GetNeededSlenderCount()
    local humans = #team.GetPlayers(TEAM_HUMENS)
    return math.max(1, math.ceil(humans / 10))
end

-- ============================================================
-- DEBUG SYSTEM
-- ============================================================
util.AddNetworkString("SL_DebugMsg")

local SL_Debug = CreateConVar("slender_debug", 0, FCVAR_ARCHIVE + FCVAR_NOTIFY, "Enable Stop it Slender debug mode (0=off, 1=on)")

function SL_Log(msg, level)
    if not SL_Debug:GetBool() then return end
    local prefix = "[SL-DEBUG]"
    if level == "warn" then prefix = "[SL-WARN]"
    elseif level == "error" then prefix = "[SL-ERROR]" end
    local full = prefix .. " " .. tostring(msg)
    print(full)
    -- Send to clients with debug convar
    net.Start("SL_DebugMsg")
        net.WriteString(full)
    net.Broadcast()
end

-- ============================================================
-- RTV / VOTING
-- ============================================================
RTV_NUM = 0
GM.RTV_Players = {}
GM.Voted_Players = {}
UPDATE_MAP_LIST = false

concommand.Add("admin_changelevel", function(pl, cmd, args)
    if !pl:IsAdmin() then return end
    local map = args[1]
    if not map then return end
    game.ConsoleCommand("changelevel "..map.."\n")
end)

util.AddNetworkString("UpdateVotes")

concommand.Add("vote_map", function(pl, cmg, args)
    if GAMEMODE.Voted_Players[pl:SteamID()] then return end
    local vote = tonumber(args[1])
    if not vote then return end
    if not VOTING then return end
    if GAMEMODE.Maps[vote] then
        GAMEMODE.Maps[vote].votes = GAMEMODE.Maps[vote].votes + 1
        net.Start("UpdateVotes") net.WriteInt(vote, 32) net.Broadcast()
        GAMEMODE.Voted_Players[pl:SteamID()] = true
    end
end)

concommand.Add("afk_slender", function(pl, cmg, args)
    if pl:Team() ~= TEAM_SLENDER then return end
    if !pl:Alive() then return end
    pl:KillSilent()
    pl:SetTeam(TEAM_SPECTATOR)
    timer.Simple(3, function() GAMEMODE:CheckSlenderman() end)
end)

function GM:StartVoting(time)
    if VOTING then return end
    VOTING = true
    for k, v in pairs(player.GetAll()) do v:SendLua("ShowVotingMenu("..time..")") end
    timer.Simple(time, function() if self then self:EndVoting() end end)
end

function GM:EndVoting()
    VOTING = false
    local max = 0
    local winner = "slender_forest"
    for ind, tbl in pairs(self.Maps) do
        if tbl.votes > max then max = tbl.votes; winner = tbl.map end
    end
    TOCHANGE = winner
    for k, v in pairs(player.GetAll()) do
        v:SendLua("surface.PlaySound(\\\"buttons/button14.wav\\\")")
        v:ChatPrint("Voting ended! Next map: "..TOCHANGE)
    end
end

-- ============================================================
-- CHECK / SPAWN SLENDERMEN
-- ============================================================
function GM:CheckSlenderman()
    if self:GetRoundState() ~= ROUND_ACTIVE then return end

    local needed   = self:GetNeededSlenderCount()
    local plSlenders = team.GetPlayers(TEAM_SLENDER)
    local botSlenders = ents.FindByClass("slendy")
    local current  = #plSlenders + #botSlenders

    SL_Log("CheckSlenderman: needed="..needed.." current="..current.." (players="..#plSlenders.." bots="..#botSlenders..")")

    -- Si hay jugadores humanos disponibles para volverse slender adicional
    if self.VersusMode and current < needed then
        -- Buscar humanos candidatos (excluir al slender anterior)
        local candidates = {}
        for _, pl in ipairs(team.GetPlayers(TEAM_HUMENS)) do
            if IsValid(pl) and !pl:IsBot() and pl ~= self.PrevSlender then
                table.insert(candidates, pl)
            end
        end
        -- Asignar jugadores primero antes de usar bots
        while current < needed and #candidates > 0 do
            local idx = math.random(1, #candidates)
            local chosen = table.remove(candidates, idx)
            if IsValid(chosen) then
                chosen:SetTeam(TEAM_SLENDER)
                game.GetWorld():SetDTEntity(2, chosen)
                chosen:CollisionRulesChanged()
                chosen:Spawn()  -- respawn como slender
                SL_Log("Jugador "..chosen:Nick().." se convierte en Slender adicional (player "..(current+1).."/"..(needed)..")")
                current = current + 1
            end
        end
    end

    -- Rellenar con bots si aún faltan
    while current < needed do
        local ent = ents.Create("slendy")
        ent:SetPos(self:GetSlendermanSpawn() or vector_origin)
        ent:Spawn()
        ent:Activate()
        SL_Log("Slender bot creado. Total: "..(current+1).."/"..needed)
        current = current + 1
    end

    -- Sincronizar lista con clientes
    self:SyncSlenderList()
end

-- ============================================================
-- MAP UTILS
-- ============================================================
function GM:CheckUnlistedMaps()
    if !self.IncludeAvalaibleMaps then return end
    local needed_maps = {}
    for _, mapname in pairs(file.Find("maps/*.bsp", "GAME")) do
        if string.find(mapname, "slender_") then
            table.insert(needed_maps, string.sub(mapname, 1, -5))
        end
    end
    local current_maps = {}
    for k, v in pairs(self.Maps) do
        if v and v.map then table.insert(current_maps, v.map) end
    end
    for k, v in pairs(needed_maps) do
        if !table.HasValue(current_maps, v) then
            self.Maps[#self.Maps + 1] = {map = v, votes = 0}
            UPDATE_MAP_LIST = true
        end
    end
end

function GM:Initialize()
    if self.NightMaps and self.NightMaps[game.GetMap()] then
        self.Night = true
        self:SetNight(self:IsNight())
    end
    self:CheckUnlistedMaps()
    self.RoundCount   = 0
    self.MapStartTime = CurTime()
    self:StartWaitingPhase()
end

-- ============================================================
-- FASES DE RONDA
-- ============================================================
function GM:StartWaitingPhase()
    self:SetRoundState(ROUND_WAIT)
    ENDROUND = false
    SL_Log("Fase: WAITING")
    for k, v in pairs(player.GetAll()) do v:ChatPrint("[Stop it, Slender!] Esperando jugadores...") end

    timer.Create("slender_waitcheck", 2, 0, function()
        if GAMEMODE:GetRoundState() ~= ROUND_WAIT then
            timer.Remove("slender_waitcheck")
            return
        end
        if #player.GetAll() >= 2 then
            timer.Remove("slender_waitcheck")
            GAMEMODE:StartPrepPhase()
        end
    end)
end

function GM:StartPrepPhase()
    self:SetRoundState(ROUND_PREP)
    ENDROUND = false
    SL_Log("Fase: PREP ("..PREP_TIME.."s)")
    for k, v in pairs(player.GetAll()) do
        v:ChatPrint("[Stop it, Slender!] La ronda comienza en "..PREP_TIME.." segundos...")
    end
    timer.Create("slender_prep2begin", PREP_TIME, 1, function()
        GAMEMODE:BeginRound()
    end)
end

function GM:BeginRound()
    self:SetRoundState(ROUND_ACTIVE)
    ENDROUND = false
    SL_Log("Fase: ACTIVE")

    game.CleanUpMap()
    self:InitPostEntity()

    -- Reset todos los jugadores a spectator primero
    for k, v in pairs(player.GetAll()) do
        v:SetTeam(TEAM_SPECTATOR)
    end

    -- ============================================================
    -- SELECCIÓN DE SLENDER: cola de espera o aleatorio
    -- ============================================================
    local slenderChosen = nil

    if GetConVarNumber("slender_queue") == 1 and #self.SlenderQueue > 0 then
        -- Modo cola: tomar el primero válido
        while #self.SlenderQueue > 0 do
            local candidate = table.remove(self.SlenderQueue, 1)
            if IsValid(candidate) and not candidate:IsBot() then
                slenderChosen = candidate
                break
            end
        end
        SyncSlenderQueue()
    end

    if not slenderChosen then
        -- Modo aleatorio: excluir al slender anterior (PrevSlender)
        local candidates = {}
        for _, pl in ipairs(player.GetAll()) do
            if IsValid(pl) and not pl:IsBot() and pl ~= self.PrevSlender then
                table.insert(candidates, pl)
            end
        end
        -- Si todos son el mismo jugador (1 jugador), permitirlo de todas formas
        if #candidates == 0 then
            for _, pl in ipairs(player.GetAll()) do
                if IsValid(pl) and not pl:IsBot() then
                    table.insert(candidates, pl)
                end
            end
        end
        if #candidates > 0 then
            slenderChosen = candidates[math.random(1, #candidates)]
        end
    end

    -- Asignar roles
    for k, v in pairs(player.GetAll()) do
        if v == slenderChosen then
            v:SetTeam(TEAM_SLENDER)
            game.GetWorld():SetDTEntity(2, v)
            v:CollisionRulesChanged()
            SL_Log("BeginRound: "..v:Nick().." -> SLENDER")
        else
            v:SetTeam(TEAM_HUMENS)
            v:CollisionRulesChanged()
            SL_Log("BeginRound: "..v:Nick().." -> HUMANO")
        end
        v:SetCustomCollisionCheck(true)
        v:SetFrags(0)
        v:SetDeaths(0)
        v:SetPages(0)
        net.Start("InitialSpawn") net.Send(v)
        v:UpdateMaps()
        v:SendLua("FixMotionBlur()")
        v:Spawn()
    end

    self.PrevSlender = slenderChosen

    SLENDER_TELEPORT_STEP = DEFAULT_SLENDER_TELEPORT_STEP
    SLENDER_TELEPORT_FREQUENCY = DEFAULT_SLENDER_TELEPORT_FREQUENCY

    -- Check slender después de que VersusMode tenga tiempo de asignar
    local check_time = self.VersusMode and 20 or 5
    timer.Simple(check_time, function()
        GAMEMODE:CheckSlenderman()
    end)
end

function GM:EndRoundResult(winner, lastPagePlayer)
    if ENDROUND then return end
    ENDROUND = true
    self:SetRoundState(ROUND_POST)
    self.RoundCount = (self.RoundCount or 0) + 1
    SL_Log("Fase: POST, ganador: "..tostring(winner).." | Ronda #"..self.RoundCount)

    net.Start("SL_RoundResult")
        net.WriteString(winner)
        -- Enviar nombre del que recogió la última nota (solo aplica para "humans")
        local lastPlayerName = ""
        if IsValid(lastPagePlayer) then
            lastPlayerName = lastPagePlayer:Nick()
        end
        net.WriteString(lastPlayerName)
    net.Broadcast()

    SyncLimitInfo()

    if winner == "slender" then
        for k, v in ipairs(player.GetAll()) do v:ChatPrint("Slenderman ha detenido a los humanos!") end
    else
        local suffix = IsValid(lastPagePlayer) and (" ¡" .. lastPagePlayer:Nick() .. " recogió la última nota!") or ""
        for k, v in ipairs(player.GetAll()) do v:ChatPrint("Los humanos han escapado de Slenderman!" .. suffix) end
    end

    timer.Simple(POST_TIME, function()
        if GAMEMODE:GetRoundState() == ROUND_POST then
            -- Verificar limites antes de continuar
            if CheckLimits() then return end
            GAMEMODE:RestartRound()
        end
    end)
end

function GM:RestartRound()
    if TOCHANGE then
        RunConsoleCommand("changelevel", TOCHANGE)
        timer.Simple(10, function() RunConsoleCommand("changelevel", "slender_forest") end)
        return
    end
    self.SlenderList = {}
    game.CleanUpMap()
    for k, v in pairs(player.GetAll()) do
        v:SetTeam(TEAM_SPECTATOR)
        self:PlayerInitialSpawn(v)
        v:Spawn()
    end
    self:StartPrepPhase()
end

-- ============================================================
-- SPAWN HELPERS
-- ============================================================
function GM:GetSlendermanSpawn()
    if self.SlenderSpawn[game.GetMap()] then
        return self.SlenderSpawn[game.GetMap()][math.random(1, #self.SlenderSpawn[game.GetMap()])]
    end
    local spawns = ents.FindByClass("slender_spawn")
    if #spawns > 0 then return spawns[math.random(1, #spawns)]:GetPos() + vector_up * 2 end
    return
end

function GM:GetDefaultPageSpawns()
    local mdl = ents.FindByClass("page_model")
    if #mdl > 0 then
        local info = mdl[1]
        if info and info:IsValid() then
            if info.PageModel then self.OverrideModel = info.PageModel end
            if info.PageSkin  then self.OverrideSkin  = info.PageSkin  end
        end
    end
    if not self.Pages[game.GetMap()] then
        local spawns = ents.FindByClass("page_spawn")
        if #spawns > 0 then
            local map = game.GetMap()
            self.Pages[map] = {}
            for _, page in pairs(spawns) do
                if page and page:IsValid() and page.Number then
                    self.Pages[map][page.Number] = self.Pages[map][page.Number] or {}
                    table.insert(self.Pages[map][page.Number], {page:GetPos(), page:GetAngles()})
                end
            end
        end
    end
end

function GM:InitPostEntity()
    ROUNDTIME = CurTime()
    ENDROUND  = false
    game.GetWorld():SetDTInt(1, 0)
    FIRST_PAGE = false
    self:CreateFlashLight()
    self.SlenderList = {}

    for k, v in pairs(ents.FindByClass("prop_physics*")) do
        if IsValid(v) then v:CollisionRulesChanged() end
    end
    for k, v in pairs(ents.FindByClass("prop_dynamic")) do
        if v:GetModel() == "models/slender/sheet.mdl" then v:Remove() end
    end
    if self.MapPostEntity[game.GetMap()] then self.MapPostEntity[game.GetMap()]() end
    self:GetDefaultPageSpawns()
    if not self.Pages[game.GetMap()] then return end

    for i = 1, #self.Pages[game.GetMap()] do
        local pagetbl = self.Pages[game.GetMap()][i]
        local postbl  = pagetbl[math.random(1, #pagetbl)]
        local pos, ang = postbl[1], postbl[2]
        if pos and ang then
            local ent = ents.Create("page")
            ent:SetPos(pos) ent:SetAngles(ang)
            ent:Spawn() ent:Activate()
        end
    end
    game.GetWorld():SetDTInt(0, #ents.FindByClass("page"))
end

util.AddNetworkString("InitialSpawn")

GM.PrevSlender = GM.PrevSlender or nil  -- ya declarado arriba, solo por claridad

function GM:PlayerInitialSpawn(pl)
    -- BeginRound ya asignó roles al inicio de ronda.
    -- Esta función se usa para jugadores que se UNEN durante la ronda.
    if self:GetRoundState() == ROUND_ACTIVE and (CurTime() - ROUNDTIME <= 2*60 or #player.GetAll() <= 1) then
        -- Un jugador se une durante la ronda: va como humano
        -- (CheckSlenderman cubrirá si hacen falta más slenders)
        pl:SetTeam(TEAM_HUMENS)
        pl:CollisionRulesChanged()
        SL_Log("PlayerInitialSpawn (mid-round): "..pl:Nick().." -> HUMANO")
    else
        pl:SetTeam(TEAM_SPECTATOR)
        pl:CollisionRulesChanged()
    end

    pl:SetCustomCollisionCheck(true)
    pl:SetFrags(0)
    pl:SetDeaths(0)
    pl:SetPages(0)

    net.Start("InitialSpawn") net.Send(pl)
    pl:UpdateMaps()
    pl:SendLua("FixMotionBlur()")
end

function GM:PlayerSpray(pl) return true end

function GM:PlayerSpawn(pl)
    local name = pl:GetInfo("cl_playermodel")
    local modelname = player_manager.TranslatePlayerModel(#name == 0 and "models/player/kleiner.mdl" or name)
    local lowermodelname = string.lower(modelname)

    if lowermodelname == "models/player/zombie_classic.mdl" or lowermodelname == "models/player/chell.mdl" then
        lowermodelname = "models/player/kleiner.mdl"
    end

    pl:SetModel(lowermodelname)
    pl:SetCanZoom(false)
    pl:Freeze(false)

    if pl:Team() == TEAM_HUMENS then
        pl:ResetBones()
        pl:SetRenderMode(RENDERMODE_NORMAL)
        pl:StripWeapons()
        pl:ShouldDropWeapon(false)
        pl:SprintEnable()
        pl:UnSpectate()
        pl:SetWalkSpeed(125) pl:SetRunSpeed(190) pl:SetJumpPower(160)
        pl:SetHealth(100)    pl:SetMaxHealth(100)
        pl:SetupBattery()
        pl:Give("camera")
        pl:ChatPrint("Tired of current map? Type !rtv to rock the vote!")
    end

    if pl:Team() == TEAM_SLENDER then
        pl:SetDSP(0)
        pl:SetModel("models/slenderman/slenderman.mdl")
        for i = 1, 2 do
            for k, v in pairs(self.SlenderBoneMods) do
                local bone = pl:LookupBone(k)
                if (!bone) then continue end
                pl:ManipulateBoneScale(bone, v.scale)
                pl:ManipulateBoneAngles(bone, v.angle)
                pl:ManipulateBonePosition(bone, v.pos)
            end
        end
        pl:StripWeapons()
        pl:ShouldDropWeapon(false)
        pl:SprintEnable()
        pl:UnSpectate()
        pl:SetWalkSpeed(260) pl:SetRunSpeed(260) pl:SetJumpPower(210)
        pl:SetHealth(10000)  pl:SetMaxHealth(10000)
        pl:Give("slenderman")
        pl:SetPos(self:GetSlendermanSpawn() or vector_origin)
        -- Sincronizar lista de slenders al servidor
        timer.Simple(0.1, function() GAMEMODE:SyncSlenderList() end)
    end

    if pl:Team() == TEAM_SPECTATOR then
        pl:SetDSP(0)
        pl:ResetBones()
        pl:KillSilent()
    end

    pl:CollisionRulesChanged()
end

function GM:AllowPlayerPickup(pl, ent)
    return self.PickupProps[game.GetMap()] and ent:GetModel() == self.PickupProps[game.GetMap()] and pl:Team() == TEAM_HUMENS
end

function GM:SetNight(bl)
    self.Night = bl
    SetGlobalBool("night", self.Night)
    if bl then
        local skypaints = ents.FindByClass("env_skypaint")
        local env_skypaint
        if #skypaints > 0 then env_skypaint = skypaints[1]
        else
            env_skypaint = ents.Create("env_skypaint")
            env_skypaint:Spawn() env_skypaint:Activate()
        end
        env_skypaint:SetTopColor(Vector(0,0,0))
        env_skypaint:SetBottomColor(Vector(0,0,0))
        env_skypaint:SetDuskIntensity(0)
        env_skypaint:SetSunColor(Vector(0,0,0))
        env_skypaint:SetStarScale(1.1)
        game.ConsoleCommand("sv_skyname painted\n")
        timer.Simple(1, function() engine.LightStyle(0, "a") end)
    end
end

function GM:IsNight() return self.Night or false end

function GM:PlayerReady(pl)
    if self:IsNight() then pl:SendLua("SetGlobalBool(\\\"night\\\", true)") end
    -- Reenviar lista de slenders y limite info al jugador que se conecta
    timer.Simple(0.5, function()
        if IsValid(pl) then
            GAMEMODE:SyncSlenderList()
            SyncLimitInfo()
        end
    end)
end

-- Timer periódico para chequear límite de tiempo durante la ronda
timer.Create("slender_timelimit_check", 30, 0, function()
    if GAMEMODE:GetRoundState() == ROUND_ACTIVE then
        if CheckLimits() then
            GAMEMODE:EndRoundResult("slender") -- forzar fin de ronda para activar el POST
        end
    end
end)

function GM:CreateFlashLight()
    local function makeProjected(pos, enableshadows, farz, fov, color)
        local ent = ents.Create("env_projectedtexture")
        if not ent:IsValid() then return end
        ent:SetLocalPos(pos or Vector(16000, 16000, 16000))
        ent:SetKeyValue("enableshadows", enableshadows)
        ent:SetKeyValue("farz", farz)
        ent:SetKeyValue("nearz", 8)
        ent:SetKeyValue("lightfov", fov)
        ent:SetKeyValue("lightcolor", color)
        ent:Spawn() ent:Activate()
        ent:Input("SpotlightTexture", NULL, NULL, "effects/flashlight001")
        return ent
    end
    game.GetWorld():SetDTEntity(0, makeProjected(nil, 1, 500,  70,  "205 205 205 115"))
    game.GetWorld():SetDTEntity(1, makeProjected(nil, 1, 684,  20,  "255 255 255 255"))
    makeProjected(nil, 0, 2048, 90, "255 55 55 255")  -- slender light, no need to store
end

function GM:PlayerCanHearPlayersVoice(pListener, pTalker)
    local sv_alltalk = GetConVar("sv_alltalk")
    local alltalk = sv_alltalk:GetInt()
    if (alltalk > 0) then return true, alltalk == 2 end
    if pTalker:Team() == TEAM_HUMENS and pListener:Team() == TEAM_HUMENS   then return true, true end
    if pTalker:Team() == TEAM_HUMENS and pListener:Team() == TEAM_SLENDER  then return true, false end
    if pTalker:Team() == TEAM_HUMENS and pListener:Team() == TEAM_SPECTATOR then return true, false end
    if pTalker:Team() == TEAM_SPECTATOR and pListener:Team() == TEAM_HUMENS then return false, false end
    if pTalker:Team() == TEAM_SPECTATOR and pListener:Team() == TEAM_SLENDER then return true, false end
    return pListener:Team() == pTalker:Team(), false
end

function GM:CanPlayerSuicide(ply) return ply:Team() ~= TEAM_SLENDER end
function GM:PlayerDeathSound() return true end

function GM:DoPlayerDeath(ply, attacker, dmginfo)
    ply:CreateRagdoll()
    ply:SetTeam(TEAM_SPECTATOR)
    ply:CollisionRulesChanged()
    ply:Spectate(OBS_MODE_ROAMING)
    ply:Freeze(false)
    sound.Play(self.DeathSounds[math.random(1, #self.DeathSounds)], ply:GetPos(), 500, 100, 1)
    -- Sync slender list (ply puede haber sido slender)
    timer.Simple(0.1, function() GAMEMODE:SyncSlenderList() end)

    local humens = team.GetPlayers(TEAM_HUMENS)
    if #humens <= 0 then self:EndRoundResult("slender") end
end

function GM:PlayerDisconnected(pl)
    if pl:Team() == TEAM_SLENDER then
        timer.Simple(3, function() self:CheckSlenderman() end)
    end
    timer.Simple(1, function()
        GAMEMODE:SyncSlenderList()
        local humens = team.GetPlayers(TEAM_HUMENS)
        if #humens <= 0 then self:EndRoundResult("slender") end
    end)
end

function GM:PlayerDeath(Victim, Inflictor, Attacker) end

hook.Add("PlayerShouldTaunt", "Disable Acts", function(ply) return false end)

function GM:PlayerDeathThink(pl)
    if pl:Team() ~= TEAM_SPECTATOR then return end
    if pl:KeyPressed(IN_ATTACK) then
        pl.Spectated = (pl.Spectated or 0) + 1
        local tospec = {}
        for k, v in pairs(team.GetPlayers(TEAM_HUMENS)) do
            if v:Alive() then table.insert(tospec, v) end
        end
        tospec = table.Add(tospec, ents.FindByClass("slendy"))
        tospec = table.Add(tospec, team.GetPlayers(TEAM_SLENDER))
        local spec = tospec[pl.Spectated]
        if spec then
            pl:Spectate(spec:IsPlayer() and OBS_MODE_IN_EYE or OBS_MODE_CHASE)
            pl:SpectateEntity(spec)
        else
            pl:Spectate(OBS_MODE_ROAMING)
            pl:SpectateEntity(NULL)
            pl.Spectated = nil
        end
    end
end

function GM:PlayerSay(ply, text, team_only)
    if not IsValid(ply) then return end
    if string.lower(string.sub(text, 1, 4)) == "!rtv" then ply:UseRTV() end

    -- Comando !queue para la cola de slender
    local cmd = string.lower(string.Trim(text))
    if cmd == "!queue" or cmd == "!cola" then
        if GetConVarNumber("slender_queue") ~= 1 then
            ply:ChatPrint("[Slender] La cola de espera está desactivada.")
            return ""
        end
        -- Toggle: si ya está, lo saca; si no, lo mete
        local inQueue = false
        for _, v in ipairs(GAMEMODE.SlenderQueue) do
            if v == ply then inQueue = true break end
        end
        if inQueue then
            RemoveFromSlenderQueue(ply, ply)
        else
            AddToSlenderQueue(ply, ply)
        end
        return ""
    end

    if cmd == "!queuelist" or cmd == "!listacola" then
        if #GAMEMODE.SlenderQueue == 0 then
            ply:ChatPrint("[Slender] La cola está vacía.")
        else
            ply:ChatPrint("[Slender] Cola de espera:")
            for i, v in ipairs(GAMEMODE.SlenderQueue) do
                ply:ChatPrint("  #"..i.." - "..(IsValid(v) and v:Nick() or "(desconectado)"))
            end
        end
        return ""
    end

    if ply:Team() == TEAM_HUMENS   and team_only  then return "" end
    if ply:Team() == TEAM_SPECTATOR and !team_only then return "" end
    return text
end

function GM:PlayerNoClip(pl, on) return false end

hook.Add("SlenderAllPagesCollected", "CheckHumanWin", function(lastPlayer)
    GAMEMODE:EndRoundResult("humans", lastPlayer)
end)