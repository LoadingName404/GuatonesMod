# You Touched it Last — guía para Claude

Gamemode de terceros por **Zet0r** ([youtube.com/Zet0r](https://youtube.com/Zet0r), Workshop id `447829341`) — "tag" con una pelota que rebota, con 7 variantes de reglas. Vanilla: sin commits propios de este servidor (solo la reubicación genérica de gamemodes, `1bcc9e0a`). Pequeño (~3000 líneas en `gamemode/`), pensado por el propio autor para ser personalizado sin tocar el core — ver `gamemode/server_readme.lua`, que es literalmente la guía del autor para admins (incluida como `.lua` porque Workshop no permite documentación aparte fácilmente).

## Arquitectura: gametypes como tabla de callbacks

`gamemode/gametypes.lua` define `ytil_GametypeRules[1..7]`, una tabla por modo (Free for All, Bomb, Infection, Infected Bomb, Hunt, Death, Angelic) con los mismos 7 callbacks cada uno: `OnPlayerHit(ball, owner, ply)`, `GetTeleportableBall(ply)`, `CanPickupBall(ball, ply)`, `OnRoundStart()`, `OnRoundEnd()`, `OnBallOwner(ply)`, `OnRunner(ply)`. El motor del gamemode (`init.lua`/`shared.lua`) llama estos callbacks según el modo activo (`ytil_Variables.gametype`) en vez de tener un `if/elseif` por modo disperso en el código. **Para agregar un modo nuevo**: copiar la tabla de un modo existente parecido en `gametypes.lua`, incrementar el índice, e implementar los 7 callbacks — no hace falta tocar nada más, el resto del gamemode es agnóstico al modo.

Equipos: `1` = Runners (huyen), `2` = Ball Owners (tienen la pelota), `3` = Spectators.

## Personalización pensada por el autor (`gamemode/customizeserver.lua`)

Este es el archivo "de configuración" del gamemode — análogo a un `sv_config.lua`:
- **`ytil_BallList`**: skins de pelota. Cada una tiene `condition(ply)` que decide si el jugador puede usarla. La `[2] "Pixel"` está condicionada a `ply.inYTLGroup` y la `[3] "Black Hole"` a `ytil_specialrewards[ply:SteamID()]` — **ambas marcadas explícitamente "Do NOT change the condition of this ball!"** por el autor (son exclusivas de su comunidad/beta testers). No reutilizar esas texturas/sonidos en una pelota nueva tampoco, por la misma razón.
- **`ytil_CycleOrder`**: orden de modos cuando `ytil_gametypecycle` está activo, con cantidad de rondas y si ese tramo usa bomba (con sus propios min/max time).
- **`plymeta:ytil_HasAdminPriviledges()`**: el único chequeo de permisos de todo el gamemode (usado por todos los `net.Receive` de paneles de admin en `init.lua`). Actualmente solo `IsSuperAdmin()` — la línea para `IsAdmin()` está comentada. Si se quiere dar acceso al panel de admin de YTIL a un grupo distinto de ULib, **es esta única función la que hay que tocar**, no relacionada con `PermissionInterface`/ULib de otros addons del servidor.

`gamemode/init.lua` (línea ~80) tiene `ytil_specialrewards`: lista de SteamIDs de beta testers reales, con el comentario "**DO NOT change or add to these!**" — preservar tal cual.

## Otros archivos relevantes

- `gamemode/shared.lua`: convars (`ytil_bombmanualenable`, `ytil_bombshowtime`, `ytil_runnermagic`, `ytil_voteallowed`, `ytil_ballteletime`, `ytil_ballsize`), `ytil_Variables` (estado de partida en memoria), setup de equipos, lista de playermodels válidos.
- `gamemode/player.lua` / `ytil_playerclass.lua`: NetworkVars del jugador (`HasBall`, `BallID`, `BallIndex`, `Frozen`, `Teleporting`, `YTILColor`) y asignación de color único por jugador (`InitYTILColor`, pool de 13 colores, sin reemplazo hasta que se libera un slot).
- `gamemode/weightedrandom.lua`: utilidad genérica de selección aleatoria ponderada (`GetWRandomTable():Add(valor, peso):Roll()`) — usada para elegir quién empieza con la pelota (`GetWRPlayer()`). Reutilizable si se necesita una elección aleatoria ponderada en otro lado de este gamemode.
- `entities/entities/ytil_ball.lua`: la entidad pelota (SENT spawneable, soporta tamaño/color/textura editables y el flag `Angelic` para el modo del mismo nombre).
- `entities/weapons/touchedlast.lua`: el arma "Hands" que el gamemode da automáticamente — lanza la pelota si el jugador la tiene (`GM:PlayerCanPickupWeapon` en `init.lua` bloquea recoger cualquier otra arma).

## Integración con otros addons de este servidor

- [[../../addons/scripts/CLAUDE.md|scripts]]: `gm_initializer.lua` carga proximity voice chat para este gamemode (igual que la mayoría); `gm_commands_sv.lua` aplica varios `ytil_*` al iniciar (`ytil_bombmintime`, `ytil_bombmaxtime`, `ytil_bombshowtime`, `ytil_startgametype`) además de las convars genéricas de física/daño.
- `RoundRestart(mode)` llama `hook.Call("ytil_RoundEnd")`/lógica propia — no usa MapVote ni el sistema de rondas de otros gamemodes; es autocontenido.

## Convención al modificar

Es contenido de Workshop sin parches locales todavía. Si se necesita un cambio que no sea "agregar una pelota/modo nuevo" (los dos puntos de extensión que el autor previó), preferir un archivo nuevo (autorun de otro addon, o un hook adicional) antes que editar `gametypes.lua`/`init.lua` directamente, para poder actualizar el addon desde Workshop sin perder el cambio.
