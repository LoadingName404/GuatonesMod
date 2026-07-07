# Drive and Seek (DR5VE & SEEK) — guía para Claude

Gamemode de Workshop (id `3253497094`) — escondite con autos: un equipo se esconde manejando, el otro busca. Vehículos propios (`entities/entities/drs_car_base/`), **no usa simfphys** (a diferencia de [[../hlrally/CLAUDE.md|hlrally]]/[[../sandbox/CLAUDE.md|sandbox]]). Tuvo un revert significativo a una versión más estable (commit `9664ab69`) tras agregarse de cero (`03d7fec7`, `02f2f21b`).

## Estado: revertido, no asumir la versión "más nueva" como vigente

El commit `9664ab69` ("Drive And Seek Revertido a una versión más estable") deshizo buena parte de `drs_car_base/cl_camera.lua`, `gamemode/driving.lua`, `gamemode/player.lua` y `gamemode/round.lua` a un estado anterior, y **deshabilitó el uso de comandos de SVGibs "hasta nuevo aviso"** dentro de este gamemode. Si se reactiva SVGibs o se vuelve a tocar la cámara del auto, revisar ese commit para no reintroducir lo que causó la inestabilidad.

## Límite de rondas → MapVote (agregado localmente)

`gamemode/round.lua` tiene un bloque agregado al final de la sección "Round End Conditions" (después de `GM:drs_OnRoundEnded`): convar `drs_maxrounds` (default `8`, `0` desactiva) + `hook.Add("drs_OnRoundEnded", "drs_MapVoteRoundLimit", ...)` que cuenta rondas terminadas (por cualquier motivo — `WIN_TIMESUP`, `WIN_DRIVERSCAUGHT`, `WIN_SEEKERSABANDON`, `WIN_DRIVERSABANDON`, todas pasan por `GM:EndRound` → `hook.Run("drs_OnRoundEnded", ...)`) y llama `PMapVote.Start()` al llegar al límite. **No se tocó el addon [[../../addons/mapvote/CLAUDE.md|MapVote]]** — a diferencia del mecanismo central (`mapvote_autovote` en `sv_autovote.lua`), esta integración vive enteramente del lado del gamemode, gateada con `if PMapVote and PMapVote.Start then` por si el addon no está cargado.

## Estructura

```
gamemode/
  round.lua         # Estados de ronda (ROUND_WAITING, etc.) vía GM:SetRoundState, sincronizado por net "drs_roundstate"
  driving.lua        # GM:StartCommand intercepta el input del jugador en auto — si el auto tiene su propio
                       # StartCommand lo usa, y bloquea el movimiento si el motor está congelado (IsEngineFrozen)
  oxygen.lua          # Medidor de oxígeno bajo el agua (drs_underwater_time) — solo aplica fuera de ROUND_WAITING
  vehicles.lua        # Registro/gestión de los autos jugables
  antistuck.lua        # Lógica anti-traba (vehículos atascados en geometría)
  pingsystem.lua        # Sistema de pings (comunicación sin voz, típico de juegos de escondida)
entities/entities/drs_car_base/   # Entidad de auto propia (cl_camera.lua es la cámara en tercera persona del auto)
scripts/vehicles/drs_car_r5.txt    # Definición del único modelo de auto jugable actualmente (R5)
lua/driveandseek/                  # Soporte adicional (no explorado en detalle — revisar antes de asumir vacío)
```

## Convención al modificar

- Para agregar un auto nuevo: seguir el patrón de `scripts/vehicles/drs_car_r5.txt` + registrar en `vehicles.lua`.
- Cualquier cambio a la cámara/manejo: tener en cuenta que ya hubo un revert por inestabilidad — probar a fondo antes de mergear, no es un gamemode "vanilla estable" como otros.
