# The Hidden — guía para Claude

Gamemode clásico "The Hidden": un depredador invisible/sigiloso (Stalker) vs. marines. Vanilla con ajustes puntuales (6 commits): voz de espectador siempre global, playermodel default de TTT aplicado por defecto, refactor de voice chat compartido, y un arma de cámara agregada.

## RTV nativo — reemplazado en runtime por el del addon MapVote

`gamemode/rtv/sv_rtv.lua` define su propio sistema RTV nativo con el global **`RTV = {}`** (prefijos de mapa propios: `ts_`, `thestalker_`, `stalker_`, `de_`, `dm_`, `cs_`). Esto **es exactamente el global que [[../../addons/mapvote/CLAUDE.md|MapVote]] (`lua/mapvote/rtv.lua`) detecta y reemplaza**: si `RTV` ya existe al cargar el addon, hace `RTV = RTV2` — o sea, en este gamemode el RTV nativo queda **superseded** por el del addon central apenas carga (que sí está siempre activo, no gateado por `gm_initializer.lua`). En la práctica, `!rtv` en este gamemode lo maneja MapVote, no este archivo — confirmar esto antes de depurar un problema de RTV acá.

## `weapon_hdn_camera.lua` — agregado localmente

Arma de cámara de fotos (commit `2966e6ef`), adaptación del mismo agregado hecho en [[../zombiesurvival/CLAUDE.md|Zombie Survival]] (`weapon_zs_photocam`) — mismo commit, mismo propósito (flash/zoom/jpeg), pero implementación separada por gamemode. Si se actualiza una, revisar si la otra necesita el mismo cambio.

## Estructura

```
gamemode/
  config.lua / sh_loadout.lua / sv_loadout.lua   # Equipo inicial por rol (Hidden/Marine)
  sv_rounds.lua    # Control de rondas
  sv_player.lua / sv_player_ext.lua   # Incluye el fix de voz de espectador y playermodel default de TTT
  rtv/              # Ver advertencia arriba
entities/weapons/weapon_hdn_*.lua   # Roster de armas de marines (357, ak47, deagle, glock, knife, m16, m3,
  mp5, p228, p90, sg550, ump, tranq, stimpack, minas) + weapon_hdn_camera (local)
entities/entities/hdn_mine/, hdn_smine/, hdn_minelaser/, hdn_grenade/, hdn_ammobox/, hdn_droppedgun/
```

## Convención al modificar

No tocar `gamemode/rtv/` esperando que cambie el comportamiento real de `!rtv` en este gamemode — el reemplazo en runtime lo hace el addon MapVote. Para cambiar reglas de RTV (cooldown, % de jugadores, etc.), es en `addons/mapvote/lua/mapvote/rtv.lua` o su `config.txt`, no acá.
