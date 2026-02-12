-- ============================================================
--  sh_prevent_visuals.lua
--  Impide que Pointshop2 aplique ítems visuales (skins,
--  hats, trails, playermodel) al jugador que es Slenderman.
--
--  IMPORTANTE – Este archivo es la SOLUCIÓN al bug de la
--  segunda ronda:
--    Ronda 1: PS2 aún carga datos desde DB; sus hooks no
--             actúan todavía → Slender se ve bien.
--    Ronda 2: PS2 ya tiene los ítems en memoria; al llamar
--             PlayerSpawn → SetModel() dispara el hook
--             PS2_PlayerSetModel que re-aplica el skin del
--             jugador ENCIMA del modelo/bones de Slender.
--  Al retornar false aquí bloqueamos todo eso.
-- ============================================================

local function noVisualsOnSlender( ply )
    if not IsValid( ply ) then return end
    if ply:Team() == TEAM_SLENDER then
        return false   -- false = PS2 NO aplica el ítem visual
    end
end

-- Bloquea skins/materiales de PS2 en Slender
hook.Add( "PS2_VisualsShouldShow",    "SIS_NoSlenderVisuals", noVisualsOnSlender )

-- Bloquea playermodels de PS2 en Slender
hook.Add( "PS2_PlayermodelShouldShow","SIS_NoSlenderModel",   noVisualsOnSlender )

-- Bloquea spawns de armas cosméticas de PS2 en Slender
hook.Add( "PS2_WeaponShouldSpawn",    "SIS_NoSlenderWeapons", noVisualsOnSlender )
