# The Hidden — guía para Claude

Gamemode clásico "The Hidden": un depredador invisible/sigiloso (Stalker) vs. marines. Vanilla con ajustes puntuales: voice chat por equipo/estado de ronda (ver abajo), playermodel default de TTT aplicado por defecto, y un arma de cámara agregada.

## Voice chat — `GM:PlayerCanHearPlayersVoice` (sv_player.lua)

- **`ROUND_WAITING` / `ROUND_ENDED`** (lobby, entre rondas): todos se escuchan entre todos, en global.
- **`ROUND_PREPARING` / `ROUND_ACTIVE`** (ronda en curso, incluye la preparación): el voice chat depende de si el que **habla** es Stalker/Human o es muerto/espectador:
  - Si habla un Stalker o Human → lo escuchan **todos** (Stalker, Humans y muertos/espectadores) en **espacial** (proximidad 3D).
  - Si habla un muerto/espectador → solo lo escuchan otros muertos/espectadores, en **global**. Los vivos (Stalker/Human) no lo escuchan en absoluto.
- En la práctica esto significa: Stalker y Humans nunca escuchan a los muertos durante la ronda; los muertos sí escuchan a los vivos (espacial, para seguir la partida) y se escuchan entre ellos en global (para comentar sin restricción).

## RTV nativo — reemplazado en runtime por el del addon MapVote

`gamemode/rtv/sv_rtv.lua` define su propio sistema RTV nativo con el global **`RTV = {}`** (prefijos de mapa propios: `ts_`, `thestalker_`, `stalker_`, `de_`, `dm_`, `cs_`). Esto **es exactamente el global que [[../../addons/mapvote/CLAUDE.md|MapVote]] (`lua/mapvote/rtv.lua`) detecta y reemplaza**: si `RTV` ya existe al cargar el addon, hace `RTV = RTV2` — o sea, en este gamemode el RTV nativo queda **superseded** por el del addon central apenas carga (que sí está siempre activo, no gateado por `gm_initializer.lua`). En la práctica, `!rtv` en este gamemode lo maneja MapVote, no este archivo — confirmar esto antes de depurar un problema de RTV acá.

## `weapon_hdn_camera.lua` — agregado localmente

Arma de cámara de fotos (commit `2966e6ef`), adaptación del mismo agregado hecho en [[../zombiesurvival/CLAUDE.md|Zombie Survival]] (`weapon_zs_photocam`) — mismo commit, mismo propósito (flash/zoom/jpeg), pero implementación separada por gamemode. Si se actualiza una, revisar si la otra necesita el mismo cambio.

## Selección del próximo Stalker (Hidden) — `GM.Hidden.SelectMode`

Este server usa `SelectMode = 3` (config.lua:89), el modo ponderado por daño. `GM.Hidden.LimitRounds = true` y `GM.Hidden.MaxRounds = 3` (config.lua:90-91) topan a un mismo jugador a un máximo de 3 rondas consecutivas como Stalker.

- **Si matan al Stalker** → `GM:OnHiddenDeath` (init.lua) marca `ShouldChangeHidden = true` y, en modo 3, `hidden_select_funcs[3]` (init.lua) sortea al próximo Stalker con peso = daño infligido por cada jugador (`ply:GetHiddenDamage()`, ver sv_player_ext.lua).
- **Si el Stalker gana la ronda (sobrevive)** → antes simplemente seguía siendo el mismo Stalker hasta tope de `MaxRounds`, sin importar lo cerca que estuvo de morir. Esto se rebalanceó (commit local, sin upstream): `GM:OnWin` (sv_rounds.lua) ahora llama a `GM:RerollSurvivingHidden()` (init.lua) cada ronda que el Stalker gana y no llegó al tope — hace el mismo sorteo ponderado, pero agrega al propio Stalker como candidato con peso = su vida restante (`hdn:Health()`). Ej.: si dos jugadores le hicieron 20 y 50 de daño y el Stalker terminó con 30 de vida, las probabilidades son 20%/50%/30% respectivamente. El resultado se guarda en `GAMEMODE.eRerolledHidden` (no confundir con `eForcedHidden`, que es el forzado por admin) y lo consume `GM:SelectNewHidden()` en la próxima `ROUND_PREPARING`.
- El tope duro de `MaxRounds` sigue aplicando igual: si se alcanza, se fuerza el cambio sin sorteo.
- `ply:GetHiddenDamage()` se resetea en `PLY:ResetData()` (sv_player.lua), llamado en `GM:PlayerSpawn` — es decir, después de que corre la selección, no antes. Por eso el daño de la ronda recién terminada sigue disponible tanto en `OnHiddenDeath` como en `OnWin`.

## Estructura

```
gamemode/
  config.lua / sh_loadout.lua / sv_loadout.lua   # Equipo inicial por rol (Hidden/Marine)
  sv_rounds.lua    # Control de rondas
  sv_player.lua / sv_player_ext.lua   # Incluye voice chat (ver sección arriba) y playermodel default de TTT
  rtv/              # Ver advertencia arriba
entities/weapons/weapon_hdn_*.lua   # Roster de armas de marines (357, ak47, deagle, glock, knife, m16, m3,
  mp5, p228, p90, sg550, ump, tranq, stimpack, minas) + weapon_hdn_camera (local)
entities/entities/hdn_mine/, hdn_smine/, hdn_minelaser/, hdn_grenade/, hdn_ammobox/, hdn_droppedgun/
```

## Convención al modificar

No tocar `gamemode/rtv/` esperando que cambie el comportamiento real de `!rtv` en este gamemode — el reemplazo en runtime lo hace el addon MapVote. Para cambiar reglas de RTV (cooldown, % de jugadores, etc.), es en `addons/mapvote/lua/mapvote/rtv.lua` o su `config.txt`, no acá.
