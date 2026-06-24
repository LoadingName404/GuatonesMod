# HL Rally — guía para Claude

⚠️ **Esto no es un gamemode de Workshop descargado — es una recreación hecha a medida.** `gamemode/gamemode.lua` lo declara explícitamente: `GM.Author = "Port by AI - Original HL Rally Team"`, `GM.Version = "0.1-alpha"`. Es un port/recreación del juego "HL Rally" (carreras con autos simfphys + checkpoints), construido con asistencia de IA referenciando otros gamemodes de este mismo repo como modelo (`mapdata.lua` dice explícitamente *"Inspired by TTT's weapon/spawn override system (de_dust2_ttt.txt format)"*). Tratarlo como código propio en desarrollo activo (alpha), no como contenido de terceros vendored — los bugs encontrados acá son reales y se siguen arreglando (2 commits recientes de fixes sustanciales, `5e5a6aa8` y `fe2e502f`).

## No deriva de "base" de forma estándar

`hlrally.txt` usa el formato `"GameInfo"` (no el formato clásico `"base" "..."` que usan todos los demás gamemodes de este repo) y **no llama `DeriveGamemode`** de la forma habitual. Consecuencia real ya encontrada: `GM:PlayerLoadout` **nunca se disparaba sola** porque ese hook normalmente lo invoca el gamemode `base` en el flujo de spawn, y HL Rally no lo hereda — hubo que llamarlo a mano desde `GM:PlayerSpawn` (commit `5e5a6aa8`). **Si se agrega un hook nuevo asumiendo comportamiento "estándar" de GMod, confirmar que realmente se dispara acá** — varias cosas que en otros gamemodes son automáticas, en este no lo son.

## Vehículos: simfphys, con fixes de integración propios

Ver [[../../addons/simfphys/CLAUDE.md|simfphys]] (solo se carga para `hlrally` y `sandbox`, vía `gm_initializer.lua`). Bugs reales de la integración ya corregidos en `sv_vehicles.lua`/`init.lua`:
- **Detección de rotación de asiento a 90°**: corregida para comparar `EyeAngles` del jugador ya sentado contra el yaw del vehículo, en vez de comparar el yaw del asiento contra el del vehículo (estaba mal antes).
- **"Hyperspeed walking"**: al salir del vehículo, `GM:PlayerLeaveVehicle` ahora cancela explícitamente la velocidad heredada del auto — si no, el jugador seguía caminando a la velocidad del auto al bajarse.
- `GM:CanExitVehicle` permite salir del auto en carrera activa (antes no se podía).
- `HLR_RespawnAtCheckpoint` conserva la vida del vehículo anterior al respawnear, en vez de dar inmunidad temporal de daño.

## Reglas de carrera (reescritas, commit `5e5a6aa8`)

Sistema actual: la carrera termina **al instante** si todos los corredores llegan, o **tras un grace period** (`hlr_endgrace`, default 30s) una vez que la mitad ya terminó — reemplazó un sistema viejo de DNF por daño/combustible (`HLR_TriggerDNFGrace`, ya eliminado). `hlr_checkpoint` ahora chequea la posición del **jugador**, no la del vehículo, para validar el paso por el checkpoint.

## Debug

`HLR_DEBUG_LEVEL` (0-3, ciclable in-game, sincronizado al cliente vía NWInt `hlr_debug_level` y comando `hlr_debug_sync`) controla cuánto logging imprime el gamemode — default actualmente `0` (bajado de `1` en la reorganización general, ver [[../../addons/scripts/CLAUDE.md|scripts]]). Subir esto a 1+ antes de depurar un problema de carrera/checkpoints.

## Estructura

```
gamemode/
  gamemode.lua    # Metadata (Name/Author/Version) — confirma el origen "Port by AI"
  init.lua        # Lógica principal de carrera, estados, debug
  mapdata.lua     # Parser de archivos de pista: content/maps/<mapa>_hlr.txt (o <mapa>.txt fallback)
                    # Formato: hlr_checkpoint/hlr_startline/hlr_waypoint x y z ax ay az [extra], y "setting: key value"
  sv_categories.lua / cl_categories.lua / cl_carselect.lua   # Selección de categoría/auto
  sv_vehicles.lua  # Spawn e integración con simfphys (ver bugs corregidos arriba)
entities/entities/hlr_checkpoint/, hlr_startline/, hlr_waypoint/, hlr_playerspawn/   # Entidades de pista,
  pobladas por mapdata.lua a partir del .txt de cada mapa — no son SENTs para spawnear a mano normalmente
```

## Convención al modificar

- Para soporte de un mapa nuevo: crear `content/maps/<mapa>_hlr.txt` con el formato que documenta `mapdata.lua` (no hardcodear posiciones en Lua).
- Antes de asumir que un hook de GMod "simplemente funciona", verificar que este gamemode no dependa de la cadena de herencia de `base` para dispararlo (ver sección de arriba).
- Es alpha activo — si algo se ve roto, lo más probable es que sea un bug real pendiente, no una mala configuración del servidor.
