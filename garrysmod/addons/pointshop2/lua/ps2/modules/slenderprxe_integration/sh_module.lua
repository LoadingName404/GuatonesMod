-- ============================================================
--  Pointshop2 - Stop it Slender! Integration Module
--  Autor: Custom (basado en la estructura de módulos de PS2)
-- ============================================================
local MODULE = {}

MODULE.Name              = "Stop it Slender Integration"
MODULE.Author            = "Custom"
MODULE.RestrictGamemodes = { "stopitslenderprxe" }  -- engine.ActiveGamemode() debe devolver esto

MODULE.Blueprints   = {}
MODULE.SettingButtons = {}  -- sin configurador de UI por ahora

MODULE.Settings = {}
MODULE.Settings.Shared = {}

-- Ajustes SOLO del servidor (no se envían al cliente)
MODULE.Settings.Server = {

    RoundWin = {
        info = { label = "Recompensas al ganar ronda" },

        SlenderWins = {
            value   = 300,
            label   = "Slender gana (mata a todos)",
            tooltip = "Puntos otorgados al Slenderman cuando elimina a todos los humanos.",
        },

        HumanSurvived = {
            value   = 500,
            label   = "Humano sobrevive",
            tooltip = "Puntos otorgados a cada humano que sobrevive hasta el final de la ronda.",
        },

        AllNotes = {
            value   = 1000,
            label   = "Humano recoge TODAS las notas",
            tooltip = "Bonus extra para el humano que recogió la última nota completando el set.",
        },
    },

    Actions = {
        info = { label = "Recompensas por acciones" },

        SlenderKill = {
            value   = 50,
            label   = "Slender mata a un humano",
            tooltip = "Puntos que recibe el Slenderman por cada humano que mata.",
        },

        PageCollected = {
            value   = 50,
            label   = "Humano recoge una nota",
            tooltip = "Puntos que recibe un humano cada vez que recoge una nota.",
        },
    },
}

-- Para el sistema de Drops: jugadores que pueden recibir drops al final de ronda
function MODULE.GetPlayersForDrops()
    local out = {}
    for _, v in pairs( player.GetAll() ) do
        if v:Team() ~= TEAM_SPECTATOR then
            table.insert( out, v )
        end
    end
    return out
end

Pointshop2.RegisterModule( MODULE )
Pointshop2.NotifyGamemodeModuleLoaded( "stopitslenderprxe", MODULE )
