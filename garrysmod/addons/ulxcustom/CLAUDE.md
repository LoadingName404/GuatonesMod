# ULXCustom — guía para Claude

Paquete de comandos extra para [[../ulx/CLAUDE.md|ULX]], originalmente de **Cobalt77 & Zero** (créditos en `sh_notepad.lua`/`cc_util.lua`), con **modificaciones locales activas y frecuentes** — a diferencia de `ulx`/`ulib` (casi vanilla), este addon tiene historial real de cambios, sobre todo en el sistema de tercera persona. Se engancha al mismo punto de extensión que cualquier módulo de ULX: `lua/ulx/modules/sh/*.lua` se carga automático por `file.Find` (ver [[../ulx/CLAUDE.md|ULX]]) — no hay loader propio.

## Estructura

```
lua/autorun/
  sh_notepad.lua            # Notepad compartido entre admins (1 a la vez, con candado vía PData) — !notepad/!notes
  server/sv_dban.lua        # Tracking de jugadores desconectados (steamid/nick/ip/hora) para revisar después
  server/sv_ucc_logic.lua   # Networking de soporte para comandos de cc_util.lua (sendcmds, listfriends)
  client/cl_dban.lua, client/cl_soundlist.lua   # UI cliente de soundlist y dban
  server/sv_soundlist.lua   # Lista de sonidos reproducibles por admin (!soundlist)

lua/ulx/modules/sh/        # Comandos ULX reales (categoría entre paréntesis)
  cc_fun.lua        (Fun)      # explode, launch, gravity, speed, model, jumppower, frags, giveammo, scale, shock
  cc_util.lua       (Utility)  # give, maprestart, stopsounds, multiban, dban, sban, fakeban, hide, administrate,
                                 # enter/exit, forcerespawn, serverinfo, timescale, friends, watch/watchlist,
                                 # timedcmd/cancelcmd — Y el sistema de cámara en tercera persona (ver abajo)
  cc_teleport.lua   (Teleport)  # fbring, fteleport, setwarp, warp
  cc_effects.lua    (¿?)        # trail, material, color
  cc_chat.lua       (Chat)      # tsaycolor, sasay, csaycolor, notifications
  cc_voting.lua     (Voting)    # votegag/unvotegag, votemute/unvotemute
  cc_rcon.lua       (Rcon)      # sendlua, url, convar, runscript, runscriptcl
  cc_hook.lua       (Rcon)      # hook/removehook/removehookcl — inyección de hooks vía RunString, ver advertencia abajo
  cc_pgag.lua       (Chat)      # pgag, printpgags
  cc_menus.lua      (Menus)     # donate, soundlist
  cc_notepad.lua    (Fun)       # notepad (wrapper de concommand del notepad de autorun/)
  cc_commandtable.lua           # getcommandtable
  cc_extras.lua     (Custom)    # brag/viewpoints/givepoints — INTEGRACIÓN CON POINTSHOP 1, ver advertencia abajo
  cc_cvars.lua                  # archivo casi vacío (6 líneas)
```

## ⚠️ Sistema de tercera persona (`cc_util.lua`, dentro del `if CLIENT then`) — reescrito por completo localmente

`ulx.thirdperson` (`!tpm`/`!thirdperson`) en sí es trivial: solo hace `RunConsoleCommand("thirdperson_toggle")` en el cliente. **Toda la lógica real está en los `concommand.Add`/`hook.Add` client-side que definen `thirdperson_toggle` y `thirdperson_shoulder`**, en el mismo archivo. Esto fue reescrito de cero al menos 4 veces (commits `bcb7386b`, `dc48c260`, `e3d68627`, `e704d6bc`) buscando una cámara al hombro que:
- Sigue el ángulo de la mira con suavizado (`camAngles`, actualizado en `InputMouseApply`), no el giro brusco de un thirdperson genérico.
- Corrige el movimiento (`CreateMove`) para que WASD siga siendo relativo a la cámara, no al cuerpo, salvo en `MOVETYPE_NOCLIP`.
- Evita atravesar paredes con `util.TraceHull` y hace un trace real de la mira (`util.TraceLine`) para apuntar el cuerpo hacia el crosshair.
- Tiene casos especiales: vehículos (`InVehicle`), noclip, jugador cegado (`isBlind` NWBool — integración con el sistema de ceguera de algún otro addon/gamemode).

**Si algo de la cámara en tercera persona se ve raro en un gamemode nuevo (vehículos, escaleras, etc.), este es el archivo y es la sección a revisar** — no es comportamiento de ULX ni de ULXCustom original, es 100% lógica de este servidor todavía en ajuste (el propio mensaje de commit de `bcb7386b` dice que es un trabajo en progreso para evitar que se vea "como de cheater").

## ⚠️ `cc_extras.lua` probablemente no hace nada en este servidor

Define `ulx.brag`/`ulx.viewpoints`/`ulx.givepoints`, pero solo se registran si `istable(PS)` es verdad (`timer.Simple(3, ...)`). `PS` es la global del **PointShop 1** clásico (`PS_GetPoints`, `PS_GivePoints`). Este servidor corre **PointShop2** (global `Pointshop2`, API `PS2_*` — ver [[../pointshop2/CLAUDE.md|PointShop2]]), que no define `PS`. Salvo que algo más en el servidor defina esa global vieja, **estos 3 comandos nunca se registran** y es código muerto. Si se quiere esa funcionalidad de verdad, reescribirla contra la API de PointShop2, no asumir que `!brag`/`!givepoints` funcionan.

## ⚠️ `cc_hook.lua` — ejecución de código arbitrario por diseño

`ulx hook` compila y engancha una función nueva a un hook de GMod usando `RunString` con el cuerpo de la función pasado como string por consola — équivalente en poder a `ulx exec`/`rcon`. Ya está restringido a superadmin con un comentario explícito de "no se lo den a nadie más" (`cc_hook.lua:8-13`). No relajar ese chequeo.

## Otras notas

- `notepad.txt` (compartido entre todos los admins) y los archivos de `watchlist/*.txt` viven en `garrysmod/data/`, no en el addon.
- `sh_notepad.lua` tiene un anti-abuso: si en los primeros 30s del boot el netstring `"WriteQuery"` no fue registrado por nadie más (chequea colisión de IDs), lo registra él mismo como honeypot y kickea a quien lo dispare — pensado para detectar net spam/exploits genéricos, no specíficos del notepad.
- Varios comandos (`cc_util.lua`) ya tienen mitigación anti-falsos-positivos por net spam (`ply.falsecalls`, kick a los 5 intentos) en los receivers de `watchlist`/`friends` — seguir el mismo patrón si se agrega un `net.Receive` nuevo que un cliente no-admin pueda invocar.
