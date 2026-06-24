# MelonBomber — guía para Claude

Gamemode estilo Bomberman (sandías como bombas). Reemplazó a un gamemode anterior llamado "Slashers" (commit `1c60922b`, "+MelonBomber y -Slashers"). Tiene cambios locales reales no triviales: un sistema de victorias persistentes agregado de cero, y una reescritura grande de límites de ronda.

## Sistema de victorias persistentes — 100% agregado localmente

`gamemode/sv_wins.lua` (135 líneas, nuevo en el commit `16edca06` "Loadingurl y fastdl") + `cl_wins.lua` (25 líneas, nuevo): victorias por jugador guardadas en **SQLite nativo de GMod** (`sql.Query`, tabla `mb_wins(steamid, name, wins)`), persistentes entre mapas y reinicios de servidor — no existe en el MelonBomber original. Sincroniza al cliente vía `net "mb_wins_sync"` → tabla global `MB_Wins[steamid] = {name, wins}`. Tiene logging propio activable (`DBG = true` en ambos archivos, separado del logging del resto del gamemode). Si se necesita mostrar/usar el contador de victorias en otro lado (HUD, scoreboard), leer de `MB_Wins` en cliente o de la tabla `mb_wins` en servidor — no reimplementar el tracking.

## Límites de ronda — reescrito, no es el sistema original

`init.lua` y `sv_rounds.lua` tuvieron una reescritura grande (commit `b7f9b503`, ~500 líneas tocadas entre ambos) para agregar límite de rondas configurable (a petición explícita, mismo commit que agregó límites a Trash Compactor y renombró equipos de EFT). Si hay que ajustar cuántas rondas dura una partida, es en estos 2 archivos, no en `sh_config.lua`.

## Arquitectura

```
gamemode/
  sh_class.lua          # Mini-framework OOP propio (MBclass() / accessor / loadInstance) usado por la
                          # generación de arena — no es middleclass de LibK ni nada de otro addon, es propio
                          # de este gamemode.
  sv_arenagenerator.lua  # ClassGenerator: genera la arena (paredes, contenedores, cajas) sobre una grilla
  sv_grid.lua / sv_arena.lua   # Grilla del mapa y estado de la arena activa
  maptypes/classic.lua, classicplus.lua, rings.lua   # Variantes de layout de arena
  sv_bot.lua             # IA de bots nativa (GM:BotMove) — propia de este gamemode, no D3bot ni ZSBOTS
  sh_pickups.lua          # Power-ups (texto/descripciones editado localmente, commit 7f10470e)
  sv_mapvote.lua          # Mapvote bundleado propio (mismo patrón que [[../deathrun/CLAUDE.md|DeathRun]]/
                          # [[../prop_hunt/CLAUDE.md|Prop Hunt]] — revisar si compite con el addon central
                          # [[../../addons/mapvote/CLAUDE.md|MapVote]] antes de tocar votación de mapa acá)
  sv_realism.lua, sh_condef.lua, sh_config.lua   # Config/reglas generales
entities/weapons/weapon_mu_knife/, weapon_rp_hands/   # Prefijos "mu"/"rp" sugieren orígenes en otros
  gamemodes de la misma familia (Murder/RP) — son las únicas armas, el resto del gameplay es las bombas
```

## Convención al modificar

- Para victorias/estadísticas: usar `mb_wins` (SQLite) y el patrón `WinsLog`/`DBG`, no agregar un sistema paralelo.
- Para una arena/mapa nuevo: agregar un archivo en `maptypes/` siguiendo el patrón de `classic.lua` en vez de hardcodear en `sv_arenagenerator.lua`.
- No asumir que `sv_mapvote.lua` de este gamemode es el mismo sistema que el addon central — confirmar antes de depurar un problema de votación.
