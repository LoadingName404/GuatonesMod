-- ============================================================
--  sv_slenderhooks.lua
--  Lógica de servidor para el módulo PS2-StopItSlenderPRXE:
--    · Puntos al Slender por matar humanos
--    · Puntos a humanos por recoger notas
--    · Puntos al final de ronda (victoria Slender / humanos)
--    · Bonus para el humano que completó todas las notas
--    · Re-aplicación de bones de Slender tras cualquier
--      intento de PS2 de sobreescribir el modelo
-- ============================================================

local S = function( path )
    return Pointshop2.GetSetting( "Stop it Slender Integration", path )
end

-- ──────────────────────────────────────────────────────────
--  Rastreo por ronda
-- ──────────────────────────────────────────────────────────
local playersInRound  = {}   -- SteamID → true para los que participaron
local noteCollectors  = {}   -- SteamID → número de notas recogidas esta ronda
local allNotesPlayer  = nil  -- jugador que recogió la última nota (completa el set)
local roundEndHandled = false

local function resetRoundTracking()
    playersInRound  = {}
    noteCollectors  = {}
    allNotesPlayer  = nil
    roundEndHandled = false
end

-- Registra a todos los jugadores activos al inicio de una ronda
local function snapshotPlayers()
    resetRoundTracking()
    for _, ply in pairs( player.GetAll() ) do
        if ply:Team() ~= TEAM_SPECTATOR then
            playersInRound[ ply:SteamID() ] = true
            noteCollectors[ ply:SteamID() ] = 0
        end
    end
end

-- ──────────────────────────────────────────────────────────
--  Inicio de ronda: snapshot cuando InitPostEntity termina
--  (StopItSlenderPRXE no tiene un hook propio de "ronda empezó",
--   pero InitPostEntity siempre lo precede)
-- ──────────────────────────────────────────────────────────
local originalInitPostEntity = GAMEMODE.InitPostEntity

hook.Add( "Think", "SIS_PS2_WaitInitPostEntity", function()
    -- Esperamos a que GAMEMODE esté disponible para parcharlo una sola vez
    if not GAMEMODE or not GAMEMODE.InitPostEntity then return end
    if GAMEMODE._SIS_PS2_Patched then return end

    GAMEMODE._SIS_PS2_Patched = true

    local orig = GAMEMODE.InitPostEntity
    GAMEMODE.InitPostEntity = function( self, ... )
        orig( self, ... )
        -- Pequeño delay para que el spawn de páginas termine
        timer.Simple( 1, function()
            snapshotPlayers()
        end )
    end

    hook.Remove( "Think", "SIS_PS2_WaitInitPostEntity" )
end )

-- ──────────────────────────────────────────────────────────
--  Puntos por MATAR (solo el Slender puede matar)
-- ──────────────────────────────────────────────────────────
hook.Add( "PlayerDeath", "SIS_PS2_SlenderKill", function( victim, inflictor, attacker )
    if victim == attacker then return end
    if not IsValid( attacker ) or not attacker:IsPlayer() then return end

    if attacker:Team() == TEAM_SLENDER and victim:Team() == TEAM_HUMENS then
        local pts = S( "Actions.SlenderKill" )
        if pts and pts > 0 then
            attacker:PS2_AddStandardPoints( pts, "Mato a un humano", true )
        end
    end
end )

-- ──────────────────────────────────────────────────────────
--  Puntos por RECOGER NOTAS
--  StopItSlenderPRXE no tiene un hook nativo de "page collected".
--  La función meta:AddPage() en obj_player_extend.lua es
--  el punto central; la interceptamos de forma segura.
-- ──────────────────────────────────────────────────────────
local meta = FindMetaTable( "Player" )
local originalAddPage = meta.AddPage

meta.AddPage = function( self )
    originalAddPage( self )   -- llama al original primero

    if not IsValid( self ) or self:Team() ~= TEAM_HUMENS then return end

    -- Puntos por nota individual
    local pts = S( "Actions.PageCollected" )
    if pts and pts > 0 then
        self:PS2_AddStandardPoints( pts, "Recogió una nota", true )
    end

    -- Tracking para el bonus de "todas las notas"
    local sid = self:SteamID()
    noteCollectors[ sid ] = ( noteCollectors[ sid ] or 0 ) + 1

    -- ¿Recogió la última nota (completa el set)?
    local maxPages = self:GetMaxPages()
    if maxPages > 0 and self:GetPages() >= maxPages then
        -- Solo asignamos si aún no hay un ganador de todas las notas
        if not allNotesPlayer then
            allNotesPlayer = self
        end
    end
