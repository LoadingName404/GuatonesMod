# ULX — guía para Claude

Admin mod de **Team Ulysses** (Workshop id `557962280`), construido encima de [[../ulib/CLAUDE.md|ULib]] (requisito duro — sin ULib, ULX no carga nada). Vanilla de terceros: en este repo, además de la limpieza de metadata, hay **un solo cambio real**: en `lua/ulx/modules/sh/chat.lua`, el comando `!thetime` dice `"El tiempo en UTC es #s."` en vez del string original en inglés (commit `07cbe8e3`) — es la única línea que diverge del upstream, no hay más lógica tocada.

Este es el admin mod que la mayoría de los otros addons de este servidor asumen como presente al consultar permisos (`PermissionInterface.query` de LibK, `ulx.fancyLogAdmin` en los módulos `ulx/modules/sh/*.lua` de [[../mapvote/CLAUDE.md|MapVote]] y [[../pointshop2/CLAUDE.md|PointShop2]]).

## Addons de este servidor que extienden ULX con comandos propios

Todos usan el mismo patrón `ulx.command(...)` documentado abajo, descubierto automáticamente al estar en `lua/ulx/modules/sh/*.lua` de su propio addon — no hace falta nada especial de este addon para que se carguen:

| Addon | Qué agrega |
|---|---|
| [[../ulxcustom/CLAUDE.md|ULXCustom]] | Comandos generales (fun/utility/teleport/chat/rcon) + un sistema de cámara en tercera persona reescrito localmente |
| [[../zs_ulx_custom/CLAUDE.md|ZS ULX Custom]] | Comandos de administración específicos de Zombie Survival (categoría "Noon ZS Module") |
| [[../ttt%20ulx/CLAUDE.md|TTT ULX]] | Comandos y panel XGUI específicos de Trouble in Terrorist Town (categorías "TTT Admin"/"TTT Fun"/"TTT Voting") |
| [[../mapvote/CLAUDE.md|MapVote]] | `!mapvote`/`!gmvote` vía ULX (alternativa a su propio sistema sin ULX) |
| [[../pointshop2/CLAUDE.md|PointShop2]] | Permisos de gestión de la tienda (`pointshop2 manageitems`, etc.) |

Si dos de estos addons (o uno de estos y el core de ULX) registran la misma `CATEGORY_NAME` (p.ej. "Utility", "Fun", "Chat", "Rcon" se repiten entre el core y ULXCustom), sus comandos simplemente aparecen listados juntos en XGUI bajo esa categoría — no hay conflicto, pero sí puede ser confuso al buscar un comando en la UI.

## Carga (sin autorun propio)

ULX **no tiene `lua/autorun/`**. Se engancha al punto de extensión genérico de ULib: `lua/ulib/modules/ulx_init.lua` (sí, dentro del addon `ulx`, pero en la ruta `lua/ulib/modules/` para que el escaneo de ULib lo detecte) hace `include("ulx/init.lua")` (server) o `include("ulx/cl_init.lua")` (client). Desde ahí, `ulx/init.lua` incluye en orden: `sh_defines` → `lib` → `base` → `sh_base` → todos los `modules/*.lua` (server-only, hoy vacío salvo lo que se agregue) → todos los `modules/sh/*.lua` → `end.lua`.

`modules/sh/*.lua` se descubren con `file.Find` automático — **un módulo nuevo en `lua/ulx/modules/sh/` se carga solo**, no hace falta registrarlo. `modules/cl/*.lua` (cliente) igual.

## Definir un comando — el patrón `ulx.command`

```lua
local CATEGORY_NAME = "Fun" -- agrupa en XGUI

function ulx.miComando( calling_ply, target_ply, valor )
    -- ULib.cmds.CallingPlayerArg se agrega solo (ver sh_base.lua:61), no hay que declararlo
    ulx.fancyLogAdmin( calling_ply, "#A hizo algo a #T", target_ply )
end
local cmd = ulx.command( CATEGORY_NAME, "ulx micomando", ulx.miComando, "!micomando" )
cmd:addParam{ type = ULib.cmds.PlayerArg }
cmd:addParam{ type = ULib.cmds.NumArg, min = 0, max = 100, default = 50, ULib.cmds.optional, ULib.cmds.round }
cmd:defaultAccess( ULib.ACCESS_ADMIN )
cmd:help( "Descripción para XGUI" )
cmd:setOpposite( "ulx unmicomando", {_, _, true}, "!unmicomando" ) -- opcional, comando inverso
```
- El 4to argumento de `ulx.command` es el/los alias de chat (`"!slap"` o `{"!tp","!teleport"}`); el 5to (`hide_say`) oculta el eco en chat; el 6to (`nospace`) evita partir el resto de args por espacios; el 7mo (`unsafe`) marca el comando como peligroso (usado por `rcon`, `exec`, `cexec`, `ban` — requieren confirmación extra en XGUI).
- `ulx.fancyLog`/`ulx.fancyLogAdmin` formatean con placeholders `#A` (admin), `#T` (target) — son los que generan el log y el eco en chat/consola (controlado por las convars `logEcho*` de `log.lua`, ver [[../ulib/CLAUDE.md|ULib]]).
- Esto es exactamente el patrón que copian los módulos `lua/ulx/modules/sh/*.lua` de otros addons de este repo (MapVote, PointShop2) — si hay que agregar un comando admin a un addon propio, copiar de ahí o de acá, no reinventar el wrapper.

