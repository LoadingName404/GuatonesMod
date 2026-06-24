# DeathRun — guía para Claude

Gamemode de terceros "DeathRun" (CS:S-style — un equipo activa trampas, el otro corre). Cambios locales puntuales (4 commits): causas de muerte personalizadas, fix de logros/stopitslender compartido, e intento de integrar el cambio de mapa con MapVote central (que **tiene un bug**, ver abajo).

## ⚠️ La integración con MapVote central no funciona — bug real, no característica

`gamemode/mapvote/sv_mapvote.lua` (el mapvote **bundleado propio** de DeathRun, distinto del addon [[../../addons/mapvote/CLAUDE.md|MapVote]]) usa el global **`MV`** (`MV.MapList`, `MV.Players`, etc. — ver `sh_mapvote.lua`). El commit `d41877fc` ("ActMod y MapVote") intentó hacer que, al terminar la votación interna, delegara el cambio de mapa al addon central en vez de hacer `changelevel` directo:

```lua
if MapVote and MapVote.Start then
    PMapVote.Start()
else
    RunConsoleCommand("changelevel", nextmap)  -- fallback
end
```

El problema: **el global que se chequea es `MapVote`, pero DeathRun nunca define ese global** (el suyo es `MV`; el addon central usa `PMapVote`; el global `MapVote` solo existe dentro de [[../prop_hunt/CLAUDE.md|Prop Hunt Enhanced]]). Como resultado, `MapVote` es siempre `nil` en este gamemode y **la condición nunca se cumple** — siempre cae al `else` y hace `RunConsoleCommand("changelevel", nextmap)` directo, exactamente el comportamiento que el commit decía estar reemplazando. El mismo patrón (con el mismo bug) está en [[../zombiesurvival/CLAUDE.md|Zombie Survival]]'s `GM:LoadNextMap`.

**Si se quiere que esto funcione de verdad**, el chequeo correcto sería `if PMapVote and PMapVote.Start then PMapVote.Start() end` (sin la variable `MapVote` de por medio).

## PointShop — soporte propio, no vía módulo de addon

`gamemode/sh_pointshopsupport.lua` detecta en runtime cuál sistema de puntos está instalado (`PS` = PointShop 1, `Pointshop2` = [[../../addons/pointshop2/CLAUDE.md|PointShop2]]) y otorga recompensas directamente (`deathrun_pointshop_finish_reward`, `deathrun_pointshop_kill_reward`, `deathrun_pointshop_win_reward`) — **a diferencia de otros gamemodes, que se integran a PointShop2 vía un módulo `ps2/modules/*_integration/`, DeathRun tiene su propia detección hardcodeada acá**. Si se necesita ajustar la recompensa de PS2 en DeathRun, es este archivo, no un módulo de PointShop2.

## Estructura

```
gamemode/
  roundsystem/   # sh_round.lua / sv_round.lua / cl_round.lua — control de rondas
  zones/          # sh_zone.lua / sv_zone.lua / cl_zone.lua — zonas de mapa (inicio/trampas/meta)
  mapvote/        # Mapvote bundleado propio (global MV) — ver advertencia arriba
  sh_buttonclaiming.lua   # Sistema de "quién activó qué botón/trampa"
  sh_definerounds.lua     # Definición de duración/límite de rondas
  sh_mapsettings.lua      # Configuración por mapa
  sh_statistics.lua        # Estadísticas (separado de map_statistics.txt del mapvote bundleado)
  sh_pointshopsupport.lua  # Ver sección de PointShop arriba
entities/weapons/   # Roster completo de armas de Counter-Strike: Source (ak47, deagle, famas, glock, m4a1, etc.)
                      # — DeathRun corre con el arsenal de CS:S, no con armas propias
useful_stuff/zones/  # Archivos .txt de zonas pre-configuradas por mapa (uno por cada mapa deathrun_* soportado)
```

## Convención al modificar

- Para soporte de un mapa nuevo: agregar su archivo de zonas en `useful_stuff/zones/deathrun_<mapa>.txt` siguiendo el formato de los existentes, no hardcodear zonas en Lua.
- Si se corrige el bug de MapVote (sección de arriba), aplicar el mismo fix también en Zombie Survival (mismo bug, mismo origen).
