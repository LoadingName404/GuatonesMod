# fretta13 — guía para Claude

Snapshot **viejo** del framework Fretta (ver [[../fretta/CLAUDE.md|fretta]] para la versión actual) — se mantiene en el repo **únicamente porque [[../extremefootballthrowdown/CLAUDE.md|extremefootballthrowdown]] lo necesita específicamente**, no la versión nueva. `extremefootballthrowdown.txt` declara `"base" "fretta13"` y además `gamemode/shared.lua:1` hace `DeriveGamemode("fretta13")` explícitamente — ambos mecanismos coinciden acá (a diferencia de prop_hunt/fretta, donde solo el código real importa, ver [[../fretta/CLAUDE.md|fretta]]).

## No fusionar ni "actualizar" a Fretta moderno

Es una versión congelada a propósito. Extreme Football Throwdown fue programado contra esta API específica de Fretta; actualizarlo a la versión moderna de `fretta/` probablemente rompe ese gamemode (cambios de firma de funciones, comportamiento de rondas, etc.) sin ninguna ganancia — no hay otro gamemode que use esta carpeta. Si en algún momento se quiere modernizar Extreme Football Throwdown, ese es un proyecto de migración aparte, no un simple "apuntar a la carpeta nueva".

## Contenido

Mismo rol que `fretta/`: `round_controller.lua`, `player_class.lua`/`class_default.lua`, `sv_gmchanger.lua`/`cl_gmchanger.lua`, `sv_spectator.lua`, `skin.lua`. Sin parches locales (1 solo commit en el historial, el que lo agregó junto con Extreme Football Throwdown).
