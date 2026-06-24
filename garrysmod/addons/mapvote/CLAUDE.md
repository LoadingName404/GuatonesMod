# MapVote — guía para Claude

Addon de votación de mapas/gamemodes + RTV. Guía de uso para humanos (comandos, convars, config) en [README.es.md](README.es.md) — leer eso primero para cualquier duda de comportamiento visible. Este archivo es para no tener que releer ~8000 líneas de código (sobre todo `cl_mapvote.lua`, 4300 líneas) cada vez que se toca algo.

## Carga y estructura

```
lua/autorun/mapvote.lua          # Entry point. Define PMapVote, lee/migra config.txt y gamemodes.json,
                                   # registra comandos de chat sin ULX, y al final hace:
                                   #   include("mapvote/sv_mapvote.lua") + include("mapvote/rtv.lua")  (server)
                                   #   include("mapvote/cl_mapvote.lua")                                (client)
lua/mapvote/sv_mapvote.lua        # Lógica server: PMapVote.Start/Cancel/Change/Statistics, armado de listas
                                   # de mapas/gamemodes, ratings, sync de versión a clientes.
lua/mapvote/cl_mapvote.lua        # Todo el menú VGUI (mvmenu, panel de votación, editor de listas, idiomas,
                                   # descarga de previews de Steam Workshop). Archivo enorme, ir por nombre de función.
lua/mapvote/rtv.lua               # Rock The Vote (RTV2). Lee mapvote/config.txt UNA SOLA VEZ al cargar (ver abajo).
lua/autorun/server/sv_autovote.lua # Auto-mapvote: detecta fin de ronda/tiempo por gamemode y llama PMapVote.Start().
lua/autorun/client/cl_autovote.lua # Solo cliente, mínimo (10 líneas).
lua/ulx/modules/sh/mapvote.lua    # Comandos ULX !mapvote / !gmvote (envuelven PMapVote.Start/Cancel).
```

Sin ULX instalado, `autorun/mapvote.lua` registra sus propios `concommand.Add` y un hook `PlayerSay` para `!mapvote`/`!gmvote`/`!unmapvote`/`!ungmvote` (solo SuperAdmin). Con ULX, esos comandos los reemplaza `ulx/modules/sh/mapvote.lua` (acceso Admin vía ULX, `!mapvote`/`!gmvote` con cooldown/parámetro de tiempo) — el fallback sin ULX es solo teórico, **en la práctica MapVote depende de [[../ulx/CLAUDE.md|ULX]]** para administrarse en este servidor.

## Persistencia (todo en `garrysmod/data/mapvote/`)

| Archivo | Contenido | Notas |
|---|---|---|
| `config.txt` | `PMapVote.Config` (RTV%, cooldowns, `allowRTV`, etc.) | **Se lee una sola vez al cargar el addon** (inicio de servidor / recarga de gamemode). Editarlo a mano o desde `mvmenu` en caliente NO actualiza `rtv.lua` (tiene su propia copia `xconfig` leída también solo al cargar). Hay que reiniciar/recargar para que un cambio de RTV tenga efecto real. |
| `gamemodes.json` | Lista de gamemodes habilitados para votar + prefijos de mapa | Soporta prefijos separados por coma (`"ttt_,de_,cs_"`); `autorun/mapvote.lua` migra automáticamente entradas viejas con un solo prefijo al formato de lista. |
| `recentgamemodes.json` | Historial de gamemodes recientes (para no repetir en la votación) | |
| `playercountdependinggamemodes.json` | **Obsoleto**, se borra automáticamente al detectarlo (`autorun/mapvote.lua` ~línea 428) | No recrear este archivo. |
| `exported/*.txt` | Salida de `mapvote_writeAddonListToFile` / `mapvote_writeGamemodeListToFile` / `mapvote_genGamemodeNameList` | Solo debug/diagnóstico manual. |

## Servicio externo `katzenpalast.myfritz.link:3000`