## Categorías de comandos (`lua/ulx/modules/sh/`)

| Archivo | Categoría XGUI | Comandos destacados |
|---|---|---|
| `fun.lua` (el más grande, ~1000 líneas) | Fun | `slap`, `whip`, `slay`/`sslay` (silent), `ignite`/`unigniteall`, `playsound`, `freeze`, `god`, `hp`, `armor`, `cloak`, `blind`, `jail`/`jailtp`, `ragdoll`, `maul`, `strip` |
| `chat.lua` | Chat | `psay` (privado), `asay`/`tsay`/`csay` (anuncios), `thetime` (la línea modificada localmente), `gimp`, `mute`, `gag` |
| `teleport.lua` | Teleport | `bring`, `goto`, `send`, `teleport`/`tp`, `return` |
| `user.lua` | (gestión de usuarios/grupos) | `adduser(id)`, `removeuser(id)`, `userallow(id)`/`userdeny(id)`, `addgroup`, `renamegroup`, `removegroup`, `groupallow`/`groupdeny`, `setGroupCanTarget` — la contraparte por consola/chat de lo que XGUI hace gráficamente sobre `ULib.ucl`. |
| `util.lua` | Utility | `who`, `version`, `map`, `kick`, `ban`/`banid`/`unban`, `noclip`, `spectate`, `debuginfo`, `resettodefaults` |
| `vote.lua` | Voting | `vote`/`stopvote`, `votemap`/`votemap2`/`veto`, `votekick`, `voteban` — sistema de votación nativo de ULX, **independiente y separado** del addon [[../mapvote/CLAUDE.md|MapVote]] (que tiene su propio `!mapvote`/RTV). Si ambos están activos pueden pisarse — confirmar cuál se quiere usar antes de tocar convars de votación. |
| `rcon.lua` | Rcon | `rcon`, `luarun`, `exec`, `cexec`, `ent` — todos marcados `unsafe` |
| `menus.lua`, `userhelp.lua` | — | Soporte de menús de chat (`!menu`) y ayuda in-game |

## XGUI (`lua/ulx/xgui/` + `lua/ulx/modules/cl/xgui*.lua`)

Panel gráfico de administración (cliente). `xgui_client.lua`/`xgui_helpers.lua` son el framework de paneles; cada pestaña vive en su propio archivo: `groups.lua` (la más grande, ~1300 líneas — gestión de grupos/usuarios/permisos, espejo gráfico de `user.lua`), `bans.lua`, `commands.lua` (lista todos los comandos registrados con su access), `maps.lua`, `settings.lua` (+ `settings/client.lua`, `settings/server.lua`), `gamemodes/sandbox.lua` (límites de sandbox). Cada panel cliente tiene su contraparte `xgui/server/sv_*.lua` que valida permisos y aplica el cambio server-side — **nunca confiar en datos del panel cliente sin que el `sv_*` correspondiente vuelva a chequear `ucl.query`**.

## Archivos generados en `data/ulx/` (`lua/ulx/data.lua`)

Al primer arranque, ULX escribe (si no existen) `adverts.txt`, `banmessage.txt`, `banreasons.txt`, `config.txt`, `downloads.txt`, `gimps.txt`, `sbox_limits.txt`, `votemaps.txt`, `motd.txt` — **no se pueden distribuir empaquetados por las reglas de Steam Workshop**, por eso se generan en código (`lua/ulx/data.lua` tiene el contenido completo de cada uno). Esto es la fuente de verdad de qué contenido *default* trae cada archivo de config; si uno de esos archivos en `data/ulx/` se corrompe o se borra, comparar contra `data.lua` antes de asumir que el default cambió. `config.txt` además soporta overrides por mapa/gamemode (`data/ulx/maps/<mapa>/config.txt`, `data/ulx/gamemodes/<gm>/config.txt`).

## Convenciones

- `CATEGORY_NAME` es local a cada módulo — si dos módulos (de cualquier addon) usan el mismo nombre de categoría, sus comandos se listan juntos en XGUI; usar un nombre nuevo y descriptivo si se agrega una categoría propia.
- Comandos marcados `unsafe` (`rcon`, `exec`, `cexec`, `ban`, etc.) llevan ese flag a propósito — no quitarlo al copiar el patrón salvo que el comando nuevo sea igual de irreversible/peligroso y se quiera ese resguardo extra en XGUI.
