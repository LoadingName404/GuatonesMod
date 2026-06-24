# fretta — guía para Claude

**Fretta**, el framework de minijuegos por rondas de Garry/Facepunch (round-based, selección de gamemode dinámica, sistema de equipos/clases). Deriva de [[../base/CLAUDE.md|base]]. Vanilla — sin parches locales.

## ⚠️ No borrar pensando que no se usa

Este gamemode **no aparece como `"base"` en el `.txt` de ningún otro gamemode instalado** — eso ya causó que se borrara una vez por error, pensando que no hacía falta (commit `dfa713d5`, "Freeta y proximity": *"Se había borrado el gamemode de fretta, pensando que no era necesario pero aquí se volvió a poner debido a que para prop_hunt es necesario"*).

La razón real: [[../prop_hunt/CLAUDE.md|prop_hunt]] declara `"base" "base"` en su `.txt` (eso solo afecta categorización/menú), pero en su código real hace `DeriveGamemode("fretta")` (`prop_hunt/gamemode/sh_init.lua:52`) — la herencia real de Lua viene de acá, no de lo que dice el `.txt`. **Antes de borrar o mover este gamemode, grepear `DeriveGamemode("fretta")` en todo `garrysmod/gamemodes/`**, no confiar solo en los campos `"base"` de los `.txt`.

## Qué aporta

`round_controller.lua` (control de rondas/tiempo), `player_class.lua`/`class_default.lua` (sistema de clases de Fretta), `sv_gmchanger.lua`/`cl_gmchanger.lua` (votación/cambio de gamemode nativo de Fretta — distinto de [[../../addons/mapvote/CLAUDE.md|MapVote]] y del propio voting de [[../../addons/ulx/CLAUDE.md|ULX]]), `sv_spectator.lua`, `skin.lua`/`player_colours.lua` (skins de equipo), HUD/scores/splashscreen/selectscreen propios.

## Convención

No es una versión "vieja" de [[../fretta13/CLAUDE.md|fretta13]] — son dos snapshots distintos, cada uno requerido por un gamemode diferente (`fretta` por prop_hunt vía código, `fretta13` por extremefootballthrowdown vía `.txt` y código). No "actualizar" uno al otro ni fusionarlos.