end

-- ──────────────────────────────────────────────────────────
--  FIN DE RONDA
--  StopItSlenderPRXE gestiona el fin de ronda a través de:
--    · DoPlayerDeath: cuando no quedan humanos vivos → Slender gana
--    · (implícitamente) cuando se recogen todas las notas → Humanos ganan
--  Interceptamos RestartRound para dar puntos ANTES del reinicio.
-- ──────────────────────────────────────────────────────────
local function awardRoundEnd( slenderWon )
    if roundEndHandled then return end
    roundEndHandled = true

    Pointshop2.StandardPointsBatch:begin()

    if slenderWon then
        -- Puntos para todos los Slenders activos
        for _, ply in pairs( player.GetAll() ) do
            if ply:Team() == TEAM_SLENDER then
                local pts = S( "RoundWin.SlenderWins" )
                if pts and pts > 0 then
                    ply:PS2_AddStandardPoints( pts, "Slender ganó la ronda" )
                end
            end
        end
    else
        -- Humanos ganaron: puntos a los que sobrevivieron
        for _, ply in pairs( player.GetAll() ) do
            if ply:Team() == TEAM_HUMENS and ply:Alive() then
                local pts = S( "RoundWin.HumanSurvived" )
                if pts and pts > 0 then
                    ply:PS2_AddStandardPoints( pts, "Sobrevivió la ronda" )
                end
            end
        end

        -- Bonus al que completó todas las notas
        if IsValid( allNotesPlayer ) then
            local pts = S( "RoundWin.AllNotes" )
            if pts and pts > 0 then
                allNotesPlayer:PS2_AddStandardPoints( pts, "Recogió todas las notas" )
            end
        end
    end

    Pointshop2.StandardPointsBatch:finish()
    hook.Call( "Pointshop2GmIntegration_RoundEnded" )
end

-- Parchamos RestartRound para interceptar el momento exacto
hook.Add( "Think", "SIS_PS2_PatchRestartRound", function()
    if not GAMEMODE or not GAMEMODE.RestartRound then return end
    if GAMEMODE._SIS_PS2_RRPatched then return end

    GAMEMODE._SIS_PS2_RRPatched = true

    local orig = GAMEMODE.RestartRound
    GAMEMODE.RestartRound = function( self, ... )
        -- Determinar quién ganó ANTES de que se limpie todo
        local humansAlive = #team.GetPlayers( TEAM_HUMENS )
        local slenderWon  = ( humansAlive <= 0 )
        awardRoundEnd( slenderWon )

        orig( self, ... )  -- el gamemode sigue su flujo normal
    end

    hook.Remove( "Think", "SIS_PS2_PatchRestartRound" )
end )

-- ──────────────────────────────────────────────────────────
--  RE-APLICACIÓN DE BONES DEL SLENDER
--  Aunque sh_prevent_visuals bloquea la mayoría de los
--  intentos de PS2, hay un race condition en la 2ª ronda:
--  PlayerSpawn aplica bones y DESPUÉS el timer.Simple(1) de
--  PS2 podría dispararse si la verificación de team llegó
--  tarde. Para eliminar ese riesgo por completo, re-aplicamos
--  los bone mods con un timer propio de ~1.5 s.
-- ──────────────────────────────────────────────────────────
hook.Add( "PlayerSpawn", "SIS_PS2_ReapplySlenderBones", function( ply )
    if ply:Team() ~= TEAM_SLENDER then return end

    -- 1.5 s: suficiente para ejecutarse después del timer(1) de PS2
    timer.Simple( 1.5, function()
        if not IsValid( ply ) then return end
        if ply:Team() ~= TEAM_SLENDER then return end  -- pudo cambiar de equipo

        -- Asegurar modelo correcto
        ply:SetModel( "models/slenderman/slenderman.mdl" )

        -- Re-aplicar modificaciones de huesos
        if GAMEMODE and GAMEMODE.SlenderBoneMods then
            for i = 1, 2 do
                for boneName, v in pairs( GAMEMODE.SlenderBoneMods ) do
                    local bone = ply:LookupBone( boneName )
                    if not bone then continue end
                    ply:ManipulateBoneScale   ( bone, v.scale )
                    ply:ManipulateBoneAngles  ( bone, v.angle )
                    ply:ManipulateBonePosition( bone, v.pos   )
                end
            end
        end
    end )
end )
