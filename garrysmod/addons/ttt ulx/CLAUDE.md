# TTT ULX — guía para Claude

Módulo de comandos ULX para Trouble in Terrorist Town, de terceros: **"By: Skillz and Bender180"** (créditos en el header de cada archivo — el conocido "TTT ULX Module" de la comunidad). Se agregó completo en un solo commit (`7cc285d3`, "Perdi la cuenta que cosas hice") sin evidencia de reescritura local de lógica — a diferencia de [[../ulxcustom/CLAUDE.md|ULXCustom]] (mismo tipo de addon, pero con cambios locales activos), este parece estar tal cual se descargó. Se engancha al punto de extensión estándar de ULX (`lua/ulx/modules/sh/*.lua`, auto-descubierto — ver [[../ulx/CLAUDE.md|ULX]]).

Nota de carpeta: el nombre del directorio tiene un espacio literal — `garrysmod/addons/ttt ulx/` (no `ttt_ulx`). Tenerlo en cuenta al usar rutas con `cd`/scripts (necesita comillas).

## Estructura

```
lua/ulx/modules/sh/
  ttt_admin.lua    (TTT Admin)   # El más grande (~830 líneas) — ver tabla abajo
  ttt_fun.lua      (TTT Fun)     # !credits (da créditos de compra de TTT a un objetivo)
  ttt_voting.lua   (TTT Voting)  # Votación de "slay next round" (votar si un jugador debe morir la próxima ronda)
lua/ulx/xgui/
  gamemodes/terrortown.lua   # Panel de settings de TTT dentro de XGUI — UI para tocar convars de TTT sin consola
  server/sv_terrortown.lua   # Registra esas convars como ULib.replicatedWritableCvar bajo el permiso "xgui_gmsettings"
```

Todos los comandos están protegidos con un `GamemodeCheck`/chequeo de `GetConVarString("gamemode") == "terrortown"` redundante por archivo (función local `GamemodeCheck` en `ttt_fun.lua`, inline en los demás) — no asumir que basta con que el addon esté instalado, cada comando individualmente valida el gamemode activo.

## Comandos (`ttt_admin.lua`, categoría "TTT Admin")

| Comando | Qué hace |
|---|---|
| `!slaynr` | Marca a un jugador para que se le aplique slay en la próxima ronda (la contraparte directa, vía comando admin, de lo que `ttt_voting.lua` hace por votación) |
| `!force` | Fuerza el rol (inocente/traidor/detective) de un objetivo |
| `!respawn` / `!respawntp` | Respawnea a un objetivo, `respawntp` además lo teletransporta tras respawnear |
| `!karma` | Consulta/ajusta el karma de un jugador a mano |
| `!fspec` | Fuerza a un objetivo a espectador |
| `!nr` (forcenr) | Fuerza el fin de la ronda actual |
| `!identify` | Revela la identidad/rol de un jugador (herramienta de moderación, no parte normal del gameplay) |
| `!removebody` | Quita un cadáver/cuerpo del mapa |
| `!impairnr` | Aplica algún impedimento (ver función `ulx.inr`) de cara a la siguiente ronda |
| `ulx roundrestart` | Reinicia la ronda actual desde cero (sin alias de chat) |

## Votación (`ttt_voting.lua`)

`voteslaynrDone2` es el callback que corre cuando termina una votación de "slay next round": si gana el "sí", en vez de llamar al comando `ulx slaynr` por consola (comentado en el código como roto con nombres que tienen espacios), **escribe directamente en PData** del jugador objetivo para marcarlo — si se modifica esta lógica, mantener ese mismo mecanismo de PData en vez de reintroducir la llamada por consola comentada.

## XGUI de configuración TTT

`xgui/gamemodes/terrortown.lua` + `xgui/server/sv_terrortown.lua` exponen casi todas las convars nativas de TTT (`ttt_preptime_seconds`, `ttt_haste*`, `ttt_round_limit`, `ttt_traitor_pct`/`_max`, `ttt_detective_*`, `ttt_killer_dna_range`, etc.) como `ULib.replicatedWritableCvar` bajo el permiso `"xgui_gmsettings"` — **esto es una superficie de configuración alternativa a `gm_commands_sv.lua` de [[../scripts/CLAUDE.md|scripts]]**. Si una convar de TTT no tiene el valor esperado, puede haber sido cambiada desde este panel en caliente (no persiste entre cambios de mapa/reinicios, según la propia etiqueta del panel) en vez de desde el `gmCommands.terrortown` de `gm_commands_sv.lua` (que sí se reaplica en cada `Initialize`). Para un cambio permanente, usar `gm_commands_sv.lua`; este panel es solo para ajustes rápidos en vivo.