El addon original llama a un servidor de terceros (del autor) para enriquecer metadata de mapas: Workshop IDs faltantes, tamaños de mapa, iconos, listas de mapas CSS. Estas llamadas siguen activas en `autorun/mapvote.lua` (`gmod-request_missing_wsid`, `gmod-provide_mappack_wsidlist`, `gmod-ask_missing_maps`, `gmod-send_missing_icon_wsid`, `gmod-map_sizes`, `gmod-get_mapsizes`) y en `sv_mapvote.lua` (`PMapVote.Change` hace `http.Post(".../gmod-send_playcount", ...)` cada vez que cambia el mapa/gamemode, reportando playcount).

**Ya se quitó** (commit `209860aa`) el único hook que llamaba a ese host en cada `PlayerConnect` para chequear versión (`PSY_MapVoteSendVersionInfo` ahora es la sync de versión entre server/cliente local, no contra el host externo). El resto de las llamadas **quedaron a propósito sin decidir** — si se quiere privacidad/cero tráfico externo total, falta evaluar y cortar también `gmod-send_playcount` y las de `autorun/mapvote.lua`. No asumir que ya están todas eliminadas.

## RTV (`mapvote/rtv.lua`)

- `RTV2.CanVote` revisa, en orden: `xconfig.allowRTV` → cooldown personal → cooldown global (`_ActualWait`) → si hay votación en curso (`GetGlobalBool("In_Voting")`) → si ya votó → si ya se está cambiando de mapa → mínimo de jugadores.
- Comportamiento especial por gamemode en `RTV2.Start()`: en `terrortown` y `deathrun` espera a que termine la ronda actual (`TTTEndRound`/`RoundEnd`) antes de iniciar `PMapVote.Start`; en cualquier otro gamemode, espera 4s fijos.
- Si `RTV` (de otro addon, p.ej. un RTV viejo de gamemode) ya existe como global al cargar, este archivo lo reemplaza (`RTV = RTV2`) en vez de coexistir. **Caso real confirmado**: [[../../gamemodes/thehidden/CLAUDE.md|The Hidden]] define su propio `RTV = {}` nativo (`gamemode/rtv/sv_rtv.lua`) — queda reemplazado por `RTV2` apenas este addon carga, ya que MapVote no está gateado por `gm_initializer.lua` y siempre se incluye.

## Auto-mapvote por gamemode (`autorun/server/sv_autovote.lua`)

Tabla `mapvote_autovote` mapea `gamemode → {convarName, convarValue default, hookName}`. El `hookName` es el hook específico de cada gamemode que indica "ronda terminada"; cuando se detecta, compara contra la convar de rondas/tiempo máximo y dispara `PMapVote.Start()`. **Para soportar un gamemode nuevo**: agregar una entrada a esta tabla (o a `PMapVote.extendGamemodeBlacklist` si NO debe tener auto-mapvote) con el hook correcto de fin de ronda de ese gamemode — no inventar un mecanismo aparte. `zombiesurvival` y `horde` están además en `extendGamemodeBlacklist` (no usan rondas tradicionales) y `horde` recibe un net adicional `mapvote_removeHUD` para limpiar su HUD propio antes de votar.

## Convenciones / gotchas

- El namespace global es `PMapVote` (server+shared) y `RTV2` (RTV). No confundir con el `RTV` que pueda traer otro addon — ver nota arriba.
- `mapvote_debug` (convar) activa `PrintTable`/logging condicional en varios puntos de `autorun/mapvote.lua` y `sv_autovote.lua` — usarlo antes de instrumentar prints manuales nuevos.
- `cl_mapvote.lua` es el archivo más grande y el que más cambia visualmente (menú, descarga de previews de Workshop, editor de listas). Si el cambio es de UI, casi seguro va ahí; si es de reglas de votación/timers, va en `sv_mapvote.lua` o `rtv.lua`.
- El sistema de "pesos de gamemodes" (`GamemodeWeights`) fue eliminado por completo (commit `209860aa`) — no reintroducirlo asumiendo que es la forma de priorizar gamemodes en la votación; el mecanismo actual es vía `gamemodes.json` + listas recientes.
